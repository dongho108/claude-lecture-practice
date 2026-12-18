#!/usr/bin/perl
# 나만의 AI 오피스: 저장(커밋)하기 전 검사
# 1) .gitignore 에 올리면 안 되는 파일을 적어 둔다. 2) 이번에 저장될 내용에 비밀번호나 키 같은 것이 있는지 찾는다.
# 찾은 값은 화면에 찍지 않고 파일과 줄 번호만 알려 준다. 커밋이나 푸시는 하지 않는다.
# 사용: 회사 폴더에서 perl <플러그인 폴더>/scripts/save-check.pl [--all]
#   그냥 쓰면 새로 바뀐 것과 아직 올리지 않은 커밋만, --all 이면 모든 파일과 모든 커밋을 본다 (GitHub에 처음 올릴 때).
#   --range A..B 이면 그 사이 커밋에서 더해진 것만 본다 (브랜치를 합치기 전). 파일은 바꾸지 않는다.
#   --rules 이면 CLAUDE.md 에 "저장하는 법"만 넣고 끝난다. 검사하지 않고 git 도 부르지 않는다.
# 끝나는 값: 0 괜찮음, 3 사용자에게 물을 것이 있음, 1 오류
# 필요한 것: git, perl. 둘 다 Git for Windows 에 같이 들어 있다. 파일 이름 말고는 영어로만 찍는다.
use strict;
use warnings;
use utf8;
use Encode ();

my $MAX_READ = 5_000_000;     # 이보다 큰 파일은 이름만 본다
my $MAX_PUSH = 95_000_000;    # GitHub은 100MB 넘는 파일을 받지 않는다

# 윈도우 사용자 이름이 한글이면 PowerShell 에서 부른 perl 이 홈 폴더를 C:\Users\?? 로 잘못 안다. 그러면 git 이 멈춘다.
$ENV{HOME} = $ENV{USERPROFILE} if $ENV{USERPROFILE} && $^O =~ /msys|cygwin/ && !(defined $ENV{HOME} && -d $ENV{HOME});

sub fail { print STDERR "error: $_[0]\n"; exit 1 }
my ($all, $rules_only, $only_range) = (0, 0, '');
while (@ARGV) {
    my $a = shift @ARGV;
    if ($a eq '--all') { $all = 1 }
    elsif ($a eq '--rules') { $rules_only = 1 }
    elsif ($a eq '--range' && @ARGV && $ARGV[0] =~ /^[^-\s]\S*\.\.\S+$/) { $only_range = shift @ARGV }
    else { fail("unknown option: $a") }
}

sub git {                                             # 결과를 바이트 그대로 돌려준다. 실패하면 undef
    open my $fh, '-|', 'git', '-c', 'core.quotepath=off', @_ or fail('cannot run git');
    binmode $fh;
    local $/; my $out = <$fh>;
    return close($fh) ? (defined $out ? $out : '') : undef;
}
sub quiet_ok {                                        # 됐는지만 본다. 윈도우 PowerShell 에는 sh 가 없어 셸을 거치지 않는다
    open my $out, '>&', \*STDOUT; open my $err, '>&', \*STDERR;
    open STDOUT, '>', '/dev/null'; open STDERR, '>', '/dev/null';
    my $rc = system { 'git' } 'git', @_;
    open STDOUT, '>&', $out; open STDERR, '>&', $err;
    return $rc == 0;
}

