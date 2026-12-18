#!/usr/bin/perl
# 나만의 AI 오피스: GitHub에서 받을 것이 있는지 본다
# 원격을 받아 와서(fetch) main 에 새로 올라온 커밋 수와, 아직 main 에 안 들어간 브랜치를 한 줄씩 알려 준다.
# 합치거나 지우지 않는다. 내 파일도 바꾸지 않는다.
# 사용: 회사 폴더에서 perl <플러그인 폴더>/scripts/incoming.pl
# 끝나는 값: 0 봤음, 1 오류 (로그인이 안 됐거나 원격이 없음)
use strict;
use warnings;
use Encode ();

# 윈도우 사용자 이름이 한글이면 PowerShell 에서 부른 perl 이 홈 폴더를 잘못 안다
$ENV{HOME} = $ENV{USERPROFILE} if $ENV{USERPROFILE} && $^O =~ /msys|cygwin/ && !(defined $ENV{HOME} && -d $ENV{HOME});
$ENV{GIT_TERMINAL_PROMPT} = 0;

sub fail { print "error: $_[0]\n"; exit 1 }
sub git { open my $fh, '-|', 'git', '-c', 'core.quotepath=off', @_ or fail('cannot run git'); local $/; my $o = <$fh>; my $ok = close $fh; $o = '' unless defined $o; $o =~ s/\s+\z//; return wantarray ? ($o, $ok) : $o }
sub lines { return grep { length } split /\n/, scalar git(@_) }

my ($remote) = lines('remote');
fail('no remote. This folder is not connected to GitHub yet') unless $remote;
my (undef, $ok) = git('-c', 'credential.interactive=false', 'fetch', '--quiet', '--prune', $remote);
fail('fetch failed. Sign-in or network problem') unless $ok;

my %refs = map { $_ => 1 } lines('for-each-ref', '--format=%(refname:lstrip=3)', "refs/remotes/$remote");
my $main = $refs{main} ? 'main' : $refs{master} ? 'master' : fail('no main branch on the remote');
my $here = git('branch', '--show-current');
my ($ahead, $behind) = split ' ', scalar git('rev-list', '--left-right', '--count', "$main...$remote/$main");
($ahead, $behind) = (0, 0) unless defined $behind;
my @dirty = lines('status', '--porcelain');
printf "main=%s here=%s new-on-github=%d not-uploaded=%d unsaved-files=%d\n", $main, $here || '(none)', $behind, $ahead, scalar @dirty;

# 내가 했거나 클로드가 한 커밋인지 본다
my $me = lc git('config', 'user.email');
my %known = map { lc $_ => 1 } ($me, 'noreply@anthropic.com');
my ($login) = $me =~ /^(?:\d+\+)?([^@]+)\@users\.noreply\.github\.com$/;
sub is_mine { my ($e) = @_; $e = lc $e; return 1 if $known{$e}; return defined $login && $e =~ /^(?:\d+\+)?\Q$login\E\@users\.noreply\.github\.com$/ }

my $n = 0;
for my $b (sort grep { $_ ne 'HEAD' && $_ ne $main } keys %refs) {
    my $ref = "$remote/$b";
    my $count = git('rev-list', '--count', "$remote/$main..$ref");
    if (!$count) { print "already-in-main $b\n"; next }
    $n++;
    my ($when, $secs, $subject) = split /\x1f/, scalar git('log', '-1', '--format=%cd%x1f%ct%x1f%s', '--date=format:%Y-%m-%d %H:%M', $ref);
    my @emails = lines('log', '--format=%ae', "$remote/$main..$ref");
    my @others = do { my %s; grep { !$s{$_}++ } grep { !is_mine($_) } @emails };
    my $days = int((time - $secs) / 86400);
    my @files = lines('diff', '--name-only', "$remote/$main...$ref");
    my @why;
    push @why, 'not-a-claude-branch' unless $b =~ m{^claude/};
    push @why, 'someone-else' if @others;
    push @why, 'old' if $days > 7;
    printf "branch %s %s commits=%d files=%d last=%s days-ago=%d | %s | %s\n", $b, (@why ? 'ASK(' . join(',', @why) . ')' : 'OK'), $count, scalar @files, $when, $days, $subject, join(', ', @files > 5 ? (@files[0 .. 4], '...') : @files);
}
print $n || $behind ? "NEXT receive\n" : "NEXT nothing new\n";
