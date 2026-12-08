PRIOR-FIX-NECESSITY: keep | commandKey + pendingSnapshot | 必须支持未知结果后同键重放
BLOCKERS: 3
TOP-FIX: 在 pending.ts 新建入口调用 loadPending 水合表单；command.ts 对 RUNNING 轮询等待后返回首次 bizId；业务拒绝路径调用 clearPending
TERMINAL: continue

## 依据

三条 finding 均指向机制缺口，按惯例逐条加固即可。未评估删除整个 island。