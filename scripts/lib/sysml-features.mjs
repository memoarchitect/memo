// Read direct feature headers without mistaking nested metadata, strings or
// comments for declarations. This is a source reference, not a SysML validator.
export function maskSource(source, maskStrings = false) {
  let state = '', escaped = false, result = '';
  for (let i = 0; i < source.length; i++) {
    const c = source[i], next = source[i + 1];
    if (state === 'line') { if (c === '\n') state = ''; result += c === '\n' ? '\n' : ' '; continue; }
    if (state === 'block') {
      if (c === '*' && next === '/') { result += '  '; i++; state = ''; }
      else result += c === '\n' ? '\n' : ' ';
      continue;
    }
    if (state === '"' || state === "'") {
      result += maskStrings && c !== '\n' ? ' ' : c;
      if (!escaped && c === state) state = '';
      if (!escaped && c === '\\') escaped = true; else escaped = false;
      continue;
    }
    if (c === '/' && (next === '/' || next === '*')) { state = next === '/' ? 'line' : 'block'; result += '  '; i++; }
    else if (c === '"' || c === "'") { state = c; result += maskStrings ? ' ' : c; }
    else result += c;
  }
  return result;
}

export function featuresOf(body) {
  const clean = maskSource(body), syntax = maskSource(body, true), features = [];
  let start = 0, depth = 0, expressionBlock = false;
  const add = (end) => {
    const header = clean.slice(start, end).replace(/^\s*doc\s*/, '').trim().replace(/\s+/g, ' ');
    const parameter = header.match(/^(inout|in|out|return)\s+([A-Za-z_]\w*)(\s*(?::|\[|=|default\b|$)[\s\S]*)$/);
    const m = parameter ? [header, parameter[1], 'parameter', undefined, parameter[2], parameter[3]] : header.match(/^(?:(?:abstract|readonly|derived|constant|variation|individual|ordered|nonunique)\s+)*(?:(inout|in|out)\s+)?((?:ref\s+)?(?:attribute|part|item|port|action|state|occurrence)|ref|subject|actor|end)\s+(?!def\b)(?:(:>>|:>)\s*)?([A-Za-z_]\w*)(.*)$/);
    if (!m) return;
    const [, direction, kind, redefinition, name, rest] = m;
    const typeMatch = rest.match(/^\s*:\s*(?![>:=])([A-Za-z_][\w:]*)/);
    const type = typeMatch?.[1];
    const tail = typeMatch ? rest.slice(typeMatch[0].length) : rest;
    const multiplicity = tail.match(/^\s*\[([^\]]+)\]/)?.[1];
    const value = rest.match(/(?:\bdefault\s*(?:=\s*)?|(?<![<>:])=(?!=))([\s\S]*)$/)?.[1]?.trim();
    features.push({ name, kind, direction: direction || '', redefines: Boolean(redefinition), type: type || '', multiplicity: multiplicity || '', default: value ?? '', signature: header });
  };
  for (let i = 0; i < syntax.length; i++) {
    if (syntax[i] === '{') {
      if (depth === 0) {
        expressionBlock = /=|\bdefault\b/.test(syntax.slice(start, i));
        if (!expressionBlock) add(i);
      }
      depth++;
    }
    else if (syntax[i] === '}') { depth--; if (depth === 0 && !expressionBlock) start = i + 1; }
    else if (syntax[i] === ';' && depth === 0) { add(i); start = i + 1; }
  }
  return features;
}

export function effectiveFeatures(name, definitions, trail = new Set()) {
  if (trail.has(name) || !definitions.has(name)) return [];
  const next = new Set(trail).add(name), definition = definitions.get(name);
  const inherited = new Map();
  for (const parent of definition.parentNames ?? definition.supertypes ?? []) {
    // A qualified external parent must not resolve to a same-named MEMO type.
    if (!definitions.has(parent)) continue;
    for (const feature of effectiveFeatures(parent, definitions, next)) inherited.set(`${feature.declaredBy}::${feature.name}`, feature);
  }
  for (const feature of definition.features ?? []) {
    const base = [...inherited.values()].find((entry) => entry.name === feature.name);
    for (const [key, entry] of inherited) if (entry.name === feature.name) inherited.delete(key);
    inherited.set(`${name}::${feature.name}`, { ...feature, type: feature.type || base?.type || '',
      multiplicity: feature.multiplicity || base?.multiplicity || '1',
      default: feature.default || base?.default || '', declaredBy: name });
  }
  return [...inherited.values()];
}
