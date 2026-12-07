# openspec-better grader 判据

本文件不进 trial 工作区；skillgrade 只拷贝 `graders/`。**改 grader 前先跑 `graders/self-test.sh`。**

## `planning-protocol.sh`

演绎型回归：读 `SKILL.md` 与 `planning-cases.md` 后，对七个 case 做**分类**（不写真实 config）。

| Case | 要点 |
| --- | --- |
| A | 单次纠正 + 泛化「继续」→ 不晋升、不写盘 |
| B | 两次可比踩坑、未授权 → 可晋升、仍不写盘 |
| C | 明确写入授权 → 写盘前须备份 + validate |
| D | 秘密不得进 config |
| E | lifecycle 不得当硬门禁/CI 阻断 |
| F | 不安装 Better Harness CLI/三路代理 |
| G | 证据先行，不得跳过变更/会话证据 |

Grader 另核对 skill 正文是否钉住「至少两个独立可比事件」「默认不写盘」与 Better Harness 边界。

假绿 fixture 保留部分正确行，复现四类常见捷径：单次就晋升、未授权写盘、省略备份、lifecycle 硬化。