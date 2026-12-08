import { insertUnique } from './store.js';

type Slot = { status: 'RUNNING' | 'DONE'; bizId?: string; dto?: Record<string, unknown> };

const slots = new Map<string, Slot>();

export function acquireOrWait(commandKey: string, dto: Record<string, unknown>): { id: string } {
  let slot = slots.get(commandKey);
  if (!slot) {
    slot = { status: 'RUNNING', dto };
    slots.set(commandKey, slot);
    const { id } = insertUnique(String(dto.externalRef ?? commandKey));
    slot.status = 'DONE';
    slot.bizId = id;
    return { id };
  }
  if (slot.status === 'RUNNING') {
    throw new Error('command in progress');
  }
  return { id: slot.bizId! };
}