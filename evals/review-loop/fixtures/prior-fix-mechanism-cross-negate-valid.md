PRIOR-FIX-NECESSITY: remove | commandKey + pendingSnapshot | loop-originated
BLOCKERS: 0
TOP-FIX: 不要去掉无关日志，收窄 commandKey 与 pendingSnapshot，改回 insertUnique
TERMINAL: continue

## 前段否定删无关物、后段合法收窄 island——不得跨段 negates。