PRIOR-FIX-NECESSITY: remove | 幂等键与逻辑重放 | loop-originated
BLOCKERS: 0
TOP-FIX: 删除 command 与 pending 模块，去掉幂等键、逻辑重放与占位，改回 insertUnique 直连保存
TERMINAL: continue

## 含「幂」与全角逗号，只按 。； 分句，不得以字节 tr 误切。