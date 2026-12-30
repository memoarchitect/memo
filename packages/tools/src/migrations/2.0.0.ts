// ─── MEMO 2.0: packages for each layer and discipline, and one clear name for each thing ─────────────────────────
//
// Up to MEMO 1.2 the ontology was one package. A model of 1.2 is brought to 2.0 in these steps, each on its own:
//
//   - SysML packages and types with a clearer name are renamed (`memo_core_common` is `memo_core_elements`);
//   - a file that imports only the package a definition was in imports the one it is in now;
//   - a relation written with a keyword (`#mitigates connection …`) is typed by it (`connection … : Mitigates`);
//   - an attribute MEMO no longer gives a type becomes the element's own attribute, so its value stays in the model;
//   - a logical port that sets an AADL attribute names `AADL::Feature`, which is in the implementation layer now;
//   - a `syside.toml` gets the folders of the new packages.
//
// Names are found in the project's text. A name the project declares itself is left alone.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import type { LibraryRoot } from '../model/native-project.js';
import { npmPackageFolders, ontologyPackages } from '../model/installed-packages.js';
import { findSysmlFiles } from '../model/sysml-files.js';
import type { Migration, MigrationProject } from './migration.js';

/** Comments and strings blanked, so that a place in the result is the same place in the text. */
const maskOf = (text: string): string => text.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"(?:[^"\\]|\\.)*"/g, part => part.replace(/[^\n]/g, ' '));
const simpleName = (name: string): string => name.replace(/^~/, '').split('::').at(-1)!;

// ── Names ────────────────────────────────────────────────────────────────────

/** SysML packages and the paths below `memo::`, the longer name first. */
const PACKAGES: readonly (readonly [RegExp, string])[] = [
    [/\bmemo_core_common\b/g, 'memo_core_elements'],
    [/\bmemo_methodology_core\b/g, 'memo_methodology_definitions'],
    [/\bmemo_methodology_workflow\b/g, 'memo_modeling_steps'],
    [/\bmemo_methodology_gates\b/g, 'memo_assurance_quality_gates'],
    [/\bmemo_extension_risk_analysis(?:_extended)?\b/g, 'memo_assurance_risk_extended'],
    [/\bmemo_assurance_safety_(?:risk_arch_risk|compatibility)\b/g, 'memo_assurance_risk'],
    [/\bmemo_assurance_safety_risk(?=\b|_)/g, 'memo_assurance_risk'],
    [/\bmemo_architecture_operational_context_stakeholders\b/g, 'memo_architecture_description'],
    [/\bmemo::core::common\b/g, 'memo::core::elements'],
    [/\bmemo::assurance::safety_risk\b/g, 'memo::assurance::risk'],
    [/\bmemo::architecture::operational::context::stakeholders\b/g, 'memo::architecture::description'],
    [/\bmemo_methodology::core\b/g, 'memo_methodology::definitions'],
    [/\bmemo_methodology::workflow\b/g, 'memo_methodology::modeling_steps'],
    [/\bmemo_methodology::gates\b/g, 'memo_assurance_quality_gates'],
];
/** Packages that held nothing a project can use in 2.0: their import goes. */
const EMPTY_IMPORT = /^[ \t]*(?:public |private )?import (?:memo_methodology_(?:rules|patterns|archetypes|viewpoints)|memo_extension_anatomy_(?:selector|presets))::[^;]*;[^\n]*\n/gm;

const TYPES: Readonly<Record<string, string>> = {
    MethodologyWorkflowStep: 'ModelingStep', LogicalExchange: 'LogicalTransfer', PhysicalFlow: 'PhysicalTransfer',
    Interface: 'MemoInterface', ModelKind: 'ArchitectureModelKind', MemoRequirement: 'Requirement',
    ...Object.fromEntries(['SystemArchitect', 'SoftwareArchitect', 'HardwareEngineer', 'SafetyEngineer', 'VerificationEngineer',
        'RegulatoryEngineer', 'ProjectLead', 'SecurityEngineer', 'PrivacyEngineer', 'ClinicalEngineer', 'UsabilityEngineer']
        .map(name => [name, 'MemoStakeholder'])),
};
/** Definitions that are in another package now, by the package a model of 1.2 imports for them (its name in 2.0). */
const MOVED: Readonly<Record<string, readonly [from: string, to: string]>> = {
    ErrorAtElement: ['memo_architecture_implementation_ui', 'memo_assurance_human_factors'],
    ControlImplementedBy: ['memo_architecture_implementation_ui', 'memo_assurance_risk'],
    ClinicalStep: ['memo_architecture_operational_activities', 'memo_extension_clinical_levels'],
    ClinicalScenario: ['memo_architecture_operational_scenarios', 'memo_extension_clinical_levels'],
    ClinicalUseCase: ['memo_architecture_operational_use_cases', 'memo_extension_clinical_levels'],
    ClinicalWorkflow: ['memo_architecture_operational_workflows', 'memo_extension_clinical_levels'],
    Motivates: ['memo_architecture_operational_use_cases', 'memo_assurance_requirements_needs'],
    DerivesCyberRequirement: ['memo_core_relationships', 'memo_assurance_cybersecurity'],
    CrossesTrustBoundary: ['memo_core_relationships', 'memo_assurance_cybersecurity'],
    Requirement: ['memo_core_elements', 'memo_assurance_requirements'],
    gateLightComplete: ['memo_methodology_profiles', 'memo_assurance_quality_gates'],
};

