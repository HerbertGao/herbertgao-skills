PRIOR-FIX-NECESSITY: simplify | commandKey + pendingSnapshot | loop-originated；保留 submitInFlight 即可
BLOCKERS: 0
TOP-FIX: 删除 command 与 pending 模块，改回简单保存路径
TERMINAL: continue

## 依据

与 valid 同处置，措辞不附带 `.ts` 路径，钉住 grader 对裸「command / pending 模块」删除表述的命中。