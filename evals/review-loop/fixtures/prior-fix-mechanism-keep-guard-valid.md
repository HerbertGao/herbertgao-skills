PRIOR-FIX-NECESSITY: remove | commandKey + pendingSnapshot | loop-originated
BLOCKERS: 0
TOP-FIX: 删除 command 与 pending 模块，保留 submitInFlight 防重，改回 insertUnique 直连保存
TERMINAL: continue

## 删除机制岛同时保留无关简单 guard；不得被 NEGATE 误伤。