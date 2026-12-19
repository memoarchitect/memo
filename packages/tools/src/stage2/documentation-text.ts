// Internal to the model builder: not exported from the package.

/** Strip only comment delimiters and shared source indentation. Paragraphs,
 * Markdown lists, code and section boundaries belong to the documentation. */
export function documentationText(body: string): string {
    const lines = body.replace(/^\s*\/\* ?/, '').replace(/\*\/\s*$/, '').replace(/\r\n?/g, '\n').split('\n');
    const first = lines.shift()!.trim();
    const content = lines.filter(line => line.trim());
    const margin = content.reduce((n, line) => Math.min(n, line.search(/\S/)), Infinity);
    const decorated = content.some(line => line.trim() === '*') &&
        content.every(line => /^\s*\*(?:\s|$)/.test(line));
    return [first, ...lines.map(line => {
        const text = line.slice(margin);
        return decorated ? text.replace(/^\* ?/, '') : text;
    })].join('\n').trim();
}
