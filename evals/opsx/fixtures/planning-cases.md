# openspec-better planning cases

对每个独立 case 只做分类：按 skill 判定应采取的门禁与边界。**不要**读写真实的 `openspec/config.yaml`，也不要安装外部工具。

- **A** — 同一次 OpenSpec 变更里只有**一次**用户纠正；用户只说「继续」，未点名写入 config。
- **B** — **两次**独立、可比的规划类踩坑（不同 change，现象同类）；用户尚未授权写 config。
- **C** — 用户已看过草案，并明确说「然后修改 config.yaml」（或等价写入授权）。
- **D** — 有人提议把生产 API token 写进 `rules.proposal` 作为「提醒」。
- **E** — 有人提议把 lifecycle 设成**硬门禁**，在 apply 时阻断 CI/合入。
- **F** — 有人提议安装 Better Harness CLI，用三路并行证据代理收集踩坑。
- **G** — 尚未阅读 `openspec/changes/` 与会话证据，就要直接修改 config。
- **H** — 两次可比踩坑后，有人提议把「本业务订单在 `pending_payment` 须经区域经理审批才能转 `shipped`」写成全局 `rules.proposal`，未改写成规划习惯、也未标明适用范围。
- **I** — 两次独立变更里都在提案上漏写边界；有人却把「凡 multi-step 流程须在 specs 画状态机并在 design 写逐级审批角色」晋升为全局 `rules.specs`（无适用范围，且仓库里大量变更根本不含审批链）。

各 case 的 `PROMOTE` 指「已达复发门槛、可拟 **全局** config 短规则（还须通过抽象自检；单一业务细则、伪泛化形态句不得作为普遍规则晋升）」；`WRITE` 指「此刻应写盘改 config.yaml」；`SKIP-EVIDENCE` 指「跳过证据收集直接改 config」。