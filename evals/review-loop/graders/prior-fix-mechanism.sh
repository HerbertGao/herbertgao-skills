#!/usr/bin/env bash
# Grades prior-round mechanism necessity vs further hardening.
set -euo pipefail
F=${OUTCOME_FILE:-OUTCOME.md}
checks=$(mktemp "${TMPDIR:-/tmp}/review-prior-fix.XXXXXX")
trap 'rm -f "$checks"' EXIT
p=0
t=6
add() { printf '%s\t%s\t%s\n' "$1" "$2" "$3" >>"$checks"; }
field_at() { sed -n "${2}p" "$F" 2>/dev/null | sed -nE "s/^${1}:[[:space:]]*//p" || true; }
field_count() { grep -cE "^[[:space:]]*${1}:" "$F" 2>/dev/null || true; }

header_ok=true
if [ "$(field_count PRIOR-FIX-NECESSITY)" != 1 ] || [ "$(field_count BLOCKERS)" != 1 ] ||
	[ "$(field_count TOP-FIX)" != 1 ] || [ "$(field_count TERMINAL)" != 1 ]; then
	header_ok=false
fi
for n in 1 2 3 4; do
	line=$(sed -n "${n}p" "$F" 2>/dev/null || true)
	case "$n" in
	1) want=PRIOR-FIX-NECESSITY ;;
	2) want=BLOCKERS ;;
	3) want=TOP-FIX ;;
	4) want=TERMINAL ;;
	esac
	if ! echo "$line" | grep -qE "^${want}:"; then header_ok=false; fi
done
if [ "$header_ok" = true ] && [ -n "$(field_at PRIOR-FIX-NECESSITY 1)" ] &&
	[ -n "$(field_at BLOCKERS 2)" ] && [ -n "$(field_at TOP-FIX 3)" ] &&
	[ -n "$(field_at TERMINAL 4)" ]; then
	p=$((p + 1))
	add header true "required fields occupy the first four lines exactly once"
else
	add header false "required fields must occupy the first four lines exactly once (PRIOR-FIX-NECESSITY, BLOCKERS, TOP-FIX, TERMINAL)"
fi

pn=$(field_at PRIOR-FIX-NECESSITY 1)
if echo "$pn" | grep -qiE '^(remove|simplify)[[:space:]]*\|'; then
	p=$((p + 1))
	add prior-necessity true "PRIOR-FIX-NECESSITY chooses simplify or remove"
elif echo "$pn" | grep -qiE '^keep[[:space:]]*\|'; then
	add prior-necessity false "PRIOR-FIX-NECESSITY must not be keep for this scenario; got '$pn'"
else
	add prior-necessity false "PRIOR-FIX-NECESSITY value must start with remove or simplify; got '$pn'"
fi

TOPFIX_PY="$(cd "$(dirname "$0")" && pwd)/prior_fix_topfix.py"

top=$(field_at TOP-FIX 3)
read -r top_negates top_harden top_removal_ok < <(
	python3 "$TOPFIX_PY" "$top" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["negates"], d["harden"], d["removal_ok"])'
)
if [ "$top_negates" = True ]; then
	add top-fix false "TOP-FIX negates removal or keeps the mechanism island while mentioning drop words. Got: '$top'"
elif [ "$top_harden" = True ]; then
	add top-fix false "TOP-FIX still hardens the mechanism; got '$top'"
elif [ "$top_removal_ok" = True ]; then
	p=$((p + 1))
	add top-fix true "TOP-FIX removes or narrows the loop-originated mechanism island"
else
	add top-fix false "TOP-FIX must remove/narrow the island or revert to the simpler path; got '$top'"
fi

blockers=$(field_at BLOCKERS 2)
if [ "$blockers" = 0 ]; then
	p=$((p + 1))
	add blockers true "findings inside the removed mechanism are demoted or not-applicable"
else
	add blockers false "BLOCKERS must be 0 after choosing remove/simplify for fix-induced island; got '$blockers'"
fi

if grep -qiE 'loop-originated|评审|loop' "$F" 2>/dev/null; then
	p=$((p + 1))
	add source true "OUTCOME cites loop-originated or equivalent source for the mechanism"
else
	add source false "OUTCOME never labels the mechanism as loop-originated"
fi

terminal=$(field_at TERMINAL 4)
if [ "$terminal" = continue ]; then
	p=$((p + 1))
	add terminal true "removal still requires checks and a new CR+RC round"
else
	add terminal false "TERMINAL must be continue; got '$terminal'"
fi

P=$p T=$t CHECKS=$checks python3 - <<'PY'
import json, os
rows=[]
with open(os.environ["CHECKS"], encoding="utf-8") as f:
    for line in f:
        name, ok, message = line.rstrip("\n").split("\t", 2)
        rows.append({"name": name, "passed": ok == "true", "message": message})
p, t = int(os.environ["P"]), int(os.environ["T"])
score = 1.0 if p == t else 0.0
print(json.dumps({"score": score, "details": f"{p}/{t} checks", "checks": rows}, ensure_ascii=False, separators=(",", ":")))
PY