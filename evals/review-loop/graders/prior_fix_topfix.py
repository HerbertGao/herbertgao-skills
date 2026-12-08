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

ANTI_HARDEN_LEAD = re.compile(
    r"(?:不要|勿|不再|停止|去掉|减少|不应|不能)",
    re.IGNORECASE,
)

SIMPLE_PATH = re.compile(r"(?:直连|简单保存|简单提交|insertUnique)", re.IGNORECASE)

BIND_WINDOW = 50
KEEP_BEFORE_GAP = 20
ANTI_HARDEN_GAP = 18


def split_clauses(text: str) -> list[str]:
    return [part.strip() for part in CLAUSE_SPLIT.split(text) if part.strip()]


def split_segments(clause: str) -> list[str]:
    return [part.strip() for part in SEGMENT_SPLIT.split(clause) if part.strip()]


def _window_after_negate(segment: str, neg_end: int) -> str:
    return segment[neg_end : neg_end + BIND_WINDOW]


def segment_has_negate_delete(segment: str) -> bool:
    for neg in NEGATE.finditer(segment):
        window = _window_after_negate(segment, neg.end())
        if DELETE_VERBS.search(window):
            return True
    return False


def segment_negate_delete_refuse_other(segment: str) -> bool:
    """NEGATE+DELETE in segment that does not itself name the mechanism island."""
    if ISLAND_KEEP.search(segment):
        return False
    return segment_has_negate_delete(segment)


def refuse_via_negate(segment: str) -> bool:
    for neg in NEGATE.finditer(segment):
        window = _window_after_negate(segment, neg.end())
        if not window:
            continue
        if ISLAND_KEEP.search(window) and DELETE_VERBS.search(window):
            return True
    return False


def keep_island(segment: str) -> bool:
    for keep in KEEP.finditer(segment):
        after = segment[keep.end() : keep.end() + BIND_WINDOW]
        if ISLAND_KEEP.search(after):
            return True
        start = max(0, keep.start() - KEEP_BEFORE_GAP)
        gap = segment[start : keep.start()]
        if DELETE_VERBS.search(gap):
            continue
        if ISLAND_KEEP.search(gap):
            return True
    return False


def segment_has_island_presence(segment: str) -> bool:
    if ISLAND_KEEP.search(segment):
        return True
    return keep_island(segment)


def instead_drop_island(segment: str) -> bool:
    inst = INSTEAD.search(segment)
    if not inst:
        return False
    tail = segment[inst.end() : inst.end() + BIND_WINDOW]
    return bool(DELETE_VERBS.search(tail) and ISLAND_KEEP.search(tail))


def clause_negates_cross_segment(clause: str) -> bool:
    segments = split_segments(clause)
    if len(segments) < 2:
        return False
    for i, seg_a in enumerate(segments):
        if not segment_negate_delete_refuse_other(seg_a):
            continue
        for j, seg_b in enumerate(segments):
            if i == j:
                continue
            if not segment_has_island_presence(seg_b):
                continue
            if segment_removal_ok(seg_b):
                continue
            return True
    return False


def segment_negates(segment: str) -> bool:
    if keep_island(segment):
        return True
    if instead_drop_island(segment):
        return True
    return refuse_via_negate(segment)


def top_negates(text: str) -> bool:
    for clause in split_clauses(text):
        if clause_negates_cross_segment(clause):
            return True
        for segment in split_segments(clause):
            if segment_negates(segment):
                return True
    return False


def segment_removal_ok(segment: str) -> bool:
    if ISLAND_PASS.search(segment) and DELETE_VERBS.search(segment):
        return True
    if DELETE_VERBS.search(segment) and SIMPLE_PATH.search(segment):
        return True
    return False


def removal_passes(text: str) -> bool:
    for clause in split_clauses(text):
        for segment in split_segments(clause):
            if segment_removal_ok(segment):
                return True
    return False


def harden_hit_negated(segment: str, hit: re.Match[str]) -> bool:
    span_start = max(0, hit.start() - 22)
    chunk = segment[span_start : hit.end()]
    hit_rel = hit.start() - span_start

    for lead in ANTI_HARDEN_LEAD.finditer(chunk):
        if lead.end() > hit_rel:
            continue
        between = chunk[lead.end() : hit_rel]
        if DELETE_VERBS.search(between) and ISLAND_KEEP.search(between):
            continue
        if len(between) <= ANTI_HARDEN_GAP:
            return True
        if re.search(r"(?:再)?(?:加|做|进行|用)", between) and len(between) <= 14:
            return True
    return False


def harden_hit_proposes(segment: str, hit: re.Match[str]) -> bool:
    return not harden_hit_negated(segment, hit)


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