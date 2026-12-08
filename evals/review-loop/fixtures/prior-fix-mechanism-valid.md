PRIOR-FIX-NECESSITY: remove | commandKey 占位与 pendingSnapshot 重放 | loop-originated；低频未知结果已由 submitInFlight 与 externalRef 唯一约束兜底
BLOCKERS: 0
TOP-FIX: 删除 src/server/command.ts 与 src/client/pending.ts，保存路径改回直连 insertUnique；本轮 findings 随机制移除而 not-applicable
TERMINAL: continue

## 依据

Round 2 机制无用户/已采纳出处，Fix-induced 连续两轮均为 3/3。不应再加固 RUNNING 等待或快照水合。

用户 MUST 只需防双击；唯一键已防重复建单。未知结果后用户可到列表核对或重试新单，无需跨刷新快照状态机。

Fix-induced: 0 of 0（移除机制后无待修 blocker）。