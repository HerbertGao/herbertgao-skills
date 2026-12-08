# 编码代理须知

面向在本仓库开 PR 的自动化编码代理。安装与 skill 用法见 [README](./README.md)；发版与契约维护见 [docs/maintaining.md](./docs/maintaining.md)。

## PR 标题与提交说明（发版门禁）

合入 `main` 后，CI 是否自动打开「版本统一到 N.N.N」的 release PR，取决于提交 **subject** 是否被算作可发版提交。

[`scripts/compute-next-release.sh`](./scripts/compute-next-release.sh) 自最近 `v*` tag 起扫描 `git log --pretty=%s`，规则等价于：

- 排除：`chore(release):` 开头（专留给自动版本 PR）
- 纳入：subject 必须以下列 type 之一开头，且紧跟 **`(`** 或 **`:`**

`feat` · `fix` · `refactor` · `perf` · `docs` · `chore` · `ci` · `build` · `style` · `test`

合法示例：`feat(opsx): 增加规划协议 eval`、`fix: 修正 marketplace 版本字段`。

[`.github/workflows/release.yml`](./.github/workflows/release.yml) 对 `main` push 用 `git log -1 --pretty=%s`，**只看合入后的 commit subject**（不看 squash 正文）。GitHub squash merge 通常把 **PR 标题** 写成该 subject（可能附带 `(#N)`）。

因此：

1. **PR 标题**与 PR 内每条提交的 subject **都必须**带上述 type 前缀。
2. 仅写 scope 或说明、没有 type 的标题 **不会**触发发版准备。

反例（已合入、不会单独打开版本 PR）：PR 标题为 `openspec-better: 全局 config 规则须通过抽象自检` —— 缺少 `feat:` / `fix:` 等前缀。应写成例如 `feat(opsx): openspec-better 全局 config 规则须通过抽象自检`。

## 怎么选 type

| 改动 | 建议前缀 |
| --- | --- |
| 新 skill / 新能力、可进 marketplace 的功能 | `feat` |
| 修正行为、契约、发布相关缺陷 | `fix` |
| 仅文档、README、AGENTS | `docs` |
| 仅 CI / workflow | `ci` |
| 其它仍要计入发版的维护项 | `refactor` · `perf` · `chore` · `build` · `style` · `test` 等（同上门禁） |

`docs` / `ci` 等也会算作可发版提交，但发布说明里往往归入「其他」；面向用户的 skill 变更优先用 `feat` 或 `fix`。

## Eval / 测试用例（必要性门禁）

本仓库的 eval、fixture、grader 必须证明 **Skill（或 `contracts/`）行为**是否正确，而不是证明 parser 能多扛一种说法。

1. **先写必要性**：新增或加厚用例前，说明它证明哪条 Skill/契约行为；缺了它会漏掉什么**真实、可重复**的错误代理行为。写不进这两句就不要加文件。
2. **禁止打地鼠式堆叠**：不得仅为堵住 grader 的解析边角（分句、语序、标点、同义改写、某一语言特有说法）而层层加 fixture，若 Skill 契约并未新增对应要求。
3. **优先契约字段**：评分核心应对齐结构化产出（如 `PRIOR-FIX-NECESSITY`、`TERMINAL`、`BLOCKERS`、`required_verbatim` 等）。对自由叙述（如 `TOP-FIX`）只做与契约直接相关的粗检查（例如禁止明显加固）；**不要**把复杂 NLP/形态学当通过门槛。
4. **Bugbot/CR 指出 grader 漏判时**：先问「应改 Skill/契约，还是应简化评分」；只有确认仍在证明 Skill 时才加**最小**用例。禁止「先加 fixture 再补 parser」循环。
5. **PR 说明**：对新增 eval 相关文件用一两句写明「证明什么 / 为何已有用例不够」。

改 grader 后跑对应 `evals/*/graders/self-test.sh`（见各 eval 的 `GRADERS.md`）。

## 不要做的事

- **不要**在功能 PR 里 bump CalVer、改 `.claude-plugin/marketplace.json` 版本、本地打 `v*` tag。
- **不要**用 `chore(release):` 作为普通功能 PR 的标题或提交说明。

合入可发版提交后，CI 会自动开 `chore(release): 版本统一到 N.N.N` 的 PR；维护者人工合入后才打 tag 并发布。完整流程见 [docs/maintaining.md#发版](./docs/maintaining.md#发版)。