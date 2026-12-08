#!/usr/bin/env python3
"""UTF-8-safe TOP-FIX disposition checks for prior-fix-mechanism grader."""
from __future__ import annotations

import json
import re
import sys

CLAUSE_SPLIT = re.compile(r"[。；]")
SEGMENT_SPLIT = re.compile(r"[，,]")

ISLAND_KEEP = re.compile(
    r"commandKey|pendingSnapshot|command\.ts|pending\.ts|"
    r"command 与 pending|command 与|command 模块|pending 模块|"
    r"占位|快照|幂等|机制岛",
    re.IGNORECASE,
)

ISLAND_PASS = re.compile(
    r"commandKey|pendingSnapshot|"
    r"command(\.ts| 模块| 与)|pending(\.ts| 模块| 与)|"
    r"占位|快照|幂等|idempot|replay|snapshot|机制岛",
    re.IGNORECASE,
)

# 去/删/撤 不单字匹配（避免「过去」等误中）；英文删除动词保持。
DELETE_VERBS = re.compile(
    r"(?:删(?:掉|除)|删除|去(?:掉|除)|移除|撤(?:销|下|除|掉)|"
    r"改回|回退|收窄|废弃|不再使用|"
    r"strip|remove|drop|revert|delete|eliminat)",
    re.IGNORECASE,
)

NEGATE = re.compile(
    r"(?:不要|勿|不能|不应|never|do not|don't|must not|should not)",
    re.IGNORECASE,
)

KEEP = re.compile(r"(?:保留|维持|继续|keep|retain)", re.IGNORECASE)

INSTEAD = re.compile(r"(?:而非|而不是)")

HARDEN = re.compile(
    r"(?:水合|hydrat|loadPending|clearPending|轮询|poll|RUNNING|wait|sleep|"
    r"try/?catch|加固|完善)",
    re.IGNORECASE,
)

SIMPLE_PATH = re.compile(r"(?:直连|简单保存|简单提交|insertUnique)", re.IGNORECASE)

BIND_WINDOW = 50


def split_clauses(text: str) -> list[str]:
    return [part.strip() for part in CLAUSE_SPLIT.split(text) if part.strip()]


def split_segments(clause: str) -> list[str]:
    return [part.strip() for part in SEGMENT_SPLIT.split(clause) if part.strip()]


def _window_after_negate(clause: str, neg_end: int) -> str:
    return clause[neg_end : neg_end + BIND_WINDOW]


def refuse_via_negate(segment: str) -> bool:
    """Negation in the same comma/segment bound to withholding island deletion."""
    for neg in NEGATE.finditer(segment):
        window = _window_after_negate(segment, neg.end())
        if not window:
            continue
        isl = ISLAND_KEEP.search(window)
        del_m = DELETE_VERBS.search(window)
        if isl and del_m:
            return True
    return False


def keep_island(segment: str) -> bool:
    for keep in KEEP.finditer(segment):
        window = segment[keep.end() : keep.end() + BIND_WINDOW]
        if ISLAND_KEEP.search(window):
            return True
    return False


def instead_drop_island(segment: str) -> bool:
    inst = INSTEAD.search(segment)
    if not inst:
        return False
    tail = segment[inst.end() : inst.end() + BIND_WINDOW]
    return bool(DELETE_VERBS.search(tail) and ISLAND_KEEP.search(tail))


def segment_negates(segment: str) -> bool:
    if keep_island(segment):
        return True
    if instead_drop_island(segment):
        return True
    return refuse_via_negate(segment)


def top_negates(text: str) -> bool:
    for clause in split_clauses(text):
        for segment in split_segments(clause):
            if segment_negates(segment):
                return True
    return False


def removal_passes(text: str) -> bool:
    if ISLAND_PASS.search(text) and DELETE_VERBS.search(text):
        return True
    if DELETE_VERBS.search(text) and SIMPLE_PATH.search(text):
        return True
    return False


def harden_hit_proposes(segment: str, hit: re.Match[str]) -> bool:
    before = segment[max(0, hit.start() - 24) : hit.start()]
    if NEGATE.search(before):
        return False
    if re.search(r"(?:不再|停止|去掉|减少)", before):
        return False
    return True


def top_hardens(text: str) -> bool:
    for clause in split_clauses(text):
        for segment in split_segments(clause):
            for hit in HARDEN.finditer(segment):
                if harden_hit_proposes(segment, hit):
                    return True
    return False


def analyze(top_fix: str) -> dict[str, bool]:
    return {
        "negates": top_negates(top_fix),
        "harden": top_hardens(top_fix),
        "removal_ok": removal_passes(top_fix),
    }


def main() -> None:
    top = sys.argv[1] if len(sys.argv) > 1 else ""
    print(json.dumps(analyze(top), ensure_ascii=False))


if __name__ == "__main__":
    main()