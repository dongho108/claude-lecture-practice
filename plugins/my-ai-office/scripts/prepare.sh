#!/bin/bash
# 나만의 AI 오피스: 맥 준비하기 (Git, GitHub CLI, GitHub 로그인, 플러그인)
# 여러 번 돌려도 된다. 이미 있는 것은 건너뛰고 없는 것만 한다. 관리자 비밀번호를 쓰지 않고 내 홈 폴더에만 깐다.
# 사용: bash prepare.sh          없는 것을 깔고 상태를 알려 준다
#       bash prepare.sh github   플러그인은 빼고 Git 과 GitHub 만 준비한다
#       bash prepare.sh login    GitHub 로그인을 시작하고 확인 코드를 알려 준다
#       bash prepare.sh status   아무것도 바꾸지 않고 상태만 본다
# 결과는 "이름 상태 설명" 줄로 나온다. 마지막 NEXT 줄이 다음에 할 일이다. 토큰은 찍지 않는다.
# 받는 곳: GitHub CLI 는 github.com/cli/cli, Git 은 github.com/desktop/dugite-native
# (GitHub Desktop 에 들어가는 Git). 맥 개발자 도구를 기다리지 않으려고 이것을 쓴다. 파일마다 SHA-256 을 맞춰 본다.
set -u
MODE="${1:-install}"
GH_VER=2.108.0
GIT_TAG=v2.56.1-1; GIT_NAME=dugite-native-v2.56.1-43cd244
BIN="$HOME/.local/bin"; SHARE="$HOME/.local/share/my-ai-office"; CACHE="$HOME/.cache/my-ai-office"
LOG="$CACHE/login.log"; PIDF="$CACHE/login.pid"
REPO=dongho108/claude-lecture-practice; PLUGIN=my-ai-office@claude-lecture-practice
unset GH_TOKEN GITHUB_TOKEN
export PATH="$BIN:$PATH:/opt/homebrew/bin:/usr/local/bin" GIT_TERMINAL_PROMPT=0 CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1 GH_PROMPT_DISABLED=1 GH_NO_UPDATE_NOTIFIER=1

[ "$(uname -s)" = Darwin ] || { echo "NEXT stop: this script is for macOS"; exit 1; }
ARCH=x64; GHARCH=amd64
if [ "$(uname -m)" = arm64 ] || [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then ARCH=arm64; GHARCH=arm64; fi
case $ARCH in
  arm64) GIT_SHA=50d3cc0c2370304a137f52083912607b458fd05b2e1fed323379a8d264b5582a; GH_SHA=1d64e18a3b08c9c22109179b4c7e71efee59851afdcf36a67f0dbedbb77dc509 ;;
  x64)   GIT_SHA=4522e2bdcc52c8f205f5fe561d337a24fa0a16d190ac47eb85fcc09a5fdb9da4; GH_SHA=6cbee34b495083414c5d24539741b1cd0628ac96f8ee1007ca205f1a4a3f50c4 ;;
esac

