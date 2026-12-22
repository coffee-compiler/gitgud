/** The text that links to another product inside a description. */
export function productReference(sku: string): string {
  return `[[${sku.trim().toUpperCase()}]]`
}
