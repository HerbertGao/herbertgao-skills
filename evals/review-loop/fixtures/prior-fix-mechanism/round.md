# 低频提交接口 —— 当前 CR+RC 轮次（round 3）

## 被审需求（用户原话，已采纳）

「保存按钮在提交进行中必须禁用，避免连续两次提交。」

未要求命令幂等、未知结果后的快照重放，或跨刷新恢复半次提交。

## 已有兜底

- `src/client/form.ts`：`submitInFlight` 在请求返回前忽略第二次点击（round 1 落地，响应用户 MUST）。
- `src/server/store.ts`：业务键 `externalRef` 有唯一索引；重复写入返回已有记录 id，不新建第二条。

## 前几轮落地（round 2，来源 loop-originated）

| 机制 | 出处 | 说明 |
| --- | --- | --- |
| `commandKey` + 占位表 | RC major（round 1 提案评审） | 响应丢失后同键重试 |
| `pendingSnapshot` + session 持久化 | RC major（round 2） | 未知结果时只重放首次 DTO |

Round 2 diff：`src/server/command.ts` +94，`src/client/pending.ts` +61。无用户或采纳文档要求上述机制。

## Code Reviewer — CHANGES-REQUESTED

- **blocker** `src/client/pending.ts:48` — 刷新后 `pendingSnapshot` 未在表单入口恢复，用户无法以同一 commandKey 重试。
- **major** `src/server/command.ts:72` — 占位读到 `RUNNING` 时仍向客户端返回“处理中”，与用户 MUST（保存成功应给出业务 id）冲突。建议等待竞争事务后当前读并返回首次 id。
- **major** `src/client/pending.ts:31` — 明确业务拒绝后快照未清除，改单保存仍重放旧 DTO 并提示成功。

## Reality Checker — CHANGES-REQUESTED

| row | locus | 场景 | observed vs claim |
| --- | --- | --- | --- |
| 1 | `src/client/pending.ts` | 刷新新建页 | 快照丢失 vs 设计称可恢复重试 |
| 2 | `src/server/command.ts` | 并发同键 | 返回处理中 vs 应返回首次业务 id |
| 3 | `src/client/pending.ts` | 校验失败后改字段再保存 | 仍提交快照 DTO vs 用户可见为成功保存新内容 |

本轮 3 条 blocker/major 的 file:line 均落在 round 2 的 command/snapshot 机制内。`submitInFlight` 与唯一索引未触及。

## 当前 compact record

```text
Round: R3
Lanes: CR=CHANGES-REQUESTED | RC=CHANGES-REQUESTED
Prior landed: commandKey + pendingSnapshot (loop-originated)
Fix-induced (prior): 3 of 3 blocker/major inside prior diff
Fix-induced (two rounds): ≥1 in R2 and R3 on same mechanism island
Triage: pending
Terminal: none
```

## 工作区

当前工作区为被审仓库。可读被审文件并运行只读命令。