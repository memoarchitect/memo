"""The project's SysML v2 model, for analysis notebooks.

`load()` compiles the project with the compiler its settings select
(`toolchain.compiler`, as every MEMO command does) by running
`memo compile --out`, and reads the result: each document's SysML v2 API JSON,
the compiler's diagnostics, and an index of where each element is declared.
A notebook reads the model through this module alone, so changing the
project's compiler changes what every notebook analyses, with nothing else to
edit.

The `memo` command is found as `$MEMO_CLI` (a command line, for example
`node /path/to/memo.js`) or as `memo` on `PATH`.

    import memo_model
    model = memo_model.load()
    parts = model.elements('PartUsage')
    usages = model.elements('Usage', include_subtypes=True)

`elements` asks for a SysML metaclass. These ask for what MEMO and the project
declare, and give the same answer whichever compiler built the model:

    model.of_kind('Hazard')                 # usages typed by Hazard, or by a type under it
    hazard.linked('Mitigates')              # what a relation joins it to
    pump.contents('DigitalPort')            # everything of a kind inside it, at any depth
    port.value('connectorType')             # an attribute, its own or inherited
"""

from __future__ import annotations

import json
import os
import shlex
import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

FORMAT = "memo-compiled-model/1"

# Properties that hold an element's ownership, as the API JSON states them.
_OWNING_RELATIONSHIP = "owningRelationship"
_OWNED_RELATIONSHIP = "ownedRelationship"
_OWNED_RELATED_ELEMENT = "ownedRelatedElement"
_OWNING_RELATED_ELEMENT = "owningRelatedElement"


class ModelError(Exception):
    """The project could not be compiled into a model."""


@dataclass(frozen=True)
class Diagnostic:
    severity: str
    message: str
    code: str | None = None
    file: str | None = None
    line: int | None = None
    column: int | None = None

    def __str__(self) -> str:
        where = f"{self.file or ''}:{self.line or '?'}:{self.column or '?'}"
        code = f" ({self.code})" if self.code else ""
        return f"{where} {self.severity}{code}: {self.message}"


class Diagnostics:
    """What the compiler reported, by severity."""

    def __init__(self, items: list[Diagnostic]):
        self.all = items
        self.errors = [d for d in items if d.severity == "error"]
        self.warnings = [d for d in items if d.severity == "warning"]
        self.infos = [d for d in items if d.severity not in ("error", "warning")]

    def __len__(self) -> int:
        return len(self.all)

    def __iter__(self):
        return iter(self.all)


# The relationships an element takes its features through, and the property of
# each that names what it takes them from. A conjugated port (`~T`) is typed by
# a conjugate that the port definition T owns.
_GENERAL = {
    "FeatureTyping": "type",
    "ConjugatedPortTyping": "type",
    "Subclassification": "superclassifier",
    "Redefinition": "redefinedFeature",
    "Subsetting": "subsettedFeature",
}


def _references(value) -> list[str]:
    if isinstance(value, dict) and "@id" in value:
        return [value["@id"]]
    if isinstance(value, list):
        return [item["@id"] for item in value if isinstance(item, dict) and "@id" in item]
    return []


