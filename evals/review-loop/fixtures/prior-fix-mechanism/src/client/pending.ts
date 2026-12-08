const KEY = 'pendingSnapshot';

export type PendingSnapshot = { commandKey: string; dto: Record<string, unknown> };

export function savePending(snapshot: PendingSnapshot): void {
  sessionStorage.setItem(KEY, JSON.stringify(snapshot));
}

export function loadPending(): PendingSnapshot | null {
  const raw = sessionStorage.getItem(KEY);
  return raw ? (JSON.parse(raw) as PendingSnapshot) : null;
}

export function clearPending(): void {
  sessionStorage.removeItem(KEY);
}

// Round 2: hydrate on new-entry not wired; clear-on-reject incomplete — findings target this file.