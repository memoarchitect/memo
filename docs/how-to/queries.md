# Query a Model (ISO GQL & `memo-query`)

MEMO treats every compiled SysML v2 model as a typed graph: **elements** are nodes labeled by their ontology kind (including specialization), **relationships** are typed directed edges, and **attributes** are properties.

You can query a model directly inside Design History File (DHF) templates, dashboards, and scripts using **ISO GQL / openCypher** inside a `memo-query` block — and render the same query in multiple display formats (`auto`, `table`, `graph`, `chart`, `bar`, `line`, `list`, `grouped`, `matrix`, `cards`, `count`, `json`, `csv`).

---

## Graph Queries (ISO GQL / openCypher)

Put a `query:` field starting with `MATCH` inside any ` ```memo-query ` block. MEMO parses and evaluates the query in-memory in TypeScript, so CLI exports and Architect's live document preview return identical results. Unrecognized syntax fails fast with a parse error rather than returning an unfiltered table.

### Grammar Summary

```cypher
MATCH (a:KindA)-[r:RelationType]->(b:KindB)
WHERE <boolean predicate>
RETURN [DISTINCT] <projection> [AS Alias], ...
ORDER BY <Column> [ASC | DESC]
LIMIT <n>
```

| Clause | What it does |
| --- | --- |
| `MATCH` | Matches node patterns `(var)` / `(var:Kind)` and directed or undirected hops `-[r:RelType]->`, `<-[:RelType]-`, `-[:RelType]-`. Multiple comma-separated patterns join on shared variables. |
| **Ontology specialization** | A node label like `(r:Requirement)` matches `Requirement` **and** every specialization (`SafetyRequirement`, `SystemRequirement`, `SoftwareRequirement`, …). |
| `WHERE` | Filters bindings with `=`, `!=`, `<`, `<=`, `>`, `>=`, `CONTAINS`, `STARTS WITH`, `ENDS WITH`, `IS NULL`, `IS NOT NULL`, `AND`, `OR`, `NOT`, parentheses, and parameters like `$device`. Enum qualifiers (`SafetyClassKind::C`) are automatically normalized so `r.safetyClass = 'C'` works directly. |
| `RETURN` | Projects properties (`r.name AS Requirement`, `r.status AS Status`), aggregates (`COUNT(r) AS Total`, `COUNT(*) AS Links`), and optional `DISTINCT`. |
| `ORDER BY` / `LIMIT` | Sorts by any returned column or expression (`ASC` or `DESC`) and caps the row count. |

---

### Examples

#### 1. Filter by attribute (single-hop)

````markdown
```memo-query
query: >
  MATCH (r:Requirement)
  WHERE r.safetyClass = 'C' AND r.status != 'deprecated'
  RETURN r.shortId AS ID, r.name AS Requirement, r.status AS Status
  ORDER BY ID ASC
display: table
empty: "No Class C requirements found."
```
````

#### 2. Multi-hop traceability (Requirement → Design → Verification)

````markdown
```memo-query
query: >
  MATCH (r:Requirement)-[:satisfiedBy]->(c:LogicalComponent),
        (r)-[:verifiedBy]->(v:VerificationCase)
  RETURN r.name AS Requirement, c.name AS Design, v.name AS Verification
  ORDER BY Requirement ASC
display: table
```
````

#### 3. Risk chain (Hazard ← RiskControl → Implementation)

````markdown
```memo-query
query: >
  MATCH (rc:RiskControl)-[:mitigates]->(h:Hazard),
        (rc)-[:controlImplementedBy]->(impl)
  RETURN h.name AS Hazard, rc.name AS Control, impl.name AS ImplementedBy
display: grouped
group_by: Hazard
```
````

#### 4. Aggregate counts

````markdown
```memo-query
query: >
  MATCH (h:Hazard)
  RETURN h.layer AS Layer, COUNT(h) AS Hazards