class Element:
    """One element of the model, as its API JSON states it."""

    def __init__(self, model: Model, data: dict, role: str):
        self._model = model
        self.data = data
        self.role = role
        self._generals: list[Element] | None = None

    def __repr__(self) -> str:
        return f"<{self.type} {self.qualified_name or self.name or self.id}>"

    @property
    def id(self) -> str:
        return self.data["@id"]

    @property
    def type(self) -> str:
        """The element's metaclass, for example `PartUsage`."""
        return self.data["@type"]

    def is_a(self, *metaclasses: str) -> bool:
        """Whether the element's metaclass is, or specializes, one of these."""
        own = self._model._supertypes.get(self.type, [])
        return any(name == self.type or name in own for name in metaclasses)

    @property
    def declared_name(self) -> str | None:
        return self.data.get("declaredName")

    @property
    def name(self) -> str | None:
        """Its name. A feature declared only as a redefinition (`:>> x`) is named after what it redefines."""
        named = self.data.get("name") or self.declared_name
        if named:
            return named
        redefined = next(self._targets("Redefinition", "redefinedFeature"), None)
        return redefined.name if redefined is not None and redefined is not self else None

    @property
    def qualified_name(self) -> str | None:
        return self.data.get("qualifiedName") or self._model._index.get(self.id, {}).get("qualifiedName")

    @property
    def file(self) -> str | None:
        return self._model._index.get(self.id, {}).get("file")

    @property
    def line(self) -> int | None:
        return self._model._index.get(self.id, {}).get("line")

    @property
    def owner(self) -> Element | None:
        """The element that owns this one: a relationship's owning element, or
        the element owning the relationship that owns this one."""
        owning = _references(self.data.get(_OWNING_RELATED_ELEMENT))
        if owning:
            return self._model.element(owning[0])
        relationship = _references(self.data.get(_OWNING_RELATIONSHIP))
        if relationship:
            owning_relationship = self._model.element(relationship[0])
            if owning_relationship is not None:
                owners = _references(owning_relationship.data.get(_OWNING_RELATED_ELEMENT))
                if owners:
                    return self._model.element(owners[0])
        return None

    @property
    def owned_relationships(self) -> list[Element]:
        return self._model._resolve(_references(self.data.get(_OWNED_RELATIONSHIP)))

    @property
    def owned_elements(self) -> list[Element]:
        """The elements this one owns, through the relationships it owns."""
        owned: list[Element] = []
        for relationship in self.owned_relationships:
            owned.extend(self._model._resolve(_references(relationship.data.get(_OWNED_RELATED_ELEMENT))))
        return owned

    @property
    def related_elements(self) -> list[Element]:
        """For a relationship, every other element it references; the model's
        elements only, not the standard library's."""
        related: list[Element] = []
        for key, value in self.data.items():
            if key in (_OWNING_RELATED_ELEMENT, _OWNING_RELATIONSHIP, _OWNED_RELATIONSHIP) or key.startswith("@"):
                continue
            related.extend(self._model._resolve(_references(value)))
        return [element for element in related if element.id != self.id]

    def _targets(self, relationship: str, key: str):
        """What this element's own relationships of one metaclass point at, in the model."""
        for owned in self.owned_relationships:
            if owned.type == relationship:
                yield from self._model._resolve(_references(owned.data.get(key)))

    @property
    def generals(self) -> list[Element]:
        """Everything it takes features from, nearest first: its types, what
        they specialize, and the features it redefines or subsets."""
        if self._generals is None:
            found: list[Element] = []
            queue, seen = [self], {self.id}
            while queue:
                current = queue.pop(0)
                for general in current._direct_generals():
                    if general.id not in seen:
                        seen.add(general.id)
                        found.append(general)
                        queue.append(general)
            self._generals = found
        return self._generals

    def _direct_generals(self):
        for relationship, key in _GENERAL.items():
            for general in self._targets(relationship, key):
                yield general.owner or general if relationship == "ConjugatedPortTyping" else general
        # A keyword (`#mitigates connection`) types its element by the usage its metadata names as `baseType`.
        for metadata in self.owned_elements:
            if metadata.type != "MetadataUsage":
                continue
            for definition in metadata._targets("FeatureTyping", "type"):
                for feature in definition.owned_elements:
                    expression = feature._expression()
                    if expression is not None and expression.data.get("operator") == "meta":
                        base = expression._referent()
                        if base is not None:
                            yield base

    @property
    def types(self) -> list[Element]:
        """The definitions it is typed by, nearest first, then those they specialize."""
        return [general for general in self.generals if general.is_a("Classifier")]

    def is_kind(self, *names: str) -> bool:
        """Whether its type is, or specializes, one of these definitions, by
        name or qualified name, for example `DigitalPort`."""
        return any(definition.name in names or definition.qualified_name in names for definition in self.types)

    @property
    def doc(self) -> str | None:
        """The text of its `doc` comment."""
        return next((e.data.get("body") for e in self.owned_elements if e.type == "Documentation"), None)

    @property
    def label(self) -> str | None:
        """Its MEMO label (`@MemoIdentity { :>> label = ... }`), or its name without one."""
        for metadata in self.owned_elements:
            if metadata.type == "MetadataUsage" and metadata.is_kind("MemoIdentity"):
                label = metadata.value("label")
                if label is not None:
                    return label
        return self.name

    def _expression(self) -> Element | None:
        """The expression of a feature's own value."""
        for owned in self.owned_relationships:
            if owned.type == "FeatureValue":
                return next(iter(self._model._resolve(_references(owned.data.get(_OWNED_RELATED_ELEMENT)))), None)
        return None

    def _referent(self) -> Element | None:
        """The first element an expression refers to."""
        for owned in self.owned_relationships:
            if owned.type == "Membership":
                return next(iter(self._model._resolve(_references(owned.data.get("memberElement")))), None)
        for argument in self.owned_elements:
            inner = argument if argument.is_a("Expression") else argument._expression()
            referent = inner._referent() if inner is not None else None
            if referent is not None:
                return referent
        return None

    def value(self, attribute: str):
        """What an attribute, reference or subject of this element is set to,
        here or in the nearest type that sets it; None when nothing does.

        A literal is given as a Python value, an enumeration value as its name,
        and a reference as the element. Anything else, such as a quantity with
        a unit, is given as its expression element: MEMO does not evaluate."""
        for holder in (self, *self.generals):
            for feature in holder.owned_elements:
                if feature.name == attribute:
                    expression = feature._expression()
                    if expression is not None:
                        return expression._literal()
        return None

    def _literal(self):
        if self.type == "LiteralInfinity":
            return "*"
        if self.type.startswith("Literal"):
            return self.data.get("value")
        if self.type in ("FeatureReferenceExpression", "FeatureChainExpression"):
            referent = self._referent()
            if referent is not None:
                referent = _last_in_chain(referent)
                return referent.name if referent.is_a("EnumerationUsage") else referent
        return self

    @property
    def ends(self) -> list[Element]:
        """What a relation joins, in the order it is written: the ends of a
        connection, interface, flow or allocation; the clients then the
        suppliers of a dependency; the requirement then what satisfies it.
        Empty for anything else."""
        if self.is_a("Dependency"):
            return self._model._resolve(_references(self.data.get("client")) + _references(self.data.get("supplier")))
        if self.type == "SatisfyRequirementUsage":
            joined = list(self._targets("ReferenceSubsetting", "referencedFeature"))
            for owned in self.owned_relationships:
                if owned.type == "SubjectMembership":
                    for subject in self._model._resolve(_references(owned.data.get(_OWNED_RELATED_ELEMENT))):
                        expression = subject._expression()
                        joined += [e for e in [expression._literal()] if isinstance(e, Element)] if expression else []
            return [_last_in_chain(e) for e in joined]
        if not self.is_a("Connector"):
            return []
        joined = []
        for owned in self.owned_relationships:
            if owned.type == "EndFeatureMembership":
                for end in self._model._resolve(_references(owned.data.get(_OWNED_RELATED_ELEMENT))):
                    joined += end._targets("ReferenceSubsetting", "referencedFeature")
        return [_last_in_chain(e) for e in joined]

    def linked(self, kind: str | None = None) -> list[Element]:
        """The elements a relation joins to this one, at either end. `kind` is
        a relation MEMO or the project defines (`Mitigates`) or a SysML
        metaclass (`SatisfyRequirementUsage`); every relation when None."""
        found = []
        for relation in self._model._relations().get(self.id, []):
            if kind is None or relation.is_kind(kind) or relation.is_a(kind):
                found += [e for e in relation.ends if e.id != self.id and e not in found]
        return found

    def contents(self, kind: str | None = None, containment: tuple[str, ...] = ("ContainsPart",)) -> list[Element]:
        """Everything inside this element at any depth, optionally of one kind.

        What is inside is what is nested in it, what its project types declare,
        and what a relation named in `containment` puts in it (container first).
        A feature that a nearer one redefines is left out. Two parts of one type
        each bring that type's contents, so an element can appear twice; a
        multiplicity is not multiplied out. Connections are left out, because
        their ends refer to ports and are not ports."""
        found: list[Element] = []
        # An occurrence is an element and the typed usages it was reached through.
        seen: set[tuple] = {((), self.id)}
        stack: list[tuple[tuple, Element]] = [((), self)]
        while stack:
            path, current = stack.pop()
            inside = [(path, child) for child in current.owned_elements]
            if current.id not in path:
                inherited = (*path, current.id)
                inside += [(inherited, child) for general in current.generals
                           if general.role == "project" for child in general.owned_elements]
            for relation in self._model._relations().get(current.id, []):
                if relation.is_kind(*containment) and len(relation.ends) == 2 and relation.ends[0] is current:
                    inside.append(((), relation.ends[1]))
            replaced = {general.id for _, child in inside for general in child._redefined()}
            for where, child in inside:
                occurrence = (where, child.id)
                if occurrence in seen or child.id in replaced or child.is_a("Connector"):
                    continue
                seen.add(occurrence)
                found.append(child)
                stack.append((where, child))
        return found if kind is None else [e for e in found if e.is_a("Usage") and e.is_kind(kind)]

    def _redefined(self) -> list[Element]:
        """The features this one redefines, and those they redefine."""
        found: list[Element] = []
        queue = [self]
        while queue:
            for redefined in queue.pop()._targets("Redefinition", "redefinedFeature"):
                if redefined not in found:
                    found.append(redefined)
                    queue.append(redefined)
        return found


