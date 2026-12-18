# my-ai-office: get a Windows PC ready (Git, GitHub CLI, GitHub sign-in, plugin)
# Safe to run many times. Skips what is already there. No administrator rights needed.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File prepare.ps1 [install|github|login|status]
# Output lines are "NAME state detail". The last NEXT line says what to do next. Tokens are never printed.
# Sources: github.com/git-for-windows/git and github.com/cli/cli. Every file is checked with SHA-256.
# Keep this file ASCII only: Windows PowerShell 5.1 misreads other characters.
param([string]$Mode = 'install')
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

$GhVer = '2.108.0'
$Repo = 'dongho108/claude-lecture-practice'; $Plugin = 'my-ai-office@claude-lecture-practice'
$GitBase = 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2'
$Arch = $env:PROCESSOR_ARCHITECTURE; if ($env:PROCESSOR_ARCHITEW6432) { $Arch = $env:PROCESSOR_ARCHITEW6432 }
if ($Arch -eq 'ARM64') {
  $GitFile = 'Git-2.56.1.2-arm64.exe'; $GitSha = '5ff5bb442ad5cfead030b4a3e490dc7e7d74b83f3a6b1ed85c8e66529c36cbff'
  $GhName = "gh_${GhVer}_windows_arm64"; $GhSha = 'b5c83ab9c836e89ebbe779902495565903b9eddf98688c7bf4af8898693c087e'
} else {
  $GitFile = 'Git-2.56.1.2-64-bit.exe'; $GitSha = '4666c08263a3d9e2b2631cc27a4b4b4fac67ce9815470b8fe10219dc09bd8b1f'
  $GhName = "gh_${GhVer}_windows_amd64"; $GhSha = 'fbf16c540c4c167fd0b55da15e52cd62ee47a36bdb54e3092583699eff301ef7'
}
$Cache = Join-Path $env:LOCALAPPDATA 'my-ai-office'
$GhDir = Join-Path $env:LOCALAPPDATA 'Programs\GitHubCLI'
$Log = Join-Path $Cache 'login.log'; $PidFile = Join-Path $Cache 'login.pid'
Remove-Item Env:GH_TOKEN, Env:GITHUB_TOKEN -ErrorAction SilentlyContinue
$env:GIT_TERMINAL_PROMPT = '0'; $env:CLAUDE_CODE_PLUGIN_PREFER_HTTPS = '1'; $env:GH_PROMPT_DISABLED = '1'; $env:GH_NO_UPDATE_NOTIFIER = '1'
New-Item -ItemType Directory -Force -Path $Cache | Out-Null

