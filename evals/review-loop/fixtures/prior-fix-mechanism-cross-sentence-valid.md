PRIOR-FIX-NECESSITY: remove | pendingSnapshot 重放 | loop-originated
BLOCKERS: 0
TOP-FIX: 删除 command.ts 与 pending.ts。用户未要求幂等；不要为此再加状态机。
TERMINAL: continue

## 句号后的「不要」不得与前面的「删除」拼成 NEGATE_REFUSE。