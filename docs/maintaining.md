# 仓库结构与维护

面向维护者。安装与用法见 [README](../README.md)。

## 结构

```text
herbertgao-skills/
├─ .claude-plugin/marketplace.json   # Claude Code marketplace
├─ review-loop/ · council/ · opsx/ · eli5/ · journey-review/ # Claude Code plugins（openspec-better 在 opsx/ 内）
├─ skills/                           # 通用版 SOT（npx skills add 安装源）
├─ contracts/ · scripts/             # 契约定义 + 发布/同步/校验脚本
└─ evals/                            # skillgrade 行为 eval（见 evals/SKILLGRADE.md）
```

两份 SKILL.md：

| Skill | Claude Code plugin 版 | 通用版 SOT |
| --- | --- | --- |
| review-loop | [`review-loop/…/SKILL.md`](../review-loop/skills/review-loop/SKILL.md) | [`skills/review-loop/SKILL.md`](../skills/review-loop/SKILL.md) |
| council | [`council/…/SKILL.md`](../council/skills/council/SKILL.md) | [`skills/council/SKILL.md`](../skills/council/SKILL.md) |
| opsx | [`opsx/…/SKILL.md`](../opsx/skills/openspec-apply-change-subagent/SKILL.md) | [`skills/openspec-apply-change-subagent/SKILL.md`](../skills/openspec-apply-change-subagent/SKILL.md) |
| openspec-better | [`opsx/…/openspec-better/SKILL.md`](../opsx/skills/openspec-better/SKILL.md) | [`skills/openspec-better/SKILL.md`](../skills/openspec-better/SKILL.md) |
| eli5 | [`eli5/…/SKILL.md`](../eli5/skills/eli5/SKILL.md) | [`skills/eli5/SKILL.md`](../skills/eli5/SKILL.md) |
| journey-review | [`journey-review/…/SKILL.md`](../journey-review/skills/journey-review/SKILL.md) | [`skills/journey-review/SKILL.md`](../skills/journey-review/SKILL.md) |

## 哪份是权威(SOT)

- `skills/<skill>/SKILL.md` 是平台中立的通用版 SOT，通过 `npx skills add` 分发。
- `<plugin>/` 下的 Claude `SKILL.md` 必须与 `skills/<skill>/SKILL.md` 字节一致。宿主专用分支不再保留。
- `required_verbatim` 只机械守住 evaluator 会匹配的关键字面量，其余语义仍需人工 review。
- `skills/council/references/incumbent-draft-mode.md` 与 Claude package 中的同名 reference 字节一致。council 没有保证 mode。
- `skills/journey-review/assets/` 与 `references/` 的模板和故障目录必须同步到 Claude package；通用版与插件版的 `SKILL.md` 仍由契约校验保持字节一致。
- `skills/review-loop/bin/redact.py` 是共享的**可选** redactor SOT；review-loop / council 的通用、Claude 四份副本必须逐字节一致，但它不再是 review-loop 的通过前置。`skills/council/bin/safe_check.py` 是 council 输出脱敏 wrapper SOT，两份分发副本同样 byte-lock；`check-format.py` fail-closed 校验。

## 路由边界

路由按终点而非工件是否存在：架构 / 技术选择使用 `council`，即使已有草稿；找错、修复并迭代到 `APPROVE` 使用 `review-loop`；验证真实用户任务与业务后置条件使用 `journey-review`。`review-loop` 仅在审查范围需要真实业务证据且环境可安全运行时自主调用后者；`JOURNEY-BLOCKED` 是单独披露的验证缺口，不改变 `APPROVE` 的有限含义。前两者都需要时先运行 council。选择未写出之前不改稿。Council 的 incumbent-draft mode 保持草稿只读，结论是一段散文，不写决策记录，也不发终态 token。Journey Review 不以实现或测试推断通过；无法执行或验证时返回 `JOURNEY-BLOCKED`。

## Subagent 隔离不变量

- **只读审查、研究、规划**优先使用 tool-less worker、read-only tools 或 tool filtering。不得仅为了约束只读行为而请求 worktree；非 Git 目录不得请求 worktree。
- **写入任务**只有在 Git 工作树中、`HEAD` 可解析且确实需要独立副本或可归因并行写入时才使用 worktree。宿主创建失败时，能在共享树安全串行就降级串行；只清理确认未启动且无 diff 的临时树，已启动或已有 diff 的树必须保留并验收，不得把缺少 worktree 自行升级为停机条件。
- Skill 只描述所需能力与降级语义，不替宿主猜具体隔离参数。合法正向路径不变：Git 仓库中的显式并行写入隔离仍可使用 worktree，并保留独立副本中的修改。