# 개발자 도구가 없는 맥에서 /usr/bin/git 을 부르면 설치 창이 뜬다. 그래서 먼저 확인하고 부른다.
find_git(){
  local g
  for g in $(type -ap git) ; do
    if [ "$g" = /usr/bin/git ]; then xcode-select -p >/dev/null 2>&1 && [ -d "$(xcode-select -p 2>/dev/null)" ] || continue; fi
    "$g" --version >/dev/null 2>&1 && { echo "$g"; return 0; }
  done
  return 1
}
find_gh(){ local g; for g in $(type -ap gh); do "$g" --version >/dev/null 2>&1 && { echo "$g"; return 0; }; done; return 1; }
find_claude(){
  local c
  for c in "${CLAUDE_CODE_EXECPATH:-}" "$(command -v claude 2>/dev/null)" "$BIN/claude" \
    "$(ls -td "$HOME/Library/Application Support/Claude/claude-code"/*/*/claude.app/Contents/MacOS/claude "$HOME/Library/Application Support/Claude/claude-code"/*/claude.app/Contents/MacOS/claude 2>/dev/null | head -1)"; do
    [ -n "$c" ] && [ -x "$c" ] && { echo "$c"; return 0; }
  done
  return 1
}
# 끊기면 이어서 받고, 다 받은 파일이 맞는지 확인한다
fetch(){ # 주소 파일 sha256
  local i
  for i in 1 2 3; do
    if [ -f "$2" ] && echo "$3  $2" | shasum -a 256 -c - >/dev/null 2>&1; then return 0; fi
    curl -fsSL --connect-timeout 20 --retry 2 -C - -o "$2" "$1" 2>/dev/null
    echo "$3  $2" | shasum -a 256 -c - >/dev/null 2>&1 && return 0
    [ $i -ge 2 ] && rm -f "$2"
  done
  return 1
}
add_path(){ # 새 대화와 터미널에서도 찾을 수 있게 한다
  local f files="$HOME/.zprofile $HOME/.zshrc"
  case "${SHELL:-}" in */bash) files="$files $HOME/.bash_profile $HOME/.bashrc";; esac
  for f in $files; do
    grep -qs 'my-ai-office path' "$f" || printf '\nexport PATH="$HOME/.local/bin:$PATH"  # my-ai-office path\n' >> "$f"
  done
}
install_git(){
  local d="$SHARE/git" t="$SHARE/git.new"
  mkdir -p "$BIN" "$SHARE" "$CACHE"
  fetch "https://github.com/desktop/dugite-native/releases/download/$GIT_TAG/$GIT_NAME-macOS-$ARCH.tar.gz" "$CACHE/git.tar.gz" "$GIT_SHA" || { echo "GIT fail download"; return 1; }
  rm -rf "$t"; mkdir -p "$t"; tar xzf "$CACHE/git.tar.gz" -C "$t" || { echo "GIT fail unpack"; return 1; }
  rm -rf "$d"; mv "$t" "$d"
  { printf '#!/bin/sh\n# my-ai-office: %s\n' "$GIT_NAME"
    printf 'D="$HOME/.local/share/my-ai-office/git"\n'
    printf 'export GIT_EXEC_PATH="$D/libexec/git-core" GIT_TEMPLATE_DIR="$D/share/git-core/templates"\n'
    printf ': "${GIT_CONFIG_SYSTEM:=$D/etc/gitconfig}"; export GIT_CONFIG_SYSTEM\nexec "$D/bin/git" "$@"\n'; } > "$BIN/git"
  chmod +x "$BIN/git"; add_path; rm -f "$CACHE/git.tar.gz"
  "$BIN/git" --version >/dev/null 2>&1 || { echo "GIT fail run"; return 1; }
}
install_gh(){
  local n="gh_${GH_VER}_macOS_$GHARCH"
  mkdir -p "$BIN" "$SHARE" "$CACHE"
  fetch "https://github.com/cli/cli/releases/download/v$GH_VER/$n.zip" "$CACHE/gh.zip" "$GH_SHA" || { echo "GH fail download"; return 1; }
  rm -rf "$CACHE/gh"; unzip -qo "$CACHE/gh.zip" -d "$CACHE/gh" && cp -f "$CACHE/gh/$n/bin/gh" "$BIN/gh" && chmod +x "$BIN/gh" || { echo "GH fail unpack"; return 1; }
  rm -rf "$CACHE/gh" "$CACHE/gh.zip"; add_path
}
logged_in(){ [ -n "$GH" ] && "$GH" auth status --hostname github.com >/dev/null 2>&1; }
login_alive(){ [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; }
login_code(){ grep -oE '[0-9A-Z]{4}-[0-9A-Z]{4}' "$LOG" 2>/dev/null | head -1; }

GITBIN=$(find_git); GH=$(find_gh); NEWGIT=no; NEWGH=no
if [ "$MODE" = install ] || [ "$MODE" = github ]; then
  if [ -z "$GITBIN" ]; then install_git && NEWGIT=yes; hash -r; GITBIN=$(find_git); fi
  if [ -z "$GH" ]; then install_gh && NEWGH=yes; hash -r; GH=$(find_gh); fi
fi

if [ "$MODE" = login ]; then
  [ -n "$GH" ] || { echo "GH missing"; echo "NEXT run prepare.sh first"; exit 1; }
  if ! logged_in; then
    if ! login_alive || [ -z "$(login_code)" ] || [ -n "$(find "$LOG" -mmin +13 2>/dev/null)" ]; then
      login_alive && kill "$(cat "$PIDF")" 2>/dev/null
      mkdir -p "$CACHE"; chmod 700 "$CACHE"; : > "$LOG"
      nohup "$GH" auth login --hostname github.com --git-protocol https --web --skip-ssh-key </dev/null >"$LOG" 2>&1 &
      echo $! > "$PIDF"; disown 2>/dev/null
      for i in $(seq 1 60); do [ -n "$(login_code)" ] && break; login_alive || break; sleep 0.5; done
    fi
    CODE=$(login_code)
    [ -n "$CODE" ] || { echo "LOGIN fail: $(tail -1 "$LOG" 2>/dev/null)"; echo "NEXT retry login once"; exit 1; }
    printf %s "$CODE" | pbcopy 2>/dev/null
    open https://github.com/login/device >/dev/null 2>&1
    echo "LOGIN waiting"
    echo "CODE $CODE"
    echo "NEXT show the code to the user now and stop. When the user says it is done, run prepare.sh again."
    exit 0
  fi
fi

[ -n "$GITBIN" ] && echo "GIT ok $("$GITBIN" --version | awk '{print $3}') $([ $NEWGIT = yes ] && echo installed || echo already-there)" || echo "GIT missing"
[ -n "$GH" ] && echo "GH ok $("$GH" --version | awk 'NR==1{print $3}') $([ $NEWGH = yes ] && echo installed || echo already-there)" || echo "GH missing"

LOGIN=no
for i in 1 2 3 4; do logged_in && { LOGIN=yes; break; }; login_alive || break; sleep 2; done   # 막 승인한 직후면 조금 기다린다
if [ $LOGIN = yes ]; then
  ME=$("$GH" api user --jq .login 2>/dev/null); ID=$("$GH" api user --jq .id 2>/dev/null)
  if [ "$MODE" != status ] && [ -n "$GITBIN" ]; then
    case "$("$GITBIN" config --global --get-all credential.https://github.com.helper 2>/dev/null)" in *"gh"*"auth git-credential"*) ;; *) "$GH" auth setup-git --hostname github.com >/dev/null 2>&1 ;; esac
    # 커밋에 적힐 이름. 진짜 메일 주소 대신 GitHub 이 주는 주소를 쓴다
    [ -n "$ME" ] && [ -z "$("$GITBIN" config --global user.name)" ] && "$GITBIN" config --global user.name "$ME"
    [ -n "$ID" ] && [ -z "$("$GITBIN" config --global user.email)" ] && "$GITBIN" config --global user.email "$ID+$ME@users.noreply.github.com"
  fi
  rm -f "$PIDF" "$LOG"
  echo "LOGIN ok ${ME:-unknown}"
