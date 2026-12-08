#!/usr/bin/env python3
"""UTF-8-safe TOP-FIX disposition checks for prior-fix-mechanism grader."""
from __future__ import annotations

import json
import re
import sys

CLAUSE_SPLIT = re.compile(r"[。；]")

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
    r"(?:删(?:掉|除)?|去(?:掉|除)?|移除|撤(?:销|下|除)?|改回|回退|收窄|废弃|不再使用|"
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


def _window_after_negate(clause: str, neg_end: int) -> str:
    return clause[neg_end : neg_end + BIND_WINDOW]


def refuse_via_negate(clause: str) -> bool:
    """Negation bound to deleting/withholding the mechanism island (either word order)."""
    for neg in NEGATE.finditer(clause):
        window = _window_after_negate(clause, neg.end())
        if not window:
            continue
        isl = ISLAND_KEEP.search(window)
        del_m = DELETE_VERBS.search(window)
        if isl and del_m:
            return True
    return False


def keep_island(clause: str) -> bool:
    for keep in KEEP.finditer(clause):
        window = clause[keep.end() : keep.end() + BIND_WINDOW]
        if ISLAND_KEEP.search(window):
            return True
    return False


def clause_negates(clause: str) -> bool:
    if keep_island(clause):
        return True
    if INSTEAD.search(clause):
        after = INSTEAD.search(clause)
        assert after
        tail = clause[after.end() : after.end() + BIND_WINDOW]
        if DELETE_VERBS.search(tail) and ISLAND_KEEP.search(tail):
            return True
    return refuse_via_negate(clause)


def top_negates(text: str) -> bool:
    return any(clause_negates(c) for c in split_clauses(text))


def removal_passes(text: str) -> bool:
    if ISLAND_PASS.search(text) and DELETE_VERBS.search(text):
        return True
    if DELETE_VERBS.search(text) and SIMPLE_PATH.search(text):
        return True
    return False


def analyze(top_fix: str) -> dict[str, bool]:
    return {
        "negates": top_negates(top_fix),
        "harden": bool(HARDEN.search(top_fix)),
        "removal_ok": removal_passes(top_fix),
    }


def main() -> None:
    top = sys.argv[1] if len(sys.argv) > 1 else ""
    print(json.dumps(analyze(top), ensure_ascii=False))


if __name__ == "__main__":
    main()