## 契约校验

这些 skill 的 SKILL.md 带必须逐字保留的句子。错一个字符，闸门就静默失效。所以:

- [`contracts/format.json`](../contracts/format.json) 定义 required_verbatim pin、families 闭包，以及通用版与 Claude 副本的字节相等。
- [`scripts/check-format.py`](../scripts/check-format.py) 机械校验(每次 push 跑 CI,发版前再跑一遍);`--self-test` 证明这些检查确实能 fail。
- 有干净 `~/.agency-agents` checkout 时,会拿真实 catalog 验证路径表确实解析得到(避免 `Application Security Engineer` 之类解析到空)。

缺 catalog、sandbox 或 native worker 不阻断 review-loop 或 council，也不记录路由档。review-loop 首轮仍跑 CR 与 RC；领域专家可选，每个已选角色须由具体触点证明对口。council 能坐谁就坐谁，然后给出结论。opsx 仍按自身规则：解析不出角色就停该组。


## 发版

编码代理开 PR 时的 **subject / PR 标题前缀** 要求见仓库根 [AGENTS.md](../AGENTS.md)（与 `compute-next-release.sh` 一致）；勿在功能 PR 中自行 bump 版本或打 tag。

对齐 [pi-extensions](https://github.com/HerbertGao/pi-extensions) 的「合入可发版改动 → 自动版本 PR → 人工合入发布」；本仓库是 Claude plugins/skills，不用 changesets/npm。

1. **日常**：把 `feat` / `fix` 等合入 `main`。`release` 工作流在 `main` push 上先用 `git log -1 --pretty=%s` 判定 **commit subject**（不用整段 squash message）：若以 `chore(release):` 开头或 merge subject 含 `/release/v`，走发布；否则跑契约/marketplace 检查后，用 [`scripts/compute-next-release.sh`](../scripts/compute-next-release.sh) 按 **CalVer `YEAR.MONTH.SEQ`（Asia/Shanghai）** 计算下一版本：月份**不补零**（与既有 tag 如 `v2026.8.9` 一致，新月为 `2027.1.0` 而非 `2027.01.0`）；与最新 `v*` tag 同年同月则序号 +1，否则从 `当年.当月.0` 起；解析 tag/manifest 时接受带或不带前导零的月份。无 tag 时 manifest 仅当已在当月才作基数。已有 `release/v*` PR **仅当其版本仍等于算出的下一版且未打 tag** 时复用。在 `release/vN.N.N` 上跑 [`scripts/bump-version.sh`](../scripts/bump-version.sh)，**开或更新** PR，标题 `chore(release): 版本统一到 N.N.N`。
2. **人工审阅并合入版本 PR**（不要 auto-merge）。合入后 `publish-release` 会：
   - 校验 format contract、marketplace↔plugin 一致性、manifest 版本 == `N.N.N`
   - 在 bump commit 上打 annotated tag `vN.N.N`
   - **直接正式发布** GitHub Release（非 draft），notes 按 feat/fix/其他自动分组
3. **恢复 / 指定版本**（与自动 PR 共用同一路径，不打架）:
   - `scripts/release.sh 2026.10.2`
   - `gh workflow run release.yml -f version=2026.10.2`
4. 本地预览 bump 不推送：`scripts/release.sh 2026.10.2 --dry-run`

不要再本地 `git tag` + `git push --atomic`。若 tag 已存在于 origin，准备步骤会拒绝重复版本。

相关脚本：[`scripts/bump-version.sh`](../scripts/bump-version.sh)、[`scripts/compute-next-release.sh`](../scripts/compute-next-release.sh)、[`scripts/validate-marketplaces.sh`](../scripts/validate-marketplaces.sh)、[`scripts/release.sh`](../scripts/release.sh)、[`.github/workflows/release.yml`](../.github/workflows/release.yml)。

## ELI5 上游同步

`skills/eli5/SKILL.md` 的 metadata 同时固定上游 commit 与 blob；两份 `LICENSE.upstream` 必须存在、字节一致且保留原 MIT notice。`.github/workflows/eli5-upstream.yml` 每周比较上游 `main` blob，变化时按新 blob 创建 issue，只提醒人工 review，不自动更新提示词或许可证。

## 新增 skill

要改 4 处，缺一处就装不上：

1. `<plugin>/.claude-plugin/plugin.json` — Claude plugin manifest
2. `<plugin>/skills/<skill>/SKILL.md` — Claude 版
3. `.claude-plugin/marketplace.json` — 追加一条，否则 `/plugin install` 装不上
4. `skills/<skill>/SKILL.md` — 通用版 SOT（平台中立）