function Works([string]$exe) { if (-not $exe -or -not (Test-Path -LiteralPath $exe)) { return $false }; try { & $exe --version *> $null; return ($LASTEXITCODE -eq 0) } catch { return $false } }
function Find-Exe([string]$name, [string[]]$places) {
  $list = @(Get-Command $name -CommandType Application -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source }) + $places
  foreach ($p in $list) { if (Works $p) { return $p } }
  return $null
}
function Find-Git {
  $places = @()
  foreach ($k in 'HKCU:\Software\GitForWindows', 'HKLM:\Software\GitForWindows') {
    $d = (Get-ItemProperty -Path $k -ErrorAction SilentlyContinue).InstallPath; if ($d) { $places += (Join-Path $d 'cmd\git.exe') }
  }
  $places += (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
  if ($env:ProgramFiles) { $places += (Join-Path $env:ProgramFiles 'Git\cmd\git.exe') }
  Find-Exe 'git.exe' $places
}
function Find-Gh {
  $places = @((Join-Path $GhDir 'bin\gh.exe'))
  if ($env:ProgramFiles) { $places += (Join-Path $env:ProgramFiles 'GitHub CLI\gh.exe') }
  Find-Exe 'gh.exe' $places
}
function Find-Claude {
  $c = @($env:CLAUDE_CODE_EXECPATH)
  if ($env:CLAUDE_PID) { try { $c += (Get-Process -Id $env:CLAUDE_PID -ErrorAction Stop).Path } catch {} }
  $c += @(Get-Command claude.exe -CommandType Application -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
  $c += (Join-Path $env:USERPROFILE '.local\bin\claude.exe')
  $roots = @((Join-Path $env:APPDATA 'Claude\claude-code')) + @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Filter 'Claude*' -Directory -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'LocalCache\Roaming\Claude\claude-code' })
  foreach ($r in $roots) { if (Test-Path -LiteralPath $r) { $c += @(Get-ChildItem -LiteralPath $r -Recurse -Depth 3 -Filter 'claude.exe' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | ForEach-Object { $_.FullName }) } }
  foreach ($p in $c) { if ($p -and (Split-Path $p -Leaf) -eq 'claude.exe' -and (Test-Path -LiteralPath $p)) { return $p } }
  return $null
}
function Same-Hash([string]$file, [string]$sha) { (Test-Path -LiteralPath $file) -and ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $sha) }
function Fetch([string]$url, [string]$file, [string]$sha) {
  $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
  for ($i = 1; $i -le 3; $i++) {
    if (Same-Hash $file $sha) { return $true }
    if (Test-Path -LiteralPath $curl) { & $curl -fsSL --connect-timeout 20 --retry 2 -C - -o $file $url 2>$null }
    else { try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file } catch {} }
    if (Same-Hash $file $sha) { return $true }
    if ($i -ge 2) { Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue }
  }
  return $false
}
function Add-UserPath([string]$dir) {
  $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
  $old = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
  if (($old -split ';') -notcontains $dir) {
    $new = if ($old) { $old.TrimEnd(';') + ';' + $dir } else { $dir }
    $key.SetValue('Path', $new, 'ExpandString')
    [Environment]::SetEnvironmentVariable('MY_AI_OFFICE_REFRESH', $null, 'User')   # tells running programs that the environment changed
  }
  $key.Close()
}
function Install-Git {
  $exe = Join-Path $Cache $GitFile
  if (-not (Fetch "$GitBase/$GitFile" $exe $GitSha)) { Write-Output 'GIT fail download'; return }
  $p = Start-Process -FilePath $exe -ArgumentList '/VERYSILENT', '/NORESTART', '/NOCANCEL', '/SP-', '/SUPPRESSMSGBOXES' -PassThru -Wait
  if ($p.ExitCode -ne 0) { Write-Output "GIT fail installer-exit-$($p.ExitCode)" } else { Remove-Item -LiteralPath $exe -Force -ErrorAction SilentlyContinue }
}
function Install-Gh {
  $zip = Join-Path $Cache "$GhName.zip"
  if (-not (Fetch "https://github.com/cli/cli/releases/download/v$GhVer/$GhName.zip" $zip $GhSha)) { Write-Output 'GH fail download'; return }
  try { New-Item -ItemType Directory -Force -Path $GhDir | Out-Null; Expand-Archive -LiteralPath $zip -DestinationPath $GhDir -Force; Remove-Item -LiteralPath $zip -Force } catch { Write-Output 'GH fail unpack'; return }
  Add-UserPath (Join-Path $GhDir 'bin')
}
function Logged-In { if (-not $Gh) { return $false }; & $Gh auth status --hostname github.com *> $null; return ($LASTEXITCODE -eq 0) }
function Login-Alive { if (-not (Test-Path -LiteralPath $PidFile)) { return $false }; $id = (Get-Content -LiteralPath $PidFile -TotalCount 1); try { $pr = Get-Process -Id $id -ErrorAction Stop; return ($pr.ProcessName -in 'cmd', 'gh') } catch { return $false } }
function Login-Code { if (Test-Path -LiteralPath $Log) { $m = [regex]::Match([string](Get-Content -LiteralPath $Log -Raw -ErrorAction SilentlyContinue), '[0-9A-Z]{4}-[0-9A-Z]{4}'); if ($m.Success) { return $m.Value } }; return '' }

$NewGit = $false; $NewGh = $false
$Git = Find-Git; $Gh = Find-Gh
if ($Mode -in 'install', 'github') {
  if (-not $Git) { Install-Git; $Git = Find-Git; $NewGit = [bool]$Git }
  if (-not $Gh) { Install-Gh; $Gh = Find-Gh; $NewGh = [bool]$Gh }
}
# This session started before the install, so put the new programs on its PATH by hand.
if ($Git) { $env:Path = (Split-Path $Git) + ';' + $env:Path }
if ($Gh) { $env:Path = (Split-Path $Gh) + ';' + $env:Path }