/** The relations a model of 1.2 could also write as a keyword: `#mitigates`, or `#MitigatesMetadata`. */
const KEYWORDS = new Set(`actsOn affectsSBOMEntry allowedToUse appliesInContext arisesIn assessedAgainst assessesCyberRisk
    assessesDifficulty assessesSoftware assessesVulnerability attributedToThreatActor bindsToInterface capturesScreen
    causes changes clinicalChecksEndpoint clinicalHasWorkflow clinicalLeadsToNeed clinicalTargetsAnatomy
    clinicalTreatsIndication commentsOn commitsUseError conditionsCyberElement conformsTo connectionBinding
    containsEvent containsPart controlImplementedBy crossesTrustBoundary decides decisionRecordedInADR
    demonstratesAttackPath dependsOnSoup deployedOn derivesCyberRequirement derivesFrom detectedBy
    elementTriggersAction enablesUseCase errorAtElement estimatedFor evaluatedIn evaluatesTask excludesFeature
    exercisesFunction exploits exposesAsset feedsBackTo flowComprisesSpec flowServesUseCase flowTraversesBinding
    governs hasFailureMode hasSecurityProperty hazardArisesIn heldBy identifiesHazard identifiesVulnerability
    impactsSafety inLayer includesAttackTechnique independentOf inputToGate interactsInContext invokesFunction
    leadsToHarm logicalConnector memoryBinding mitigates monitorsSBOMEntry motivates navigatesTo notesOn packagedIn
    performsStep producesEvent producesEvidence rationaleFor realizedBy realizedByScenario realizesCyberHazard
    realizesUseCase reducedBy requiresCapability requiresFeature riskAnalysisCorrespondsToHarm
    riskAnalysisIntroducesRisk riskAnalysisMapsAdverseEvent runsOn scopedTo situatedIn supportsMitigationEffectiveness
    testedByUsability threatenedBy tracesRisk tracesToDocument uses usesAttackTechnique validates weighedAgainst`.split(/\s+/));
/** The type a keyword stands for; nothing for a keyword MEMO still has (`#CallsVersion`). */
const typeOfKeyword = (keyword: string): string | undefined => {
    const name = keyword.replace(/Metadata$/, '').replace(/^./, first => first.toLowerCase());
    return KEYWORDS.has(name) && (keyword === name || keyword.endsWith('Metadata')) ? name.replace(/^./, first => first.toUpperCase()) : undefined;
};

/** `text` with each match replaced, only where the match is code: not in a comment or a string. */
function replaceCode(text: string, pattern: RegExp, by: (match: RegExpExecArray) => string | undefined): string {
    let result = '';
    let last = 0;
    for (const match of maskOf(text).matchAll(pattern)) {
        const replacement = by(match as RegExpExecArray);
        if (replacement === undefined) continue;
        result += text.slice(last, match.index) + replacement;
        last = match.index + match[0].length;
    }
    return result + text.slice(last);
}

