/** SysML text without its comments and strings, for finding the names it uses. A name in single quotes stays. */
export const codeOf = (text: string): string =>
    text.replace(/'(?:[^'\\\n]|\\.)*'|\/\*[\s\S]*?\*\/|\/\/[^\n]*|"(?:[^"\\]|\\.)*"/g, found => found.startsWith("'") ? found : ' ');
