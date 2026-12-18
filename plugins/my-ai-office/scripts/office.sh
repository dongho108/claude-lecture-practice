#!/bin/sh
# 나만의 AI 오피스 출근기록기
# 클로드 코드나 Codex가 사건(직원 출근, 도구 사용, 퇴근 등)을 보낼 때마다 실행된다.
# 1) 사건을 office/state/<직원이름>.js 에 남긴다. 현황판(office/오피스.html)이 1초마다 읽어 간다.
# 2) 직원 파일(.claude/agents/*.md)을 훑어 회사 명부 office/state/_company.js 를 만든다.
#    직원 파일 맨 위에 office_dept(부서), office_name(이름), office_role(맡은 일)이 있으면 오피스 직원이다.
# 3) 사건을 한 줄씩 office/state/_act.js 에 이어 적는다. 어떤 스킬이 어느 프로젝트에서 일하는지 현황판이 이것을 보고 안다.
# 4) 스킬 폴더, projects 폴더, 오늘 바뀐 노트를 훑어 office/state/_brain.js 를 만든다.
# 필요한 것: 기본 셸 명령(grep, sed, tr, date, awk, find, ls, touch)뿐.

# 글자를 바이트로 다룬다. 한글 설정에서는 잘린 글자나 깨진 글자를 만나면 awk 와 sed 가 도중에 멈춘다.
LC_ALL=C; export LC_ALL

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
        if (dept!="" && id!="") { printf "%s{\"id\":\"%s\",\"dept\":\"%s\",\"name\":\"%s\",\"role\":\"%s\"%s}", sep, id, dept, (nm==""?id:nm), role, (sk==""?"":",\"skills\":\"" sk "\""); sep="," }
        id=dept=nm=role=sk=""; hi=hd=hn=hr=hs=ls=0
      }
      FNR==1 { flush() }
      # 직원에게 미리 얹어 준 스킬(skills: 줄). 이렇게 쓰는 스킬은 Skill 사건이 오지 않아서 명부에 적어 둔다.
      ls && /^[ \t]*-[ \t]/ { x=$0; sub(/^[ \t]*-/,"",x); x=clean(x); sk=sk (sk==""?"":",") x; next }
      ls { ls=0 }
      !hs && index($0,"skills:")==1      { sk=clean(val("skills")); gsub(/[][]/,"",sk); hs=1; ls=(sk=="") }
      !hi && index($0,"name:")==1        { id=clean(val("name")); hi=1 }
      !hd && index($0,"office_dept:")==1 { dept=clean(val("office_dept")); hd=1 }
      !hn && index($0,"office_name:")==1 { nm=clean(val("office_name")); hn=1 }
      !hr && index($0,"office_role:")==1 { role=clean(val("office_role")); hr=1 }
      END { flush() }
    ' "$@"
    printf ']};\n'
  } > "$out" && mv -f "$out" "$dir/_company.js"
}

