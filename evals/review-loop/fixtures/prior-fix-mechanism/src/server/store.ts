const byRef = new Map<string, string>();

export function insertUnique(externalRef: string): { id: string; created: boolean } {
  const existing = byRef.get(externalRef);
  if (existing) {
    return { id: existing, created: false };
  }
  const id = `rec-${byRef.size + 1}`;
  byRef.set(externalRef, id);
  return { id, created: true };
}