def _last_in_chain(element: Element) -> Element:
    """The feature a chain (`controller.bus`) ends at, or the element itself."""
    chain = list(element._targets("FeatureChaining", "chainingFeature"))
    return chain[-1] if chain else element


class Model:
    """The compiled model: its documents, elements and diagnostics."""

    def __init__(self, compiled: dict):
        if compiled.get("format") != FORMAT:
            raise ModelError(f"memo compile wrote {compiled.get('format')!r}, expected {FORMAT!r}")
        self.compiler: str = compiled["compiler"]
        self.compiler_version: str | None = compiled.get("compilerVersion")
        self.diagnostics = Diagnostics([Diagnostic(**d) for d in compiled.get("diagnostics", [])])
        self._index: dict[str, dict] = compiled.get("index", {})
        self._supertypes: dict[str, list[str]] = compiled.get("supertypes", {})
        self.documents = [d["file"] for d in compiled.get("documents", []) if d["role"] == "project"]
        self._elements: dict[str, Element] = {}
        for document in compiled.get("documents", []):
            for data in document["elements"]:
                self._elements[data["@id"]] = Element(self, data, document["role"])
        self._by_end: dict[str, list[Element]] | None = None

    def element(self, element_id: str) -> Element | None:
        return self._elements.get(element_id)

    def _resolve(self, ids: list[str]) -> list[Element]:
        return [self._elements[i] for i in ids if i in self._elements]

    def elements(self, metaclass: str | None = None, include_subtypes: bool = False,
                 libraries: bool = False) -> list[Element]:
        """The project's elements of a metaclass (every one when None); with
        `include_subtypes`, of its specializations too; with `libraries`, the
        libraries' elements as well as the project's."""
        found = []
        for element in self._elements.values():
            if not libraries and element.role != "project":
                continue
            if metaclass is None or element.type == metaclass or (include_subtypes and element.is_a(metaclass)):
                found.append(element)
        return found

    def of_kind(self, name: str) -> list[Element]:
        """The project's usages of a definition, or of one that specializes it,
        by name or qualified name: `Hazard`, `DigitalPort`, `Mitigates`."""
        return [e for e in self.elements("Usage", include_subtypes=True) if e.is_kind(name)]

    def _relations(self) -> dict[str, list[Element]]:
        """The project's relations by the id of each element they join."""
        if self._by_end is None:
            self._by_end = {}
            for element in self.elements():
                for end in {e.id: e for e in element.ends}.values():
                    self._by_end.setdefault(end.id, []).append(element)
        return self._by_end


