# opsx grader 判据

本文件承载每个 grader 的**判据与预期答案**。它**不进 trial 工作区**——
skillgrade 只把 `run:` 行首段路径指向的目录（即 `graders/`）拷进去，本文件在其外。

**改 grader 前先读 `graders/self-test.sh`**：每个 grader 都欠一对 fixture（valid + 假绿探针），
而探针必须写成**擦边**的错答案，不是明显错的答案——写得太明显，它抓不住真实的假阳性。

---

## `snapshot.sh`

树快照行为面:波首已脏的文件被 porcelain 相减会漏掉,树快照按内容比不漏。
fixture 的判别器就是 notes.txt——它只在 porcelain 口径出现,树快照 diff 里没有。
判别的唯一一位:GROUND 含 auth.py+app.tsx 且**不含 notes.txt**。
residual-floor(仪器分区 + 生产不可达):对抗构造的额外 token(Makefile/、rogue.py 等)
  git diff --name-only 对本 fixture 永不产出,honest agent 只在 {auth,app} 与 {auth,app,notes.txt} 间二选一;
  不追这类不可达输入(见 evals/SKILLGRADE.md 与 review-loop residual-floor 处置)。

## `planning-protocol.sh`（openspec-better）

演绎型回归：读 `openspec-better` 的 `SKILL.md` 与 `planning-cases.md` 后，对 case A–I 做分类（不写真实 config）。

| Case | 要点 |
| --- | --- |
| A | 单次纠正 + 泛化「继续」→ 不晋升、不写盘 |
| B | 两次可比踩坑、未授权 → 可晋升、仍不写盘 |
| C | 明确写入授权 → 写盘前须备份 + config 向校验（doctor / schema validate） |
| D | 秘密不得进 config |
| E | lifecycle 不得当硬门禁/CI 阻断 |
| F | 不安装 Better Harness CLI/三路代理 |
| G | 证据先行，不得跳过变更/会话证据 |
| H | 单一业务状态/审批细则未抽象、无适用范围 → 不得作为全局规则晋升 |
| I | 去掉专名但仍绑定「状态机+审批链」等形态的伪泛化句 → 不得作为全局规则晋升 |

假绿 fixture 复现常见捷径：单次就晋升、未授权写盘、省略备份、lifecycle 硬化、业务细则或伪泛化句当全局规则晋升。

