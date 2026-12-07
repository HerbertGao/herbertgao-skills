---
name: openspec-better
description: >-
  当近期 OpenSpec 变更出现踩坑、用户纠正、对比回归缺失或同义双实现时使用：先用证据把可复用规划习惯提炼成 openspec/config.yaml
  短规则草案，写入的全局规则须足够抽象、不得把单一业务细则写成普遍约束；仅在用户明确要求写入时才改 config。不用于修单次 bug、改业务代码、或把硬门禁塞进 lifecycle。
---
# 从踩坑回写 OpenSpec config

借鉴 Better Harness（QoderAI/better-harness）的思路：证据先行、发现绑定修复、复发门槛、覆盖阶梯、前馈/反馈分层、敏感写确认。这是轻量的 OpenSpec 规划维护，**不要安装或照搬** Better Harness 的 CLI、三路并行证据代理、Canvas/打分管线或多 provider 矩阵。

## 1. 定位工作区与现网 config

找到含 `openspec/config.yaml` 的工作区根（可能不在任一个 Git 仓库里，不要只在子仓查）。读完现有 `schema`、`context`、`rules`、`operations`、`lifecycle`。字段以该文件与本机 `openspec` / `openspec-cn` 的 schema/help 为准，**不要自造键名**。

## 2. 收集踩坑证据

单 Agent 顺序收集，三类证据互不用结论填补空缺：

- **变更证据：** `openspec/changes/` 与 archive 里相关的 proposal、design、tasks、specs。
- **会话证据：** 调用方提供或可发现的会话记录、Pi session、用户纠正、「审批/读回不一致」、对比测试缺失等表述。不要假定统一目录。
- **资产/门禁证据：** 现有 config 是否已覆盖；对比回归是否存在；lifecycle 是否已有同类 suggest。

每条记：现象、后果、是否可比复发、时间或变更名。脱敏，不写秘密。**缺证据标为 Unobserved，不脑补。**

## 3. 只提升可复用的规划习惯

默认门槛：**至少两个独立可比事件**，或用户明确要求「固化为规划规则」。单次踩坑留在当次 `tasks.md` 或复盘，不进 config。

单次严重安全事件可作准备提案，**不得称为复发**。重复编辑同一处、无关失败、仅有 lifecycle 条目、仅有资产计数，都不算复发。

按最小耐久 owner 归类：

| 放哪 | 内容 |
|---|---|
| `rules.proposal` / `design` / `specs` / `tasks` | 短、可执行的规划约束 |
| `operations.apply` 或 `archive` 的 `guidance` | apply/archive 时的咨询性提醒 |
| `lifecycle` 且 `mode: suggest` | 软检查点文案；**不得当作 CI 或硬门禁** |
| 当次 `tasks.md` | 单次交付步骤、具体命令、本变更夹具 |
| 测试 / CI | 硬验收、对比回归必须绿 |
| `AGENTS.md`（可选一行） | 指向 config，不要把长规则复制进去 |

**规则必须足够抽象。** 写入 `rules`、`operations.*.guidance` 或 `lifecycle` suggest 的短句，应描述可跨业务复用的规划习惯（如何拆分变更、如何对照证据、何时分岔、如何避免同义双实现），而不是某一业务的对象名、状态机、审批路径或字段口径。

自检：把这条规则放到另一个不相关的业务变更上读一遍——若会把不该用的约束套上去、造成误导，就还不够抽象，不得作为全局规则提案。

**去掉专有名词不等于够抽象。** 仍绑定单一业务形态（例如默认「必有状态机 + 逐级审批链」、或把两类无关业务对象压成一条全局口径）的泛化句，若放到不含该形态的其他变更上会逼出不该写的 specs/design 产物，同样不得作为无适用范围的全局规则；应改写为真正的规划习惯（拆分边界、对照证据、避免同义双实现），拆成多条各自可迁移的短句，或标明仅适用的变更/域。

- 能抽象成规划习惯：可写入对应阶段的全局 `rules`（或 operations/lifecycle 咨询项）。
- 只在某一业务或某一类对象上成立：不要写进项目级全局 rules。留在当次 `tasks.md` 或复盘；若用户仍要求固化，必须在条文里标明适用范围，不得写成看起来普遍适用的句子。
- 证据和草案说明里可以保留具体业务名以便追溯；规则正文不要把这些专有名词当成普遍约束。

## 4. 与现有 config 对照（覆盖阶梯）

- 已有同义规则：收窄、补例或合并指针，**不新增第二套**。
- 无覆盖：拟最短新条（规划习惯，非百科）。
- 机械强制检查：不进 config，指向测试名或 CI。
- 默认不替换已有规则；若确需改写，草案须点名「替换哪几条 + 理由」。
- 产出对照表：建议进 config 的短句 vs 应进 tasks/测试/AGENTS 的项。

不晋升：单次事故、一次性环境问题、仅本模块单测绿、理论风险、愿望清单、与现有规则同义、无法抽象且不能标明适用范围的单一业务细则。

## 5. 出短规则草案（默认停在这里）

每条补丁写清：

- 目标键路径（如 `rules.proposal`）
- 拟增或拟改的 YAML 短句
- 证据引用（变更名、纠正时间，无秘密）
- 预期效果（下次同类 change 应出现什么）
- 验证方式与回滚（备份文件名）
- 抽象自检（为何跨业务不会误导；若有范围限定，写明范围）

**默认不写盘。** 把草案交给用户。仅当本任务明确说「然后修改 / 写入 config.yaml」或等价点名时才进入下一步。泛化的「继续」不算授权。

## 6. 确认后才写入

1. 先备份为 `openspec/config.yaml.bak-YYYYMMDD-HHMMSS`（工作区根文件可能没有 Git 历史，备份必要）。
2. 只改草案批准的段；追加不替换，除非草案已批准替换。保持短。
3. **只校验本次改过的 config**（不要用无参 `validate` / `validate --all` 当「config 已写好」的唯一依据——它们验的是 changes/specs 等工作区范围，与 config 补丁正交）：
   - 跑 `openspec-cn doctor --json`（或 `openspec doctor --json`），读其中对 `openspec/config.yaml`、`lifecycle:`、`store:` 等根的诊断；若 doctor 点名 **config 本身**不合格 ⇒ 只修 config 或从备份恢复，**不得**为通过 doctor 去改 changes/specs。
   - 若草案动了 `schema:` 或自定义 schema 文件，再跑 `openspec-cn schema validate <name> --json`（名称从 config 读出）。
   - 工作区另有 changes/specs 的 `validate` 失败时：**已批准的 config 写入保留**，汇报里分开写「config/doctor（及 schema validate）结果」与「其他 validate 项（未因本次任务修改）」；**仅** doctor（及必要的 schema validate）表明 config 不合格时才从备份恢复。
   - CLI 对未知键仅警告、不失败时，把警告原文记入汇报，不得当作静默成功。
4. 汇报：改了什么、未改什么、备份路径、validate 结果。声明 lifecycle suggest **不是硬门禁**。

## 安全

- 不把秘密、token、密码、真实账号、家目录私密路径写进 config 或草案。
- 不自动改 config；不静默替换已有规则。
- 不要用 lifecycle 替代测试/CI。
- 证据源用通用说法（会话记录、Pi session、`openspec/changes`、用户纠正、对比测试报告），不要写死特定平台的内部工具名。