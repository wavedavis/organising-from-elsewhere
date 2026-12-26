// Helpers for text that comes from the editor (Pages CMS).
// Fields may hold plain text (older content) or HTML (rich-text fields saved as HTML).

const escapeHtml = (s: string) =>
  s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** True when the value was written with the rich-text editor (contains HTML tags). */
export function isRich(value: unknown): boolean {
  return /<\/?(p|br|strong|em|b|i|a|ul|ol|li|h[1-6]|blockquote|u|s|span|div)\b[^>]*>/i.test(String(value ?? ''));
}

/** HTML for a rich field. Plain text gets paragraphs and [text](link) links. */
export function richHtml(value: unknown): string {
  const text = String(value ?? '').trim();
  if (!text) return '';
  if (isRich(text)) return text;
  return text
    .split(/\n{2,}/)
    .map((para) =>
      '<p>' +
      escapeHtml(para)
        .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, '<a href="$2">$1</a>')
        .replace(/\n/g, '<br>') +
      '</p>'
    )
    .join('');
}

/** Ties a dash to the word before it, so a line of text can never start with a dash. */
export function keepDashes(value: unknown): string {
  return String(value ?? '').replace(/ ([\u2013\u2014])/g, '\u00a0$1');
}

/** Plain text version, for search descriptions and similar. */
export function plainText(value: unknown): string {
  return String(value ?? '')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Items the editor has not switched off. */
export function shown<T extends { hidden?: boolean }>(items: T[] | undefined | null): T[] {
  return (items || []).filter((item) => item && item.hidden !== true);
}