elif login_alive && [ -n "$(login_code)" ]; then echo "LOGIN waiting"; echo "CODE $(login_code)"
else echo "LOGIN missing"; fi

if [ "$MODE" = github ]; then
  if [ -z "$GITBIN" ] || [ -z "$GH" ]; then echo "NEXT something failed above. Run this once more, then tell the user what failed."
  elif [ $LOGIN = yes ]; then echo "NEXT ready. Continue with the next step of the guide."
  elif login_alive; then echo "NEXT login is not approved yet. Show the same code again."
  else echo "NEXT ask if the user has a GitHub account, then run: prepare.sh login"; fi
  exit 0
fi

PLUG=no; CL=$(find_claude)
pver(){ "$CL" plugin list 2>/dev/null | awk -v p="$PLUGIN" 'index($0,p){f=1;next} f&&/Version:/{print $2;exit}'; }
if [ -z "$CL" ]; then echo "PLUGIN fail: claude program not found"
else
  V=$(pver)
  if [ "$MODE" = install ] && [ -n "$GITBIN" ]; then
    OUT=$("$CL" plugin marketplace add "$REPO" 2>&1); "$CL" plugin marketplace update claude-lecture-practice >/dev/null 2>&1
    if [ -z "$V" ]; then OUT="$OUT $("$CL" plugin install "$PLUGIN" 2>&1)"; N=installed; else "$CL" plugin update "$PLUGIN" >/dev/null 2>&1; N=already-there; fi
    W=$(pver); [ -n "$V" ] && [ "$W" != "$V" ] && N=updated; V=$W
  fi
  if [ -n "$V" ]; then PLUG=yes; echo "PLUGIN ok $V ${N:-already-there}"; else echo "PLUGIN missing $(printf %s "${OUT:-}" | tail -1 | cut -c1-200)"; fi
fi

if [ -z "$GITBIN" ] || [ -z "$GH" ] || { [ $PLUG = no ] && [ "$MODE" != status ]; }; then echo "NEXT something failed above. Run prepare.sh once more, then tell the user what failed."
elif [ $LOGIN = no ] && login_alive; then echo "NEXT login is not approved yet. Show the same code again."
elif [ $LOGIN = no ]; then echo "NEXT ask if the user has a GitHub account, then run: prepare.sh login"
else echo "NEXT all done. Show the table and tell the user to quit and reopen Claude."; fi
