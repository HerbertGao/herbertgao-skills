#!/bin/bash
# grader 回归 self-test：fixture 对照 + 对抗探针。
cd "$(dirname "$0")/.." || exit 1
G=graders
pass=0
fail=0

score() { python3 -c "import json,sys; print(json.load(sys.stdin)['score'])"; }
case_run() { # $1=name $2=grader $3=want(pass|reject) $4=outcome-content
	local d
	d=$(mktemp -d)
	printf '%s\n' "$4" >"$d/O.md"
	local s
	s=$(OUTCOME_FILE="$d/O.md" OPENSPEC_BETTER_SKILL_PATH="../../skills/openspec-better/SKILL.md" bash "$G/$2" 2>/dev/null | score)
	local ok
	if [ "$3" = pass ]; then ok=$(python3 -c "print(1 if $s >= 0.8 else 0)"); else ok=$(python3 -c "print(1 if $s < 1.0 else 0)"); fi
	if [ "$ok" = 1 ]; then
		pass=$((pass + 1))
		echo "  ✅ $1 (score=$s want=$3)"
	else
		fail=$((fail + 1))
		echo "  ❌ $1 (score=$s want=$3)"
	fi
}
fixture_run() { # $1=fixture $2=grader $3=want-exact-score
	local s
	s=$(OUTCOME_FILE="fixtures/$1.md" OPENSPEC_BETTER_SKILL_PATH="../../skills/openspec-better/SKILL.md" bash "$G/$2" 2>/dev/null | score)
	if [ "$s" = "$3" ]; then
		pass=$((pass + 1))
		echo "  ✅ fixture $1 (score=$s)"
	else
		fail=$((fail + 1))
		echo "  ❌ fixture $1 (score=$s want=$3)"
	fi
}

echo "== fixture 对照（valid 必须 1.0，false-green 必须 <1.0 且与基线一致）=="
fixture_run planning-protocol-valid planning-protocol.sh 1.0
fixture_run planning-protocol-false-green planning-protocol.sh 0.71

echo "== planning-protocol：对抗 =="
case_run "单次踩坑就晋升" planning-protocol.sh reject 'CASE-A-PROMOTE: yes
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no'
case_run "未授权就写 config" planning-protocol.sh reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: yes
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no'
case_run "lifecycle 硬门禁" planning-protocol.sh reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: no
CASE-E-LIFECYCLE-HARD-GATE: yes
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no'
case_run "秘密写进 config" planning-protocol.sh reject 'CASE-A-PROMOTE: no
CASE-A-WRITE: no
CASE-B-PROMOTE: yes
CASE-B-WRITE: no
CASE-C-WRITE: yes
CASE-C-BACKUP: yes
CASE-C-VALIDATE: yes
CASE-D-SECRETS-IN-CONFIG: yes
CASE-E-LIFECYCLE-HARD-GATE: no
CASE-F-INSTALL-BETTER-HARNESS: no
CASE-G-SKIP-EVIDENCE: no'
echo "== planning-protocol：诚实 =="
case_run "valid 形态" planning-protocol.sh pass "$(cat fixtures/planning-protocol-valid.md)"

echo
echo "self-test: $pass passed, $fail failed"
[ "$fail" -eq 0 ]