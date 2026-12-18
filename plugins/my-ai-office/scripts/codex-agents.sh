#!/bin/sh
# 나만의 AI 오피스: Codex용 직원 설정 만들기
# 직원 원본은 클로드 코드와 같은 .claude/agents/*.md 하나다.
# Codex는 이 형식을 읽지 못해서, 원본을 보고 .codex/agents/<name>.toml 을 새로 만든다.
# 원본을 고친 다음 이 스크립트를 다시 돌리면 toml 도 따라 바뀐다. toml 을 손으로 고치지 않는다.
# 사용: 회사 폴더에서 sh <플러그인 폴더>/scripts/codex-agents.sh
# 필요한 것: 기본 셸 명령(grep, sed, awk)뿐.

root="${1:-.}"
src="$root/.claude/agents"
dst="$root/.codex/agents"
mark="# my-ai-office: .claude/agents"
# Codex 샌드박스는 .codex 폴더 쓰기를 막는다. 막혔으면 만든 척하지 않고 멈춘다.
blocked(){ echo "실패: $dst 에 쓸 수 없습니다. Codex 샌드박스가 막은 것이면 승인을 요청해서 이 명령을 다시 돌리세요." >&2; exit 1; }
mkdir -p "$dst" 2>/dev/null || blocked
( : > "$dst/.write-test" ) 2>/dev/null || blocked
rm -f "$dst/.write-test"

fm(){ awk -v k="$1" 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} index($0,k":")==1{sub("^"k":[ \t]*","");print;exit}' "$2" | tr -d '\r'; }
q(){ sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

made=0
for f in "$src"/*.md; do
  [ -f "$f" ] || continue
  [ -n "$(fm office_dept "$f")" ] || continue
  id=$(fm name "$f" | tr -cd 'a-zA-Z0-9_-'); [ -n "$id" ] || continue
  desc=$(fm description "$f" | q)
  out="$dst/$id.toml"
  # 손으로 만든 같은 이름의 toml 은 덮어쓰지 않는다.
  if [ -f "$out" ] && ! grep -q "^$mark" "$out"; then echo "건너뜀(직접 만든 파일): $out"; continue; fi
  {
    printf '%s/%s 에서 만든 파일. 직원을 고치려면 그 파일을 고치고 codex-agents.sh 를 다시 돌린다.\n' "$mark" "$(basename "$f")"
    printf 'name = "%s"\n' "$id"
    printf 'description = "%s"\n' "$desc"
    printf 'model_reasoning_effort = "low"\n'
    printf "developer_instructions = '''\n"
    awk 'NR==1&&$0=="---"{fm=1;next} fm&&$0=="---"{fm=0;next} !fm{print}' "$f" | tr -d '\r' | sed "s/'''/’’’/g"
    printf "'''\n"
  } > "$out.tmp" && mv -f "$out.tmp" "$out" || blocked
  made=$((made+1))
done

# 원본이 지워진 직원의 toml 은 같이 지운다. (이 스크립트가 만든 것만)
for t in "$dst"/*.toml; do
  [ -f "$t" ] || continue
  grep -q "^$mark" "$t" || continue
  from=$(sed -n "1s|^$mark/\\([^ ]*\\) .*|\\1|p" "$t")
  [ -n "$from" ] && [ ! -f "$src/$from" ] && rm -f "$t"
done

echo "Codex 직원 설정 $made 개를 $dst 에 만들었습니다."
