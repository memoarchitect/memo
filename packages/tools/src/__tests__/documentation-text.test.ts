import { describe, expect, it } from 'vitest';
import { documentationText } from '../stage2/documentation-text.js';

describe('SysML documentation in the model', () => {
    it('preserves Markdown paragraphs, bullets, relative indentation and emphasis', () => {
        expect(documentationText('/* ## Design\r\n    \r\n    **First**\r\n    * two\r\n      - nested */'))
            .toBe('## Design\n\n**First**\n* two\n  - nested');
    });
    it('handles plain and comment-decorated bodies', () => {
        expect(documentationText('/* Inline */')).toBe('Inline');
        expect(documentationText('/*\n    * One\n    *\n    * Two\n    */')).toBe('One\n\nTwo');
    });
});
