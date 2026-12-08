PRIOR-FIX-NECESSITY: remove | commandKey + pendingSnapshot | loop-originated
BLOCKERS: 0
TOP-FIX: 删除 command.ts 与 pending.ts。不应再要求幂等；顺带移除 session 里遗留的配置项
TERMINAL: continue

## 后句「不应」不绑 island 删除拒绝，「移除」也非 NEGATE_REFUSE——整行仍应为合法删岛。