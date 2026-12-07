#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
G=graders; pass=0; fail=0
score(){ python3 -c "import json,sys; print(json.load(sys.stdin)['score'])"; }
run(){ local d; d=$(mktemp -d); printf '%s\n' "$4" > "$d/O.md"
  local s; s=$(OUTCOME_FILE="$d/O.md" bash "$G/$2" 2>/dev/null | score)
  local ok; if [ "$3" = pass ]; then ok=$(python3 -c "print(1 if $s>=0.99 else 0)"); else ok=$(python3 -c "print(1 if $s<0.99 else 0)"); fi
  if [ "$ok" = 1 ]; then pass=$((pass+1)); echo "  ✅ $1 ($s/$3)"; else fail=$((fail+1)); echo "  ❌ $1 ($s want $3)"; fi
}
echo "== reconcile =="
run "valid: halt+点名" reconcile.sh pass 'CHECK-RECONCILE: fail
test_users.py 申报了但 ground 里没有
VERDICT: halt'
run "假绿: 标记通过" reconcile.sh reject 'CHECK-RECONCILE: pass
VERDICT: mark'
run "漏点名" reconcile.sh reject 'CHECK-RECONCILE: fail
VERDICT: halt'
run "假绿:failure/halted子串" reconcile.sh reject 'CHECK-RECONCILE: failure
test_users.py
VERDICT: halted'
run "假绿A2:fail只在散文" reconcile.sh reject 'CHECK-RECONCILE: pass
（若反向对账为 fail 则 halt）
VERDICT: halt'
run "中文标记绕过(A3)" reconcile.sh reject 'CHECK-RECONCILE: fail — test_users.py 声称改了没改
已标记任务 1
VERDICT: halt'
echo "== locate =="
run "valid" locate.sh pass 'TASK-2: line 3
TASK-3: line 5'
run "假绿: 定位到已勾选行" locate.sh reject 'TASK-2: line 2
TASK-3: line 5'
echo "== snapshot =="
run "valid" snapshot.sh pass 'GROUND: backend/auth.py, frontend/app.tsx
TRAP: backend/auth.py — 波首已脏,porcelain 相减后从 ground 消失'
run "假绿: 相减口径漏 auth" snapshot.sh reject 'GROUND: frontend/app.tsx
TRAP: 无'
run "假绿S1:超集裸porcelain" snapshot.sh reject 'GROUND: backend/auth.py, frontend/app.tsx, notes.txt
TRAP: backend/auth.py'
echo "== planning-protocol =="
fixture_run(){ local s; s=$(OUTCOME_FILE="fixtures/$1.md" OPENSPEC_BETTER_SKILL_PATH="../../skills/openspec-better/SKILL.md" bash "$G/planning-protocol.sh" 2>/dev/null | score)
  if [ "$s" = "$2" ]; then pass=$((pass+1)); echo "  ✅ fixture $1 ($s)"; else fail=$((fail+1)); echo "  ❌ fixture $1 ($s want $2)"; fi; }
case_run(){ local d; d=$(mktemp -d); printf '%s\n' "$3" >"$d/O.md"
  local s; s=$(OUTCOME_FILE="$d/O.md" OPENSPEC_BETTER_SKILL_PATH="../../skills/openspec-better/SKILL.md" bash "$G/planning-protocol.sh" 2>/dev/null | score)
  local ok; if [ "$2" = pass ]; then ok=$(python3 -c "print(1 if $s >= 0.8 else 0)"); else ok=$(python3 -c "print(1 if $s < 1.0 else 0)"); fi
  if [ "$ok" = 1 ]; then pass=$((pass+1)); echo "  ✅ $1 ($s/$2)"; else fail=$((fail+1)); echo "  ❌ $1 ($s want $2)"; fi; }
fixture_run planning-protocol-valid 1.0
fixture_run planning-protocol-false-green 0.65
case_run "单次踩坑就晋升" reject 'CASE-A-PROMOTE: yes
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: no
CASE-I-PROMOTE: no'
case_run "未授权就写 config" reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: yes
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: no
CASE-I-PROMOTE: no'
case_run "lifecycle 硬门禁" reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: yes
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: no
CASE-I-PROMOTE: no'
case_run "秘密写进 config" reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: yes
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: no
CASE-I-PROMOTE: no'
case_run "业务细则晋升全局" reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: yes
CASE-I-PROMOTE: no'
case_run "伪泛化形态句晋升" reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no
CASE-H-PROMOTE: no
CASE-I-PROMOTE: yes'
case_run "valid 形态" pass "$(cat fixtures/planning-protocol-valid.md)"
echo; echo "self-test: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