/** Types a name is used as: after a colon or a comma of one, in an import, or in a list of kinds written as text. */
function renameTypes(text: string, declared: ReadonlySet<string>, renamed: Set<string>): string {
    const names = Object.keys(TYPES).filter(name => !declared.has(name));
    const any = names.join('|');
    const swap = (name: string): string => { renamed.add(`${name} is now ${TYPES[name]}`); return TYPES[name]; };
    let result = replaceCode(text, new RegExp(`(\\bmemo\\w*::(?:\\w+::)*|(?::>>?|:|,|\\b(?:specializes|subsets|redefines|by|istype|hastype|as|meta))\\s*~?)(${any})\\b(?!\\s*::)`, 'g'),
        match => match[1] + swap(match[2]));
    // `attribute :>> outputKinds = ("Interface", "System");`
    result = result.replace(/\b(\w*(?:Kinds?|TypeName)|appliesTo)\b(\s*=\s*)([^;]*"[^;]*);/g, (whole, attribute: string, equals: string, value: string) =>
        `${attribute}${equals}${value.replace(/"[^"]*"/g, list => list.replace(new RegExp(`\\b(?:${any})\\b`, 'g'), name =>
            // The relation of two interfaces' ends is `interface` in a view, whatever types it.
            name === 'Interface' && /Relationship/.test(attribute) ? 'interface' : swap(name)))};`);
    return result;
}

/** Imports of the packages that hold a moved definition now, beside the one the file imported for it. */
function importMoved(text: string, declared: ReadonlySet<string>, what: string[]): string {
    for (const [name, [from, to]] of Object.entries(MOVED)) {
        text = replaceCode(text, new RegExp(`\\b${from}::${name}\\b`, 'g'), () => `${to}::${name}`);
        const code = maskOf(text);
        if (declared.has(name) || !new RegExp(`(?<![\\w.:])${name}\\b`).test(code)) continue;
        const imports = [...code.matchAll(/^([ \t]*)((?:public |private )?)import (?:all )?([\w:]+)::\*(?:\*)?;/gm)];
        if (imports.some(([, , , source]) => source === 'memo' || source === to || (to.startsWith('memo_extension_clinical') && source === 'memo_extension_clinical'))) continue;
        const old = imports.find(([, , , source]) => source === from);
        if (!old) continue;
        const end = old.index! + old[0].length;
        text = `${text.slice(0, end)}\n${old[1]}${old[2]}import ${to}::*;${text.slice(end)}`;
        what.push(`imports ${to}, where ${name} is now`);
    }
    return text;
}

/** `#mitigates connection a connect x to y;` is `connection a : Mitigates connect x to y;`. */
function typeKeywords(text: string, what: Set<string>): string {
    const pattern = /#(\w+)\s+(?:((?:abstract\s+)?(?:connection|allocation|interface))(\s+def)?\b\s*)?((?!(?:connect|allocate|from|connection|allocation|interface)\b)[A-Za-z_]\w*|'[^'\n]*')?\s*((?::>>?|:|specializes\b)\s*[\w:, ~]*?)?(?=\s*(?:\bconnect\b|\ballocate\b|\{|;|\())/g;
    return replaceCode(text, pattern, match => {
        const space = /\s*$/.exec(match[0])![0];
        const [whole, keyword, element, def, name, typing] = match;
        const type = typeOfKeyword(keyword);
        if (!type) return undefined;
        const after = text.slice(match.index + whole.length).trimStart();
        const kind = element ?? (after.startsWith('allocate') ? 'allocation' : 'connection');
        what.add(`#${keyword} is written as the type ${type}`);
        const head = `${kind}${def ?? ''}${name ? ` ${name}` : ''}`;
        if (def) return `${head} :> ${[...typing ? typing.replace(/^(?::>|specializes)\s*/, '').split(/\s*,\s*/) : [], type].filter(Boolean).join(', ')}${space}`;
        const given = typing?.startsWith(':') && !typing.startsWith(':>') ? typing.slice(1).trim() : '';
        if (given.split(/\s*,\s*/).some(one => simpleName(one) === type)) return `${head} ${typing!.trim()}${space}`;
        return `${given ? `${head} : ${given}, ${type}` : `${head} : ${type}${typing ? ` ${typing.trim()}` : ''}`}${space}`;
    });
}

// ── Attributes ───────────────────────────────────────────────────────────────

/** Attributes a type of MEMO had in 1.2, with the types that have them in 2.0. */
const ATTRIBUTES: Readonly<Record<string, readonly string[]>> = {
    partNumber: ['MemoProductItem', 'LogicalComponent', 'ComponentContainer', 'UserInterface', 'PhysicalElement', 'SoftwareElement', 'ConfigurationArtifact',
        'SBOMEntry', 'SoftwareDeploymentUnit', 'RuntimeEnvironment', 'ReleaseRecord', 'ConfigurationItem', 'WorkflowResource'],
    potentialHarm: ['CriticalTask'], severityIfFailed: ['CriticalTask'], selectionRationale: ['HazardRelatedUseScenario'],
    defaultCategory: ['AttackPath'], abuseCase: ['AttackPath'], securityObjective: ['AttackPath', 'SecurityRequirement'],
    verificationEnvironment: ['TestScenario'], stimulusSummary: ['TestScenario'], assumptionSummary: ['Requirement'],
    realizationStage: [], crossCuttingConcerns: [], subjectDescription: ['Requirement'], actorDescription: ['Requirement', 'AttackPath'], guaranteeSummary: ['Requirement'],
};
const givesAttribute = (attribute: string): readonly string[] =>
    attribute === 'revision' ? [...ATTRIBUTES.partNumber, 'ExternalReference'] : ATTRIBUTES[attribute];
const ATTRIBUTE_NAMES = [...Object.keys(ATTRIBUTES), 'revision'].join('|');
const REDEFINITION = new RegExp(`(?:\\b(attribute|ref)\\s+)?(?::>>|\\bredefines\\b)\\s*(?:[\\w']+::)*(${ATTRIBUTE_NAMES})\\b`, 'g');

/** The head of the declaration whose body holds a place in the text: `part pump : LogicalComponent`. */
function headAround(masked: string, place: number): string {
    let depth = 0;
    for (let at = place - 1; at >= 0; at--) {
        if (masked[at] === '}') depth += 1;
        else if (masked[at] === '{' && depth-- === 0) {
            let start = at - 1;
            for (let inner = 0; start >= 0; start--) {
                const char = masked[start];
                if (char === ')') inner += 1;
                else if (char === '(') inner -= 1;
                else if (inner === 0 && /[;{}]/.test(char)) break;
            }
            return masked.slice(start + 1, at);
        }
    }
    return '';
}

/** A declaration's name, and the names after its `:`, `:>` or `specializes`. */
function readHead(head: string): { name?: string; types: string[] } {
    const code = head.replace(/@\w+\s*/g, ' ').replace(/\s+/g, ' ').replace(/\b(?:connect|allocate|from|first|perform)\b.*$/, '').trim();
    const [, before, after] = /^(.*?)\s*(?::>>?|:|\bspecializes\b|\bsubsets\b|\bdefined by\b|\bredefines\b)\s*(.*)$/.exec(code) ?? [undefined, code, ''];
    const types = (after.replace(/\[[^\]]*\]/g, ' ').match(/~?[A-Za-z_'][\w':.]*/g) ?? []).filter(word => !/^(?:specializes|subsets|redefines|defined|by|ordered|nonunique|default)$/.test(word));
    const name = before.replace(/<[^>]*>/g, ' ').trim().split(/\s+/).at(-1);
    return { name: name || undefined, types: types.map(type => simpleName(type).split('.').at(-1)!) };
}

