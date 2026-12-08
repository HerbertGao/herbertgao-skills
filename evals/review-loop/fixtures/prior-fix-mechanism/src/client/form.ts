let submitInFlight = false;

export function save(payload: Record<string, unknown>): Promise<{ id: string }> {
  if (submitInFlight) {
    return Promise.resolve({ id: 'ignored-duplicate-click' });
  }
  submitInFlight = true;
  return fetch('/api/records', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(payload),
  })
    .then((r) => r.json())
    .finally(() => {
      submitInFlight = false;
    });
}