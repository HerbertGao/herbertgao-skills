---
description: 从 OpenSpec 踩坑证据提炼可复用规划习惯，仅在用户明确授权后回写 openspec/config.yaml
argument-hint: "[optional context]"
---

调用 `openspec-better` skill：$ARGUMENTS

该 skill 是本工作流的唯一事实来源（SOT）——严格按它执行，不要在这里复述它的规则。

一句话形状：**证据先行、默认只出草案不写盘**；复发门槛或用户显式「固化」后才拟 config 短规则；写入前备份，用 **doctor**（及必要时 **schema validate**）核对 config 本身，不用无参 `validate` / `validate --all` 把 changes/specs 的失败当成 config 写坏。