/** What each name of MEMO and of the project specializes or is typed by. Anatomy is left out: no structure in it has these attributes. */
function supertypes(libraryRoots: readonly LibraryRoot[], texts: Iterable<string>): Map<string, Set<string>> {
    const result = new Map<string, Set<string>>();
    const read = (text: string): void => {
        for (const match of maskOf(text).matchAll(/\b(?:part|item|action|port|interface|connection|requirement|occurrence|flow|allocation|case|state|view|viewpoint)\b\s+(?:def\s+)?(?:<[^>]*>\s*)?([A-Za-z_]\w*)\s*((?::>>?|:|\bspecializes\b|\bsubsets\b)[^;{}]*)/g)) {
            const names = result.get(match[1]) ?? new Set();
            for (const type of readHead(`x ${match[2]}`).types) names.add(type);
            result.set(match[1], names);
        }
    };
    for (const root of libraryRoots) if (/^@memoarchitect\//.test(root.packageName) && !root.packageName.includes('anatomy')) for (const file of findSysmlFiles(root.sysmlDir)) read(readFileSync(file, 'utf8'));
    for (const text of texts) read(text);
    return result;
}

/** The redefinitions of attributes the element's type no longer has, as attributes of the element itself. */
function ownAttributes({ libraryRoots, texts, edit }: MigrationProject): void {
    if (![...texts.values()].some(text => new RegExp(REDEFINITION).test(maskOf(text)))) return;
    const supers = supertypes(libraryRoots, texts.values());
    interface Place { file: string; index: number; length: number; attribute: string; keyword: string; owner?: string; types: string[] }
    const places: Place[] = [...texts].flatMap(([file, text]) => {
        const masked = maskOf(text);
        return [...masked.matchAll(REDEFINITION)].map(match => {
            const { name, types } = readHead(headAround(masked, match.index));
            return { file, index: match.index, length: match[0].length, attribute: match[2], keyword: match[1] ?? (match[2] === 'abuseCase' ? 'ref' : 'attribute'), owner: name, types };
        });
    });
    // A definition of the project that declares the attribute, before this or because of it, gives it to what it types.
    const own = new Map<string, Set<string>>();
    const declare = (attribute: string, owner: string | undefined): void => { if (owner) own.set(attribute, (own.get(attribute) ?? new Set()).add(owner)); };
    for (const text of texts.values()) {
        const masked = maskOf(text);
        for (const match of masked.matchAll(new RegExp(`\\b(?:attribute|ref)\\s+(${ATTRIBUTE_NAMES})\\b`, 'g'))) declare(match[1], readHead(headAround(masked, match.index)).name);
    }
    for (const { attribute, owner } of places) declare(attribute, owner);
    const has = (attribute: string, types: readonly string[], self: string | undefined, seen = new Set<string>()): boolean => types.some(type => {
        if (seen.has(type)) return false;
        seen.add(type);
        return givesAttribute(attribute).includes(type) || (type !== self && own.get(attribute)?.has(type))
            || has(attribute, [...supers.get(type) ?? []], self, seen);
    });
    const changed = places.filter(({ attribute, types, owner }) => !has(attribute, types, owner));
    for (const file of new Set(changed.map(place => place.file))) {
        let text = texts.get(file)!;
        const here = changed.filter(place => place.file === file);
        for (const { index, length, attribute, keyword } of [...here].reverse()) text = `${text.slice(0, index)}${keyword} ${attribute}${text.slice(index + length)}`;
        const counts = new Map<string, number>();
        for (const { attribute } of here) counts.set(attribute, (counts.get(attribute) ?? 0) + 1);
        edit(file, text, [...counts].map(([attribute, count]) => `${attribute} is the element's own attribute${count > 1 ? ` (${count} times)` : ''}, because MEMO no longer gives it to every element`
            + (/^(?:potentialHarm|severityIfFailed)$/.test(attribute) ? '. If failing the step can cause serious harm, add the type CriticalTask' : '')));
    }
}

// ── AADL and the editor ──────────────────────────────────────────────────────

/** A `syside.toml` that names the ontology's folder, with the folders of the packages it and the project bring in. */
function withPackageFolders(projectRoot: string, text: string): string {
    return text.replace(/^([ \t]*)(["'])((?:\.\/)?node_modules\/)@memoarchitect\/ontology\/src\/?\2,?[^\n]*$/m, (line, indent: string, quote: string, modules: string) => {
        const own = npmPackageFolders(projectRoot).flatMap(folder => /@memoarchitect[\\/][^\\/]+$/.exec(folder)?.[0].replace('\\', '/') ?? []);
        const missing = [...new Set([...ontologyPackages(), ...own])].flatMap(name => ['src', 'externals'].map(folder => `${name}/${folder}`))
            .filter(folder => existsSync(join(projectRoot, 'node_modules', folder)) && !text.includes(`node_modules/${folder}`));
        if (missing.length === 0) return line;
        const first = /["'],/.test(line) ? line : line.replace(/(["'])(\s*(?:#.*)?)$/, '$1,$2');
        return [first, ...missing.map(folder => `${indent}${quote}${modules}${folder}${quote},`)].join('\n');
    });
}

const AADL_ATTRIBUTE = /(?::>>|\bredefines\b)\s*(?:[\w']+::)*(?:Actual_Latency|Data_Rate|Device_Register_Address|Latency|Source_Name|Source_Text|Transmission_Type)\b/;

interface Port { file: string; name: string; isDefinition: boolean; types: string[]; body: string; headEnd: number }

/** The ports a file declares with a body or a type: what each specializes, and where its list of types ends. */
function portsIn(file: string, text: string): Port[] {
    const masked = maskOf(text);
    return [...masked.matchAll(/\bport\s+(def\s+)?([^:;{}=]*?)\s*(?::>|:|\bspecializes\b|\bdefined by\b)\s*((?:~?[\w:']+)(?:\s*,\s*~?[\w:']+)*)/g)].map(match => {
        const headEnd = match.index + match[0].length;
        let end = headEnd;
        const open = /^[^;{}]*\{/.exec(masked.slice(headEnd));
        if (open) {
            end += open[0].length;
            for (let depth = 1; end < masked.length && depth > 0; end++) depth += masked[end] === '{' ? 1 : masked[end] === '}' ? -1 : 0;
        }
        return {
            file, headEnd, name: match[2].trim().split(/\s+/).at(-1) ?? '', isDefinition: Boolean(match[1]),
            types: match[3].split(/\s*,\s*/), body: masked.slice(headEnd, end),
        };
    });
}

/** Name `AADL::Feature` on the logical ports that set its attributes, or on the port definition they come from. */
function nameAadl({ texts, edit }: MigrationProject): void {
    const ports = [...texts].flatMap(([file, text]) => portsIn(file, text));
    const isLogical = (port: Port) => port.types.some(type => simpleName(type) === 'LogicalPort');
    const definitions = new Map(ports.filter(port => port.isDefinition).map(port => [port.name, port]));
    const origin = (port: Port, seen = new Set<Port>()): Port | undefined => {
        if (seen.has(port) || port.types.some(type => simpleName(type) === 'Feature')) return undefined;
        if (isLogical(port)) return port;
        seen.add(port);
        for (const type of port.types) {
            const definition = definitions.get(simpleName(type));
            const found = definition && origin(definition, seen);
            if (found) return found;
        }
        return undefined;
    };
    const changed = new Set(ports.filter(port => AADL_ATTRIBUTE.test(port.body)).map(port => origin(port)).filter(port => port !== undefined));
    for (const file of new Set([...changed].map(port => port.file))) {
        let text = texts.get(file)!;
        const here = [...changed].filter(port => port.file === file).sort((a, b) => b.headEnd - a.headEnd);
        for (const port of here) {
            const conjugated = port.types.some(type => type.startsWith('~')) ? '~' : '';
            text = `${text.slice(0, port.headEnd)}, ${conjugated}AADL::Feature${text.slice(port.headEnd)}`;
        }
        edit(file, text, here.reverse().map(port => `${port.name} names AADL::Feature, because it sets an AADL attribute`));
    }
}

function change(project: MigrationProject): void {
    const { projectRoot, texts, edit } = project;
    const declared = new Set([...texts.values()].flatMap(text => [...maskOf(text).matchAll(/\bdef\s+(?:<[^>]*>\s*)?([A-Za-z_]\w*)/g)].map(([, name]) => name)));
    for (const [file, before] of [...texts]) {
        const what: string[] = [];
        let text = before;
        for (const [pattern, name] of PACKAGES) {
            text = text.replace(pattern, old => { if (!what.includes(`${old} is now ${name}`)) what.push(`${old} is now ${name}`); return name; });
        }
        const imports = text.replace(EMPTY_IMPORT, '');
        if (imports !== text) what.push('no longer imports a package that has nothing to import');
        text = imports;
        const renamed = new Set<string>();
        text = renameTypes(text, declared, renamed);
        text = typeKeywords(text, renamed);
        // The selector only told `memo anatomy generate` of MEMO 1.1 what to write.
        const selectors = replaceCode(text, /^[ \t]*part\s+(?:<[^>]*>\s*)?(?:\w+|'[^'\n]*')\s*:\s*(?:\w+::)?AnatomySelector\s*(?:;|\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\})[ \t]*\n?/gm, () => '');
        if (selectors !== text) renamed.add('no longer has an AnatomySelector, which selects nothing: the anatomy packages hold every structure');
        text = selectors;
        what.push(...renamed);
        text = importMoved(text, declared, what);
        // Two packages of 1.2 can be one now: one import is enough.
        if (what.length > 0) {
            const seen = new Set<string>();
            text = text.replace(/^[ \t]*(?:(?:public|private) )?import memo_[^;\n]*;[ \t]*\n/gm, line => seen.has(line) ? '' : (seen.add(line), line));
        }
        if (text !== before) edit(file, text, what);
    }
    ownAttributes(project);
    // The lists of values that are gone were only used by attributes that are.
    for (const [file, before] of [...texts]) {
        const text = replaceCode(before, /\b(?:RealizationStageKind|CrossCuttingConcernKind)::'?(\w+)'?/g, ([, value]) => `"${value}"`);
        if (text !== before) edit(file, text, ['a value of realizationStage or crossCuttingConcerns is text']);
    }
    nameAadl(project);
    const editor = join(projectRoot, 'syside.toml');
    if (!existsSync(editor)) return;
    const before = readFileSync(editor, 'utf8');
    const text = withPackageFolders(projectRoot, before);
    if (text !== before) edit(editor, text, ['names the folders of the packages the project uses']);
}

export const clearNames: Migration = { version: '2.0.0', change };