# ---------- 저장하는 법 ----------
# 클라우드와 핸드폰에는 이 플러그인이 없다. 그래서 규칙을 저장소에 같이 올라가는 CLAUDE.md 에 적어 둔다.
sub add_rules {
    my ($branch) = @_;
    return unless -f Encode::encode('UTF-8', 'office/회사규칙.md');
    (my $here = $0) =~ s{\\}{/}g; $here = $here =~ m{^(.*)/} ? $1 : '.';
    my $read = sub { open my $fh, '<:raw', $_[0] or return undef; local $/; my $t = <$fh>; close $fh; return defined $t ? $t : '' };
    my $tpl = $read->("$here/../templates/wiki/CLAUDE.md");
    my $head = Encode::encode('UTF-8', '## 저장하는 법');
    my ($rule) = defined $tpl ? $tpl =~ /^(\Q$head\E\r?\n.*?)(?=^## |\z)/ms : ();
    return unless $rule;
    $rule =~ s/\s+\z/\n/; $rule =~ s/\bmain\b/$branch/g if $branch ne 'main';
    my $put = sub {
        my ($file, $text) = @_;
        my $old = $read->($file); return unless defined $old;
        my $crlf = $old =~ /\r\n/; $text =~ s/\r?\n/\r\n/g if $crlf;
        my $nl = $crlf ? "\r\n" : "\n";
        open my $fh, '>>:raw', $file or return;
        print {$fh} ($old eq '' || $old =~ /\n\z/ ? '' : $nl), $nl, $text;
        close $fh; print "rules: added to $file\n";
    };
    my ($md) = grep { -f $_ } 'CLAUDE.md', '.claude/CLAUDE.md';
    $put->($md, $rule) if $md && index($read->($md), $head) < 0;
    my $line = Encode::encode('UTF-8', "저장은 CLAUDE.md 의 \"저장하는 법\"대로 $branch 에 바로 커밋하고 푸시한다. 브랜치나 풀 리퀘스트를 만들지 않는다.\n");
    $put->('AGENTS.md', $line) if -f 'AGENTS.md' && index($read->('AGENTS.md'), Encode::encode('UTF-8', '저장하는 법')) < 0;
}
if ($rules_only) { add_rules('main'); print "ok rules\n"; exit 0 }

fail('not a git repository') unless quiet_ok('rev-parse', '--is-inside-work-tree');
my $prefix = git('rev-parse', '--show-prefix');
fail('not the top folder of this repository') if !defined $prefix || $prefix =~ /\S/;

if (!$only_range) {
    my $has = sub { quiet_ok('rev-parse', '--verify', "refs/heads/$_[0]") || quiet_ok('rev-parse', '--verify', "refs/remotes/origin/$_[0]") };
    add_rules(!$has->('main') && $has->('master') ? 'master' : 'main');
}

# ---------- .gitignore ----------
my @IGNORE = ('office/state/*', '!office/state/.gitkeep', '.claude/settings.local.json', '.env', '.env.*', '!.env.example',
    '*.pem', '*.p12', '*.pfx', 'id_rsa*', 'id_ed25519*', 'credentials*.json', '.DS_Store', 'Thumbs.db');
if (!$only_range) {
    my $old = '';
    if (open my $fh, '<:raw', '.gitignore') { local $/; $old = <$fh>; $old = '' unless defined $old; close $fh }
    my %have = map { s/\s+$//r => 1 } split /\n/, $old;
    my @add = grep { !$have{$_} } @IGNORE;
    if (@add) {
        my $nl = $old =~ /\r\n/ ? "\r\n" : "\n";
        my $text = ($old eq '' || $old =~ /\n\z/ ? '' : $nl) . ($old eq '' ? '' : $nl)
            . join($nl, Encode::encode('UTF-8', '# 나만의 AI 오피스: 올리지 않을 파일 (현황판 기록, 열쇠와 비밀번호)'), @add) . $nl;
        open my $fh, '>>:raw', '.gitignore' or fail("cannot write .gitignore: $!");
        print {$fh} $text;
        close $fh or fail("cannot write .gitignore: $!");
        printf "gitignore: added %d lines\n", scalar @add;
    }
}

# ---------- 비밀값처럼 보이는 것 ----------
my $KEY = qr/
    sk-[A-Za-z0-9_\-]{20,} | gh[pousr]_[A-Za-z0-9]{30,} | github_pat_[A-Za-z0-9_]{30,} | xox[abeprs]-[A-Za-z0-9\-]{10,}
  | (?:AKIA|ASIA)[0-9A-Z]{16} | AIza[A-Za-z0-9_\-]{35} | eyJ[A-Za-z0-9_\-]{15,}\.eyJ[A-Za-z0-9_\-]{10,}
  | [a-z]+:\/\/[^\s:\/\@]+:[^\s:\/\@]{4,}\@
/x;
my $SEP   = qr/["'`*|\s]*/;
my $KO_PW = qr/비밀번호|패스워드|비번|암호/;
my $EN_PW = qr/password|passwd|pwd/i;
my $EN_KEY = qr/(?:api|access|secret|private|service|encryption)[_\- ]?key|secret|(?:access|auth|bearer|refresh|bot|api)[_\- ]?token|token|인증키|API\s?키/i;
my $SECRET_NAME = qr/비밀번호|패스워드|(?:^|[^a-z])(?:secret|credential|password|passwd)s?(?:[^a-z]|$)|^\.env(?:\..+)?$|\.(?:pem|p12|pfx|keystore|jks)$|^id_(?:rsa|ed25519|ecdsa)/i;

sub placeholder { $_[0] =~ /^(?:[xX*.\-_•]+|[<\$\{\[(].*|your.*|example.*|https?:.*|process\.env.*|os\.environ.*)$/i }
sub luhn {
    my ($sum, $alt) = (0, 0);
    for my $d (reverse split //, $_[0]) { my $n = $alt ? $d * 2 : $d; $n -= 9 if $n > 9; $sum += $n; $alt = !$alt }
    return $sum % 10 == 0;
}
sub kind_of {                                         # 한 줄에서 찾은 종류. 없으면 빈 글
    my ($l) = @_;
    return 'private-key' if $l =~ /-----BEGIN [A-Z ]*PRIVATE KEY/;
    while ($l =~ /($KEY)/g) { return 'key' if $1 =~ /\d/ || $1 =~ m{://} }
    while ($l =~ /(?:$KO_PW)$SEP(?:[:=]|은|는|이|가)?$SEP([\x21-\x7E]{4,})/g) { my $v = $1; return 'password' if $v =~ /\d/ && !placeholder($v) }
    while ($l =~ /(?:$EN_PW)$SEP[:=|]$SEP([\x21-\x7E]{4,})/g) { my $v = $1; return 'password' if $v =~ /[\d!\@#%^&]/ && !placeholder($v) }
    while ($l =~ /(?:$EN_KEY)$SEP(?:[:=|]|은|는)$SEP([\x21-\x7E]{12,})/g) { my $v = $1; return 'key' if $v =~ /\d/ && !placeholder($v) }
    return 'resident-number' if $l =~ /(?<!\d)\d{2}(?:0[1-9]|1[0-2])(?:0[1-9]|[12]\d|3[01])-[1-8]\d{6}(?!\d)/
        || $l =~ /주민[^\d\n]{0,12}\d{13}(?!\d)/;
    while ($l =~ /(?<!\d)(\d{4})[- ](\d{4})[- ](\d{4})[- ](\d{4})(?!\d)/g) { return 'card-number' if luhn("$1$2$3$4") }
    while ($l =~ /(계좌|은행)[^\d\n]{0,20}(\d[\d\-]{8,}\d)(?!\d)/g) {
        my ($word, $v) = ($1, $2); (my $d = $v) =~ tr/0-9//cd;
        next if $d =~ /^01[016789]\d{7,8}$/;             # 휴대전화 번호
        return 'bank-account' if length $d >= 10 && length $d <= 14 && ($word eq '계좌' || $v =~ /-/);
    }
    return '';
}
sub text_of {                                         # 바이트를 글로. 글이 아닌 파일이면 undef
    my ($b) = @_;
    return Encode::decode('UTF-16', $b) if $b =~ /^(?:\xFF\xFE|\xFE\xFF)/;
    return undef if substr($b, 0, 8000) =~ /\0/;
    for my $enc ('UTF-8', 'cp949') { my $c = $b; my $t = eval { Encode::decode($enc, $c, Encode::FB_CROAK()) }; return $t if defined $t }
    return Encode::decode('UTF-8', $b);
}

my (%seen, $found, $files);
($found, $files) = (0, 0);
sub hit { my ($kind, $path, $line, $where) = @_; return if $seen{"$kind\0$path\0$where"}{$line}++; $found++; print "found $kind $path" . ($line ? ":$line" : '') . "$where\n" }
sub check_name { my ($path) = @_; my $base = (split m{/}, $path)[-1]; my $t = Encode::decode('UTF-8', $base); hit('secret-file-name', $path, 0, '') if $t =~ $SECRET_NAME && $t ne '.env.example' }
sub check_file {
    my ($path) = @_;
    return if -l $path || !-f $path;
    $files++;
    check_name($path);
    my $size = -s $path || 0;
    if ($size > $MAX_PUSH) { $found++; printf "found too-big %s (%d MB)\n", $path, $size / 1_000_000 }
    return if $size > $MAX_READ;
    open my $fh, '<:raw', $path or return;
    local $/; my $b = <$fh>; close $fh;
    my $t = text_of(defined $b ? $b : '');
    return unless defined $t;
    my $n = 0;
    for my $l (split /\r\n|\n|\r/, $t) { $n++; my $k = kind_of($l); hit($k, $path, $n, '') if $k }
}
sub check_diff {                                      # -U0 diff 에서 더해진 줄만 본다
    my ($diff, $where) = @_;
    my ($path, $line, $left, $new) = ('', 0, 0, 0);
    for my $l (split /\n/, $diff) {
        if ($left > 0 && $l =~ /^\+(.*)/) {
            my $t = text_of($1); $left--;
            my $k = defined $t ? kind_of($t) : '';
            hit($k, $path, $line, $where) if $k;
            $line++;
        }
        elsif ($l =~ /^diff --git /)     { ($path, $left, $new) = ('', 0, 0) }
        elsif ($l =~ /^new file mode/)   { $new = 1 }
        elsif ($l =~ m{^\+\+\+ "?b/(.*?)"?\s*$}) { $path = $1; $files++ unless $where; check_name($path) if $new }
        elsif ($l =~ /^\@\@ -\S+ \+(\d+)(?:,(\d+))? \@\@/) { ($line, $left) = ($1, defined $2 ? $2 : 1) }
    }
}

my @DIFF = qw(-U0 --no-color --no-ext-diff --no-textconv --no-renames --src-prefix=a/ --dst-prefix=b/);
if ($only_range) {
    my ($log, $diff) = (git('log', '-p', '--format=', @DIFF, $only_range), git('diff', '--name-only', '-z', join('...', split /\.\./, $only_range, 2)));
    fail('cannot read that range') unless defined $log && defined $diff;
    $files = () = $diff =~ /\0/g;
    check_diff($log, ' (in a commit to merge)');
    printf "%s files=%d found=%d\n", ($found ? 'STOP' : 'ok'), $files, $found;
    exit($found ? 3 : 0);
}
my $has_head = quiet_ok('rev-parse', '--verify', 'HEAD');
my @list = ('ls-files', '-z', '-o', '--exclude-standard');
push @list, '-c' if $all || !$has_head;
my %once;
check_file($_) for grep { !$once{$_}++ } split /\0/, (git(@list) // fail('git ls-files failed'));
if ($has_head) {
    if (!$all) {
        check_diff(git('diff', 'HEAD', @DIFF) // '', '');
        for my $p (split /\0/, git('diff', 'HEAD', '--name-only', '-z', '--diff-filter=AM') // '') {
            if (-f $p && -s $p > $MAX_PUSH) { $found++; printf "found too-big %s (%d MB)\n", $p, (-s $p) / 1_000_000 }
        }
    }
    my $range = $all ? 'HEAD' : quiet_ok('rev-parse', '--verify', '@{u}') ? '@{u}..HEAD' : '';
    check_diff(git('log', '-p', '--format=', @DIFF, $range) // '', ' (in an earlier commit)') if $range;
}

# 이미 빼 둔 비밀 파일도 알려 준다
for my $p (split /\0/, git('ls-files', '-z', '-o', '-i', '--exclude-standard') // '') {
    my $base = Encode::decode('UTF-8', (split m{/}, $p)[-1]);
    print "left-out $p\n" if $base =~ $SECRET_NAME || $base =~ /^credentials.*\.json$/i;
}
# 이름이 없으면 git 이 컴퓨터 계정 이름으로 멋대로 커밋한다. 그 전에 물어보게 한다.
my $no_name = !quiet_ok('config', 'user.name') || !quiet_ok('config', 'user.email');
print "need-name: git user.name or user.email is empty. Ask before committing.\n" if $no_name;
printf "%s files=%d found=%d\n", ($found || $no_name ? 'STOP' : 'ok'), $files, $found;
exit($found || $no_name ? 3 : 0);
