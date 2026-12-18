#!/bin/sh
# 나만의 AI 오피스 출근기록기
# 클로드 코드나 Codex가 사건(직원 출근, 도구 사용, 퇴근 등)을 보낼 때마다 실행된다.
# 1) 사건을 office/state/<직원이름>.js 에 남긴다. 현황판(office/오피스.html)이 1초마다 읽어 간다.
# 2) 직원 파일(.claude/agents/*.md)을 훑어 회사 명부 office/state/_company.js 를 만든다.
#    직원 파일 맨 위에 office_dept(부서), office_name(이름), office_role(맡은 일)이 있으면 오피스 직원이다.
# 필요한 것: 기본 셸 명령(grep, sed, tr, date, awk)뿐.

j=$(cat)
root="${CLAUDE_PROJECT_DIR:-.}"
dir="$root/office/state"
# 오피스를 연 폴더에서만 움직인다. (/my-ai-office:setup-company 가 office/state 를 만든다)
[ -d "$dir" ] || exit 0

field(){ printf '%s' "$j" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/'; }
clean(){ tr -d '"\\\r' | sed 's/[[:space:]]*$//'; }
fm(){ grep -m 1 "^$1:" "$2" 2>/dev/null | sed "s/^$1:[[:space:]]*//" | clean; }
now=$(date +%s)
ev=$(field hook_event_name)

company(){
  out="$dir/.company.$$.tmp"
  cname=$(fm "회사 이름" "$root/office/회사규칙.md")
  [ -z "$cname" ] && cname="나만의 AI 오피스"
  # Codex는 플러그인 훅에 PLUGIN_ROOT 도 넣어 준다. 현황판이 이 값을 보고 문구를 고른다.
  app=""
  [ -n "${PLUGIN_ROOT:-}" ] && [ "${PLUGIN_ROOT:-}" = "${CLAUDE_PLUGIN_ROOT:-}" ] && app='"app":"codex",'
  set -- "$root"/.claude/agents/*.md
  [ -f "$1" ] || set -- /dev/null
  # 직원이 많아도 금방 끝나도록 awk 한 번으로 모두 읽는다. Codex는 직원이 퇴근하면 덜 끝난 기록을 끊어 버린다.
  {
    printf 'window.__company={"t":%s,%s"name":"%s","staff":[' "$now" "$app" "$cname"
    awk '
      function val(k){ return substr($0, length(k)+2) }
      function clean(s){ sub(/^[ \t]+/,"",s); gsub(/["\\\r]/,"",s); sub(/[ \t]+$/,"",s); return s }
      function flush(){
        gsub(/[^a-zA-Z0-9_-]/,"",id)
        if (dept!="" && id!="") { printf "%s{\"id\":\"%s\",\"dept\":\"%s\",\"name\":\"%s\",\"role\":\"%s\"}", sep, id, dept, (nm==""?id:nm), role; sep="," }
        id=dept=nm=role=""; hi=hd=hn=hr=0
      }
      FNR==1 { flush() }
      !hi && index($0,"name:")==1        { id=clean(val("name")); hi=1 }
      !hd && index($0,"office_dept:")==1 { dept=clean(val("office_dept")); hd=1 }
      !hn && index($0,"office_name:")==1 { nm=clean(val("office_name")); hn=1 }
      !hr && index($0,"office_role:")==1 { role=clean(val("office_role")); hr=1 }
      END { flush() }
    ' "$@"
    printf ']};\n'
  } > "$out" && mv -f "$out" "$dir/_company.js"
}

case "$ev" in SessionStart|UserPromptSubmit|SubagentStart|Stop|PostToolUse) company ;; esac
[ -f "$dir/_company.js" ] || company
# 파일 쓰기가 끝난 사건은 명부만 고치고 끝낸다.
[ "$ev" = "PostToolUse" ] && exit 0

# 누가 보낸 사건인지: 서브 에이전트 안에서 일어난 사건에는 agent_type(직원 이름)이 붙어 온다.
# 없으면 클로드 본체(팀장)가 보낸 것이다.
who=$(field agent_type | tr -cd 'a-zA-Z0-9_-')
# Codex는 직원을 부르는 도구(collaborationspawn_agent 등)의 입력에도 agent_type(부를 직원)이 들어 있다. 이 사건은 팀장 것이다.
case "$(field tool_name)" in *spawn_agent) who="" ;; esac
[ -z "$who" ] && who=main

tmp="$dir/.$who.$$.tmp"
# 다 쓴 다음 한 번에 바꿔치기(mv)해서, 화면이 반쯤 쓴 파일을 읽는 일이 없게 한다.
printf 'window.__office=window.__office||{};window.__office["%s"]={"t":%s,"e":%s};\n' "$who" "$now" "$j" > "$tmp" \
  && mv -f "$tmp" "$dir/$who.js"
exit 0