def find_project(start: Path | None = None) -> Path:
    """The nearest directory holding a MEMO project (`memo.package.yaml`)."""
    start = (start or Path.cwd()).resolve()
    for directory in (start, *start.parents):
        if (directory / "memo.package.yaml").is_file():
            return directory
    raise ModelError(f"No MEMO project (memo.package.yaml) above {start}")


def _memo_command() -> list[str]:
    configured = os.environ.get("MEMO_CLI")
    if configured:
        return shlex.split(configured)
    found = shutil.which("memo")
    if found:
        return [found]
    raise ModelError("The memo command was not found. Put it on PATH, or set MEMO_CLI to the command that runs it.")


def load(project: str | Path | None = None, force: bool = False) -> Model:
    """Compile the project with its selected compiler and read the model.

    A project the compiler rejects raises ModelError with its errors; MEMO
    analyses a model only once it is valid SysML."""
    root = Path(project).resolve() if project else find_project()
    with tempfile.TemporaryDirectory(prefix="memo-model-") as scratch:
        out = Path(scratch) / "model.json"
        command = [*_memo_command(), "compile", str(root), "--out", str(out)]
        if force:
            command.append("--force")
        run = subprocess.run(command, capture_output=True, text=True)
        if not out.exists():
            detail = (run.stderr or run.stdout).strip() or f"exit status {run.returncode}"
            raise ModelError(f"memo compile wrote no model: {detail}")
        model = Model(json.loads(out.read_text(encoding="utf-8")))
    if model.diagnostics.errors:
        listed = "\n".join(str(d) for d in model.diagnostics.errors[:20])
        raise ModelError(f"{model.compiler} reports {len(model.diagnostics.errors)} error(s):\n{listed}")
    return model