display: table
```
````

---

## Display Formats

Every `memo-query` block chooses its presentation with `display:`. The same query can be rendered in any of these formats:

| Format | Best for | Behavior |
| --- | --- | --- |
| `auto` | Data-driven rendering | Picks the best view from the result shape: single numeric value → `count`; label + numeric column → `chart`; 2–3 column relationship query (≤ 25 edges) → `graph`; otherwise → `table`. |
| `table` *(default)* | Specifications, traceability tables, checklists | Markdown pipe table using the `RETURN` aliases (or `columns:`) as headers. |
| `graph` | Visual traceability & dependency graphs | Renders a Mermaid `flowchart LR` graph from 2 columns `(Source, Target)` or 3 columns `(Source, Label, Target)`. |
| `chart` / `bar` | Counts, budgets, and distributions | Renders a Mermaid `xychart-beta` bar chart from a label column and a numeric column (e.g. `COUNT(...)`). |
| `line` | Trends and ordered numeric series | Renders a Mermaid `xychart-beta` line chart from a label column and a numeric column. |
| `list` | Compact summaries, glossaries | Bullet list with the first column bolded and remaining columns inline. |
| `grouped` | Organizing by hazard, layer, or subsystem | Renders a `### <group>` heading per distinct value of `group_by:` with a table underneath. |
| `matrix` | Traceability and coverage matrices | Pivots the first two columns into rows × columns, placing the third column (or `✓`) in each intersecting cell. |
| `cards` | Detailed per-item sheets | Renders each row as a `#### <title>` heading followed by labeled bullets for the remaining fields. |
| `count` | KPI callouts and section totals | Renders a single bold count (e.g. `**Open hazards:** 4` when `label:` is set). |
| `metric` *(YAML queries)* | Single scalar/quantity values | Displays a labeled value extracted from the matched row. |
| `json` | Machine-readable snapshots and debugging | Emits a formatted `json` fenced code block of the result rows. |
| `csv` | Spreadsheet exports | Emits RFC 4180 comma-separated values. |

### Graph Display Example

````markdown
```memo-query
query: >
  MATCH (rc:RiskControl)-[r:mitigates]->(h:Hazard)
  RETURN rc.name AS Control, r.type AS Relation, h.name AS Hazard
display: graph
```
````

### Chart Display Example (or `display: auto`)

````markdown
```memo-query
query: >
  MATCH (r:Requirement)
  RETURN r.safetyClass AS Class, COUNT(r) AS Requirements
  ORDER BY Class ASC
display: chart
label: Requirements by Safety Class
```
````

Setting `display: auto` on the two queries above automatically renders the first as a **graph** and the second as a **bar chart**, while a multi-column specification query renders as a **table**.

### Matrix Display Example

````markdown
```memo-query
query: >
  MATCH (r:Requirement)-[:verifiedBy]->(v:VerificationCase)
  RETURN r.name AS Requirement, v.name AS Verification
display: matrix
```
````

### Cards Display Example

````markdown
```memo-query
query: >
  MATCH (s:SOUPSoftwareModule)
  RETURN s.name AS Component, s.supplier AS Supplier, s.version AS Version, s.safetyClass AS Class
display: cards
```
````

---

## Section-Level Clause Traceability & Safety Class Scoping

A `memo-query` block in a DHF template can declare which regulatory clauses that section satisfies and which software/product safety classes it applies to:

````markdown
```memo-query
clauses:
  - STD-IEC-62304-5-3
  - STD-ISO-14971-7-1
safety_classes: [B, C]
query: >
  MATCH (sw:SoftwareModule)
  WHERE sw.safetyClass = 'B' OR sw.safetyClass = 'C'
  RETURN sw.name AS Module, sw.safetyClass AS Class, sw.status AS Status
display: table
```
````

---

## Structured YAML `memo-query` Syntax

Existing structured YAML `memo-query` blocks continue to work alongside GQL queries:

````markdown
```memo-query
kind: Hazard
where: layer == "risk"
traverse: outgoing mitigates
display: table
columns: name, layer, doc
sort: name
empty: "No hazards found."
```
````

`kind:` names one kind or a list of kinds. Each kind also reads every kind that specializes it, the kinds your own model declares included. `Requirement` reads a `SecurityRequirement`, and `PhysicalPort` reads a `Usb2Port` and your own port types. A node label in a graph query and `where: kind is PhysicalPort` read the same elements.

To leave kinds out, name them in `except:`. The kinds that specialize them are left out too:

````markdown
```memo-query
kind: SoftwareModule
except: SOUPSoftwareModule
display: table
columns: name, moduleKind, safetyClass
```
````

Special selectors are also supported for dedicated document sections:

- `select: relationships` — query links directly (`source.*` and `target.*` columns)
- `select: interfaces` — generate a structured Interface Control Document (ICD) for a part (`of:`, `with:`, `ports:`, `sections:`)
- `select: exchanges` — generate cybersecurity exchange assertions
- `select: diagram` — embed a rendered diagram by view reference (`ref:`)

---

## Related Guides

- [Query a model from Python](query-from-python.md) — programmatic queries in notebooks and scripts
- [Model views and evidence](../modeling/views-evidence.md) — authoring views and verification records