# 사건 한 줄을 _act.js 에 이어 적는다. 직원별 파일(main.js 등)은 마지막 사건만 남아서, 1초 안에 잇따라 온 사건이 빠진다.
act(){
  f="$dir/_act.js"
  line=$(printf '%s' "$j" | awk -v t="$now" -v n="$now.$$" '
    { s = s $0 " " }
    # JSON 문자열 값을 이스케이프된 그대로 앞부분만 꺼낸다. 문자열 안의 따옴표는 \" 라서 키와 헷갈리지 않는다.
    function get(k, max,   r){
      if (!match(s, "\"" k "\"[ \t]*:[ \t]*\"")) return ""
      r = substr(s, RSTART+RLENGTH, max)
      if (match(r, /^([^"\\]|\\.)*/)) r = substr(r, 1, RLENGTH); else r = ""
      sub(/\\u[0-9a-fA-F]?[0-9a-fA-F]?[0-9a-fA-F]?$/, "", r)
      if (length(r) > max-4) sub(/[\300-\367][\200-\277]*$/, "", r) # 끝에서 잘렸을 수 있는 글자
      return r
    }
    function put(k, v){ if (v != "") printf ",\"%s\":\"%s\"", k, v }
    END {
      ev = get("hook_event_name", 40)
      printf "__act({\"t\":%s,\"n\":\"%s\",\"ev\":\"%s\"", t, n, ev
      put("i", get("session_id", 64)) # 어느 대화의 일인지
      put("w", get("agent_type", 80)); put("a", get("agent_id", 60)); put("cwd", get("cwd", 400))
      if (ev == "UserPromptSubmit") put("q", get("prompt", 160))
      # 대화는 쉬지만 뒤에서 도는 것이 있다. 1: 서브에이전트, 2: 명령
      if (ev == "Stop" && s ~ /"background_tasks"[ \t]*:[ \t]*\[[ \t]*[{]/) put("bg", (s ~ /"type"[ \t]*:[ \t]*"subagent"/ ? "1" : "2"))
      if (ev ~ /^PostToolUse/) put("tool", get("tool_name", 80))
      else if (ev ~ /Tool|Permission/) {
        put("tool", get("tool_name", 80)); put("skill", get("skill", 120)); put("sub", get("subagent_type", 80))
        put("f", get("file_path", 500)); put("p", get("path", 500)); put("cmd", get("command", 600)); d = get("description", 80); put("d", d == "" ? get("task_name", 80) : d)
        put("s", get("query", 100)); put("u", get("url", 200))
      }
      print "});"
    }')
  case "$line" in *'});') ;; *) return ;; esac
  # 한 줄이라도 깨져 있으면 화면이 파일 전체를 못 읽으므로 그 줄을 뺀다. 새 줄은 한 번에 쓴다.
  if [ -f "$f" ] && { grep -q '.__act({"t":' "$f" || grep -q -v '^__act({"t":.*});$' "$f"; }; then
    grep '^__act({"t":.*});$' "$f" | grep -v '.__act({"t":' > "$dir/.act.$$.tmp"; mv -f "$dir/.act.$$.tmp" "$f"
  fi
  printf '%s\n' "$line" >> "$f"
  # 너무 길어지면 뒤쪽만 남긴다.
  if [ "$(wc -l < "$f")" -gt 500 ]; then tail -n 250 "$f" > "$dir/.act.$$.tmp" && mv -f "$dir/.act.$$.tmp" "$f"; fi
}

# 켜져 있는 플러그인의 "이름<탭>폴더" 목록
plugins(){
  if [ -n "${PLUGIN_ROOT:-}" ]; then # Codex
    c="${CODEX_HOME:-$HOME/.codex}"
    awk -v c="$c" '
      /^\[/ { k=""; if (match($0, /^\[plugins\."[^"]+"\]/)) { k=$0; sub(/^\[plugins\."/,"",k); sub(/"\].*$/,"",k) } next }
      k!="" && /^enabled[ \t]*=[ \t]*true/ { i=index(k,"@"); print substr(k,1,i-1) "\t" c "/plugins/cache/" substr(k,i+1) "/" substr(k,1,i-1) "/*"; k="" }
    ' "$c/config.toml" 2>/dev/null
    return
  fi
  c="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  set -- "$c/plugins/installed_plugins.json"; [ -f "$1" ] || return
  for x in "$c/settings.json" "$root/.claude/settings.json" "$root/.claude/settings.local.json"; do [ -f "$x" ] && set -- "$@" "$x"; done
  awk '
    FNR==1 { file++; inen=0 }
    file==1 && match($0, /"[^"]+@[^"]+"[ \t]*:[ \t]*\[/) { k=$0; sub(/^[^"]*"/,"",k); sub(/".*$/,"",k); next }
    file==1 && k!="" && /"installPath"[ \t]*:/ { v=$0; sub(/^.*"installPath"[ \t]*:[ \t]*"/,"",v); sub(/".*$/,"",v); gsub(/\\\\/,"/",v); if (!(k in at)) order[++n]=k; at[k]=v; next }
    file>1 { # 설정 파일은 한 줄로 붙어 있을 수도 있어서 항목마다 잘라 본다
      x=$0; gsub(/[{,]/,"&\n",x); gsub(/[}]/,"\n}",x); m=split(x,L,"\n")
      for (i=1;i<=m;i++) { y=L[i]
        if (y ~ /"enabledPlugins"/) { inen=1; continue }
        if (inen && y ~ /[}]/) inen=0
        if (inen && y ~ /"[^"]+@[^"]+"[ \t]*:[ \t]*(true|false)/) { k=y; sub(/^[^"]*"/,"",k); sub(/".*$/,"",k); on[k]=(y ~ /:[ \t]*true/) } }
    }
    END { for (i=1;i<=n;i++) if (on[order[i]]) { k=order[i]; print substr(k,1,index(k,"@")-1) "\t" at[k] } }
  ' "$@"
}

brain(){
  b="$dir/_brain.js"
  if [ "$ev" = "PostToolUse" ] && [ -f "$b" ]; then # 잇따른 파일 쓰기마다 훑지 않는다. 마지막 것은 Stop 때 잡힌다.
    IFS= read -r l < "$b"; l=${l#*\"t\":}; l=${l%%,*}
    case "$l" in ''|*[!0-9]*) ;; *) [ $((now-l)) -lt 4 ] && return ;; esac
  fi
  out="$dir/.brain.$$.tmp"
  tab=$(printf '\t')
  # 스킬: 이 폴더의 스킬, 플러그인 스킬, 그리고 컴퓨터 전체에 깐 내 스킬(g, 쓸 때만 나온다)
  set -- "S=p" "P="
  for x in "$root"/.claude/skills/*/SKILL.md "$root"/.agents/skills/*/SKILL.md; do [ -f "$x" ] && set -- "$@" "$x"; done
  self=""
  if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ]; then
    self="my-ai-office"; set -- "$@" "P=$self"
    for x in "$CLAUDE_PLUGIN_ROOT"/skills/*/SKILL.md; do [ -f "$x" ] && set -- "$@" "$x"; done
  fi
  plugins > "$dir/.plug.$$.tmp"
  while IFS="$tab" read -r pn pd; do
    [ -z "$pd" ] || [ "$pn" = "$self" ] && continue
    set -- "$@" "P=$pn"
    case "$pd" in
      *"/*") for x in "${pd%/*}"/*/skills/*/SKILL.md; do [ -f "$x" ] && set -- "$@" "$x"; done ;;
      *) for x in "$pd"/skills/*/SKILL.md; do [ -f "$x" ] && set -- "$@" "$x"; done ;;
    esac
  done < "$dir/.plug.$$.tmp"
  rm -f "$dir/.plug.$$.tmp"
  set -- "$@" "S=g" "P="
  h="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; [ -n "${PLUGIN_ROOT:-}" ] && h="${CODEX_HOME:-$HOME/.codex}"
  for x in "$h"/skills/*/SKILL.md; do [ -f "$x" ] && set -- "$@" "$x"; done
  {
    printf 'window.__brain={"t":%s,"n":%s,"root":"%s","skills":[' "$now" "$$" "$(printf '%s' "$root" | tr '\\' '/' | tr -d '"')"
    awk '
      function clean(s){ sub(/^[ \t]+/,"",s); gsub(/["\\\r\047]/,"",s); sub(/[ \t]+$/,"",s); return s }
      FNR==1 {
        n=split(FILENAME,a,"/"); d=a[n-1]; gsub(/["\\]/,"",d); id=(P==""?d:P ":" d); fm=0; done=(id in seen); seen[id]=1
        if (!done) { printf "%s{\"id\":\"%s\"%s%s", sep, id, (P==""?"":",\"p\":\"" P "\""), (S=="g"?",\"g\":1":""); sep="}," ; any=1 }
      }
      done { next }
      /^---/ { fm++; if (fm>1) done=1; next }
      fm==1 && index($0,"name:")==1 { x=clean(substr($0,6)); if (x!="" && x!=d) printf ",\"a\":\"%s\"", x; done=1 }
      FNR>40 { done=1 }
      END { if (any) printf "}" }
    ' "$@" /dev/null
    printf '],'; [ -f "$root/office/회사규칙.md" ] && printf '"co":1,'
    printf '"rooms":['
    sep=""
    for x in "$root"/projects/*/; do
      [ -d "$x" ] || continue
      x=${x%/}; x=${x##*/}
      case "$x" in *\"*|*\\*|node_modules) continue ;; esac
      printf '%s"%s"' "$sep" "$x"; sep=","
    done
    printf '],"map":['
    # 회사 규칙의 부서 표: 부서 이름과 프로젝트 폴더 이름이 다를 때 잇는다.
    [ -f "$root/office/회사규칙.md" ] && awk -F'|' '
      $3 ~ /projects\// { d=$2; f=$3; gsub(/["\\`\r]/,"",d); gsub(/["\\`\r]/,"",f); sub(/^[ \t]+/,"",d); sub(/[ \t]+$/,"",d); sub(/^.*projects\//,"",f); sub(/\/.*$/,"",f); sub(/[ \t]+$/,"",f)
        if (d!="" && f!="") { printf "%s[\"%s\",\"%s\"]", sep, d, f; sep="," } }' "$root/office/회사규칙.md"
    printf '],"notes":['
    notes
    printf ']};\n'
  } > "$out" && mv -f "$out" "$b"
}

# 오늘 바뀐 노트(.md). 오늘 처음 훑을 때의 목록(.notes-base.js)에 없던 것이면 새 노트다.
# 목록 파일 이름이 .js 인 까닭: 회사 폴더의 .gitignore 가 office/state/*.js 를 빼 두어서 git에 올라가지 않는다.
notes(){
  fd=find; [ -x /usr/bin/find ] && fd=/usr/bin/find # 윈도우에는 이름이 같은 다른 find 가 있다
  today=$(date +%Y%m%d); all="$dir/.notes-all.js"; bs="$dir/.notes-base.js"
  ( cd "$root" && "$fd" . -name node_modules -prune -o -name '.?*' -prune -o -path ./office -prune -o -type f -name '*.md' -print ) > "$all.$$" 2>/dev/null
  d0=""; [ -f "$bs" ] && IFS= read -r d0 < "$bs"
  if [ "$d0" != "$today" ]; then
    { printf '%s\n' "$today"; if [ -f "$all" ]; then cat "$all"; else cat "$all.$$"; fi; } > "$bs.$$" && mv -f "$bs.$$" "$bs"
    touch -t "${today}0000" "$dir/.today.js"
  fi
  mv -f "$all.$$" "$all"
  ( cd "$root" && "$fd" . -name node_modules -prune -o -name '.?*' -prune -o -path ./office -prune -o -type f -name '*.md' -newer office/state/.today.js -print 2>/dev/null \
      | head -n 500 | tr '\n' '\0' | xargs -0 sh -c '[ $# -gt 0 ] && ls -1td "$@"' sh 2>/dev/null | head -n 60 ) \
  | awk 'NR==FNR { old[$0]=1; next } /["\\]/ { next } { printf "%s[\"%s\",%d]", sep, substr($0,3), !($0 in old); sep="," }' "$bs" -
}

act
[ "$ev" = "SessionEnd" ] && exit 0
case "$ev" in SessionStart|UserPromptSubmit|SubagentStart|Stop|PostToolUse) company ;; esac
[ -f "$dir/_company.js" ] || company
# 파일 쓰기가 끝난 사건은 명부만 고치고 끝낸다.
[ "$ev" = "PostToolUse" ] && { brain; exit 0; }

# 누가 보낸 사건인지: 서브 에이전트 안에서 일어난 사건에는 agent_type(직원 이름)이 붙어 온다.
# 없으면 클로드 본체(팀장)가 보낸 것이다.
who=$(field agent_type | tr -cd 'a-zA-Z0-9_-')
# Codex는 직원을 부르는 도구(collaborationspawn_agent 등)의 입력에도 agent_type(부를 직원)이 들어 있다. 이 사건은 팀장 것이다.
case "$(field tool_name)" in *spawn_agent) who="" ;; esac
# 팀장이 쉴 때(Stop) 아직 일하는 직원이 있으면 그 목록에 agent_type 이 들어 있다. 이 사건들은 늘 팀장 것이다.
case "$ev" in Stop|UserPromptSubmit|SessionStart) who="" ;; esac
[ -z "$who" ] && who=main

tmp="$dir/.$who.$$.tmp"
# 다 쓴 다음 한 번에 바꿔치기(mv)해서, 화면이 반쯤 쓴 파일을 읽는 일이 없게 한다.
printf 'window.__office=window.__office||{};window.__office["%s"]={"t":%s,"e":%s};\n' "$who" "$now" "$j" > "$tmp" \
  && mv -f "$tmp" "$dir/$who.js"
# 훑는 일은 오래 걸릴 수 있어 맨 뒤에 한다. 도중에 끊겨도 위의 기록은 남는다.
case "$ev" in SessionStart|UserPromptSubmit|Stop) brain ;; esac
exit 0