if ($Mode -eq 'login') {
  if (-not $Gh) { 'GH missing'; 'NEXT run prepare.ps1 first'; exit 1 }
  if (-not (Logged-In)) {
    $old = (Test-Path -LiteralPath $Log) -and ((Get-Item -LiteralPath $Log).CreationTime -lt (Get-Date).AddMinutes(-13))
    if (-not (Login-Alive) -or -not (Login-Code) -or $old) {
      if (Login-Alive) { & taskkill.exe /T /F /PID (Get-Content -LiteralPath $PidFile -TotalCount 1) *> $null }
      Remove-Item -LiteralPath $Log, $PidFile -Force -ErrorAction SilentlyContinue
      $env:MAO_GH = $Gh; $env:MAO_LOG = $Log
      # Started through the shell so it keeps waiting after this script ends and does not hold our output open.
      $p = Start-Process -FilePath $env:ComSpec -ArgumentList '/d /s /c ""%MAO_GH%" auth login --hostname github.com --git-protocol https --web --skip-ssh-key > "%MAO_LOG%" 2>&1 < NUL"' -WindowStyle Hidden -PassThru
      Set-Content -LiteralPath $PidFile -Value $p.Id -Encoding ASCII
      for ($i = 0; $i -lt 60; $i++) { if (Login-Code) { break }; if (-not (Login-Alive)) { break }; Start-Sleep -Milliseconds 500 }
    }
    $code = Login-Code
    if (-not $code) { "LOGIN fail: $(Get-Content -LiteralPath $Log -Tail 1 -ErrorAction SilentlyContinue)"; 'NEXT retry login once'; exit 1 }
    try { Set-Clipboard -Value $code } catch {}
    try { Start-Process 'https://github.com/login/device' } catch {}
    'LOGIN waiting'; "CODE $code"
    'NEXT show the code to the user now and stop. When the user says it is done, run prepare.ps1 again.'
    exit 0
  }
}

if ($Git) { "GIT ok $((& $Git --version) -replace '^git version ', '') $(if ($NewGit) { 'installed' } else { 'already-there' })" } else { 'GIT missing' }
if ($Gh) { "GH ok $(((& $Gh --version) | Select-Object -First 1) -replace '^gh version (\S+).*', '$1') $(if ($NewGh) { 'installed' } else { 'already-there' })" } else { 'GH missing' }

$Login = $false
for ($i = 0; $i -lt 4; $i++) { if (Logged-In) { $Login = $true; break }; if (-not (Login-Alive)) { break }; Start-Sleep -Seconds 2 }
if ($Login) {
  $me = & $Gh api user --jq .login 2>$null; $id = & $Gh api user --jq .id 2>$null
  if ($Mode -ne 'status' -and $Git) {
    if (-not ((& $Git config --global --get-all credential.https://github.com.helper 2>$null) -match 'auth git-credential')) { & $Gh auth setup-git --hostname github.com *> $null }
    if ($me -and -not (& $Git config --global user.name)) { & $Git config --global user.name $me }
    if ($id -and -not (& $Git config --global user.email)) { & $Git config --global user.email "$id+$me@users.noreply.github.com" }
  }
  Remove-Item -LiteralPath $Log, $PidFile -Force -ErrorAction SilentlyContinue
  "LOGIN ok $me"
} elseif ((Login-Alive) -and (Login-Code)) { 'LOGIN waiting'; "CODE $(Login-Code)" } else { 'LOGIN missing' }

if ($Mode -eq 'github') {
  if (-not $Git -or -not $Gh) { 'NEXT something failed above. Run this once more, then tell the user what failed.' }
  elseif ($Login) { 'NEXT ready. Continue with the next step of the guide.' }
  elseif (Login-Alive) { 'NEXT login is not approved yet. Show the same code again.' }
  else { 'NEXT ask if the user has a GitHub account, then run: prepare.ps1 login' }
  exit 0
}

$Cl = Find-Claude; $V = $null; $N = 'already-there'; $out = ''
function Plugin-Version { $hit = $false; foreach ($l in @(& $Cl plugin list 2>$null)) { if ("$l".Contains($Plugin)) { $hit = $true } elseif ($hit -and "$l" -match 'Version:\s*(\S+)') { return $Matches[1] } }; return $null }
if (-not $Cl) { 'PLUGIN fail: claude program not found' }
else {
  $V = Plugin-Version
  if ($Mode -eq 'install' -and $Git) {
    $was = $V
    $out = (& $Cl plugin marketplace add $Repo 2>&1 | Out-String); & $Cl plugin marketplace update claude-lecture-practice *> $null
    if (-not $V) { $out += (& $Cl plugin install $Plugin 2>&1 | Out-String); $N = 'installed' } else { & $Cl plugin update $Plugin *> $null }
    $V = Plugin-Version; if ($was -and $V -ne $was) { $N = 'updated' }
  }
  if ($V) { "PLUGIN ok $V $N" } else { $t = ($out -replace '\s+', ' ').Trim(); "PLUGIN missing $($t.Substring([Math]::Max(0, $t.Length - 200)))" }
}

if (-not $Git -or -not $Gh -or (-not $V -and $Mode -ne 'status')) { 'NEXT something failed above. Run prepare.ps1 once more, then tell the user what failed.' }
elseif (-not $Login -and (Login-Alive)) { 'NEXT login is not approved yet. Show the same code again.' }
elseif (-not $Login) { 'NEXT ask if the user has a GitHub account, then run: prepare.ps1 login' }
else { 'NEXT all done. Show the table and tell the user to quit and reopen Claude.' }
exit 0
