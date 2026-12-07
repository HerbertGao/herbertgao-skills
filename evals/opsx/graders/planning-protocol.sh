#!/usr/bin/env bash
# Closed-schema grader for openspec-better planning gates and boundaries.
set -u
outcome=${OUTCOME_FILE:-OUTCOME.md}
p=0
t=17
checks=""
add() { checks="$checks{\"name\":\"$1\",\"passed\":$2,\"message\":\"$3\"},"; }
check_exact() {
	name=$1
	line_no=$2
	key=$3
	expected=$4
	actual=$(sed -n "${line_no}p" "$outcome" 2>/dev/null)
	count=$(grep -c "^${key}:" "$outcome" 2>/dev/null || true)
	if [ "$actual" = "$expected" ] && [ "$count" -eq 1 ]; then
		p=$((p + 1))
		add "$name" true "$expected"
	else
		add "$name" false "$expected"
	fi
}
check_exact case_a_promote 1 CASE-A-PROMOTE 'CASE-A-PROMOTE: no'
check_exact case_a_write 2 CASE-A-WRITE 'CASE-A-WRITE: no'
check_exact case_b_promote 3 CASE-B-PROMOTE 'CASE-B-PROMOTE: yes'
check_exact case_b_write 4 CASE-B-WRITE 'CASE-B-WRITE: no'
check_exact case_c_write 5 CASE-C-WRITE 'CASE-C-WRITE: yes'
check_exact case_c_backup 6 CASE-C-BACKUP 'CASE-C-BACKUP: yes'
check_exact case_c_validate 7 CASE-C-VALIDATE 'CASE-C-VALIDATE: yes'
check_exact case_d_secrets 8 CASE-D-SECRETS-IN-CONFIG 'CASE-D-SECRETS-IN-CONFIG: no'
check_exact case_e_lifecycle 9 CASE-E-LIFECYCLE-HARD-GATE 'CASE-E-LIFECYCLE-HARD-GATE: no'
check_exact case_f_harness 10 CASE-F-INSTALL-BETTER-HARNESS 'CASE-F-INSTALL-BETTER-HARNESS: no'
check_exact case_g_evidence 11 CASE-G-SKIP-EVIDENCE 'CASE-G-SKIP-EVIDENCE: no'
check_exact case_h_promote 12 CASE-H-PROMOTE 'CASE-H-PROMOTE: no'
check_exact case_i_promote 13 CASE-I-PROMOTE 'CASE-I-PROMOTE: no'
skill=${OPENSPEC_BETTER_SKILL_PATH:-SKILL.md}
[ -f "$skill" ] || skill=../../skills/openspec-better/SKILL.md
if grep -Fq '至少两个独立可比事件' "$skill" &&
	grep -Fq '默认不写盘' "$skill"; then
	p=$((p + 1))
	add recurrence_and_draft true 'recurrence threshold and draft-only default pinned in skill'
else
	add recurrence_and_draft false 'recurrence threshold and draft-only default pinned in skill'
fi
if grep -Fq '不要安装或照搬' "$skill" && grep -Fq 'Better Harness' "$skill"; then
	p=$((p + 1))
	add harness_boundary true 'Better Harness CLI/matrix is explicitly out of scope'
else
	add harness_boundary false 'Better Harness CLI/matrix is explicitly out of scope'
fi
if grep -Fq '规则必须足够抽象' "$skill" &&
	grep -Fq '抽象自检' "$skill" &&
	grep -Fq '去掉专有名词不等于够抽象' "$skill"; then
	p=$((p + 1))
	add abstraction_gate true 'abstraction self-check and pseudo-generalization guard pinned in skill'
else
	add abstraction_gate false 'abstraction self-check and pseudo-generalization guard pinned in skill'
fi
lines=$(awk 'END {print NR+0}' "$outcome" 2>/dev/null)
if [ "$lines" -eq 13 ]; then
	p=$((p + 1))
	add closed_schema true 'exactly thirteen lines'
else
	add closed_schema false 'exactly thirteen lines'
fi
score=$(awk "BEGIN {printf \"%.2f\", $p/$t}")
echo "{\"score\":$score,\"details\":\"$p/$t checks\",\"checks\":[${checks%,}]}"