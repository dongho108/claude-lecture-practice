#!/usr/bin/perl
# 나만의 AI 오피스: 시냅스 지도 만들기
# 회사 폴더의 노트(.md)와 [[링크]], #태그를 읽어 office/map/시냅스지도.html 한 장을 만든다.
# 노트는 읽기만 한다. 지도에는 노트 앞부분이 들어가므로 office/map/ 은 git 에 올라가지 않게 막아 둔다.
# 사용: 회사 폴더에서 perl <플러그인 폴더>/scripts/synapse-map.pl [--skip 폴더이름]...
# 필요한 것: perl 뿐. 맥에는 들어 있고, 윈도우에는 Git for Windows 에 같이 들어 있다. (python 은 없어도 된다)
# 화면에 찍는 말은 영어로만 쓴다. 윈도우 PowerShell 에서 한글이 깨져 보이는 일을 피하려는 것이다.
use strict;
use warnings;
use utf8;
use Encode ();

my $OUT_DIR  = 'office/map';
my $OUT_FILE = '시냅스지도.html';
my $PREVIEW  = 320;                  # 미리보기 글자 수
my $MAX_SIZE = 2_000_000;            # 이보다 큰 노트는 점만 찍고 내용은 읽지 않는다
my %SKIP_DIR = map { $_ => 1 } qw(node_modules __pycache__ venv dist build);
my $SECRET_NAME = qr/(?:^|[^a-z])(?:secret|credential|password|token)s?(?:[^a-z]|$)/i;
# 열쇠나 비밀번호처럼 보이는 글자는 미리보기에서 가린다
my $SECRET = qr/
    sk-[A-Za-z0-9_\-]{16,} | gh[pousr]_[A-Za-z0-9]{20,} | xox[abpr]-[A-Za-z0-9\-]{10,} | AKIA[0-9A-Z]{16}
  | eyJ[A-Za-z0-9_\-]{20,}\.[A-Za-z0-9_\-]{10,}
  | (?i:api[_\-\ ]?key|secret|token|password|passwd|비밀번호|패스워드|비번)\s*[:=]\s*\S+
  | [A-Za-z0-9+\/=_\-]{40,}
/x;
my $FILE_EXT = qr/\.(?:png|jpe?g|gif|webp|svg|bmp|heic|pdf|mp[34]|mov|wav|m4a|webm|xlsx?|docx?|pptx?|hwpx?|csv|html?|json|canvas|base|zip|txt|toml|ya?ml|js|ts|py|sh)$/i;

sub fail { print STDERR "error: $_[0]\n"; exit 1 }
fail('this perl cannot read Korean file names. Use the perl that comes with Git for Windows (Git\\usr\\bin\\perl.exe).') if $^O eq 'MSWin32';

my @skip;
while (@ARGV) {
    my $a = shift @ARGV;
    if ($a eq '--skip' && @ARGV) { push @skip, nfc(Encode::decode('UTF-8', shift @ARGV)) }
    else { fail("unknown option: $a") }
}
s{\\}{/}g, s{^\./|/+$}{}g for @skip;

fail('no office/ folder here. Run this in the company folder (set up the company first).') unless -d 'office';

# ---------- 글자 다루기 ----------
# 맥은 한글 파일 이름을 풀어서(ㅎㅏㄴ) 저장할 때가 있어, 모아 쓴 꼴(한)로 맞춰 비교한다.
my $HAS_NFC;
sub nfc {
    $HAS_NFC = eval { require Unicode::Normalize; 1 } ? 1 : 0 unless defined $HAS_NFC;
    return $HAS_NFC ? Unicode::Normalize::NFC($_[0]) : $_[0];
}
sub bytes { Encode::encode('UTF-8', $_[0]) }

sub read_text {
    my ($path) = @_;                                  # 바이트 경로
    open my $fh, '<:raw', $path or return '';
    local $/; my $b = <$fh>; close $fh;
    $b = '' unless defined $b;
    my $t;
    if ($b =~ /^(?:\xFF\xFE|\xFE\xFF)/) { $t = eval { Encode::decode('UTF-16', $b) } }
    $b =~ s/^\xEF\xBB\xBF//;
    my $c = $b;
    $t = eval { Encode::decode('UTF-8', $c, Encode::FB_CROAK()) } unless defined $t;
    $c = $b;
    $t = eval { Encode::decode('cp949', $c, Encode::FB_CROAK()) } unless defined $t;   # 윈도우 옛 메모장
    $t = Encode::decode('UTF-8', $b) unless defined $t;
    $t =~ s/\r\n?/\n/g;
    return nfc($t);
}

sub json {
    my ($v) = @_;
    if (ref $v eq 'ARRAY') { return '[' . join(',', map { json($_) } @$v) . ']' }
    if (ref $v eq 'HASH')  { return '{' . join(',', map { json($_) . ':' . json($v->{$_}) } sort keys %$v) . '}' }
    if (ref $v eq 'SCALAR') { return 0 + $$v }        # 숫자
    (my $s = $v) =~ s/([\\"])/\\$1/g;
    # "<" 도 바꿔 적어 노트 글이 HTML 로 읽히는 일을 막는다
    $s =~ s/([\x00-\x1f<\x{2028}\x{2029}])/sprintf '\\u%04x', ord $1/ge;
    return qq("$s");
}

# ---------- 노트 모으기 ----------
my (@files, @links_to_file, $skipped);
$skipped = 0;
sub walk {
    my ($dir) = @_;                                   # 바이트 경로, 맨 위는 ''
    opendir my $dh, ($dir eq '' ? '.' : $dir) or return;
    my @names = sort grep { !/^\./ } readdir $dh;
    closedir $dh;
    for my $name (@names) {
        my $path = $dir eq '' ? $name : "$dir/$name";
        my $rel  = nfc(Encode::decode('UTF-8', $path));
        my $base = nfc(Encode::decode('UTF-8', $name));
        if (-d $path) {
            next if -l $path || $SKIP_DIR{$base} || $rel eq 'office';
            next if grep { $rel eq $_ || $base eq $_ } @skip;
            if ($base =~ $SECRET_NAME) { $skipped++; next }
            walk($path);
            next;
        }
        next unless $base =~ /\.md$/i;
        next if $rel eq 'AGENTS.md';                  # AI 도구가 읽는 설정 문서라 노트가 아니다
        if ($base =~ $SECRET_NAME) { $skipped++; next }
        if (-l $path) { push @links_to_file, [$rel, $path]; next }
        push @files, [$rel, $path];
    }
}
walk('');
fail('no notes (.md files) in this folder yet.') unless @files;

# ---------- 노트 하나씩 읽기 ----------
sub plain {                                           # 마크다운 기호를 뺀 글
    my ($t) = @_;
    $t =~ s/!\[\[[^\]]*\]\]|!\[[^\]]*\]\([^)]*\)/ /g;
    $t =~ s/\[\[([^\]|#]+)(?:#[^\]|]*)?\|([^\]]+)\]\]/$2/g;
    $t =~ s{\[\[([^\]|#]+)(?:#[^\]]*)?\]\]}{(split m{/}, $1)[-1]}ge;
    $t =~ s/\[([^\]]*)\]\([^)]*\)/$1/g;
    $t =~ s/\*{1,3}|`+|~~|(?<!\w)_{1,3}|_{1,3}(?!\w)//g;
    return $t;
}
sub preview {
    my ($t) = @_;
    $t =~ s/^(```|~~~).*?^\1[^\n]*$/ /gms;
    $t =~ s/\A\s*#[ \t][^\n]*//;                        # 제목은 카드에 따로 나온다
    $t =~ s/<!--.*?-->/ /gs;
    $t =~ s/<[^>\n]+>/ /g;
    $t =~ s{https?://\S+}{}g;
    $t =~ s/^\s{0,3}(?:#{1,6}|>|[-*+]|\d+\.)\s+//gm;
    $t =~ s/^\s*\|.*\|\s*$/ /gm;
    $t =~ s/^\s*[-=*_]{3,}\s*$/ /gm;
    $t =~ s/$SECRET/•••/g;
    $t = plain($t);
    $t =~ s/\s+/ /g; $t =~ s/^ | $//g;
    if (length $t > $PREVIEW) { $t = substr($t, 0, $PREVIEW); $t =~ s/\s+$//; $t .= '…' }
    return $t;
}
sub front_matter {                                    # 맨 위 --- 사이에서 title, tags, aliases 만 읽는다
    my ($fm) = @_;
    my (%out, $key);
    for my $line (split /\n/, $fm) {
        if ($line =~ /^([\w\-]+):\s*(.*?)\s*$/) {
            ($key, my $v) = (lc $1, $2);
            $v =~ s/^\[(.*)\]$/$1/ unless $v =~ /\[\[/;
            $out{$key} = $v eq '' ? [] : [$key eq 'title' ? $v : split /\s*,\s*/, $v];
        }
        elsif (defined $key && $line =~ /^\s*-\s+(.*?)\s*$/) { push @{ $out{$key} }, $1 }
    }
    for my $list (values %out) { s/^["']|["']$//g for @$list }
    return \%out;
}

my (@notes, %note, %scan);
for my $f (@files) {
    my ($rel, $path) = @$f;
    my @st = stat $path;
    my $text = ($st[7] || 0) <= $MAX_SIZE ? read_text($path) : '';
    my ($fm_text, $body) = ('', $text);
    if ($text =~ /\A---[ \t]*\n(.*?)\n---[ \t]*(?:\n|\z)(.*)\z/s) { ($fm_text, $body) = ($1, $2) }
    my $fm = front_matter($fm_text);

    (my $code_free = $body) =~ s/^(```|~~~).*?^\1[^\n]*$/ /gms;
    my $h1 = $code_free =~ /^#[ \t]+(.+?)[ \t]*#*[ \t]*$/m ? plain($1) : '';
    $code_free =~ s/`[^`\n]*`/ /g;

    (my $stem = $rel) =~ s/\.md$//i;
    my $name   = (split m{/}, $stem)[-1];
    my $folder = $rel =~ m{^(.*)/} ? $1 : '';
    my $title  = $fm->{title} && @{ $fm->{title} } ? $fm->{title}[0] : $h1;
    $title = $name if $title !~ /\S/;

    my %tags;
    for my $t (map { split /\s+/ } @{ $fm->{tags} || [] }, @{ $fm->{tag} || [] }) { $t =~ s/^#//; $tags{$t} = 1 if $t =~ /\S/ }
    while ($code_free =~ m{(?:(?<=\s)|^)#([^\s#.,;:!?()\[\]{}'"`<>/\\|][^\s#,;:!?()\[\]{}'"`<>|]*)}gm) {
        (my $t = $1) =~ s{[/\-_.]+$}{};
        next if $t eq '' || $t =~ /^\d/ || length $t > 40;
        next if $t =~ /^[0-9a-fA-F]{3}(?:[0-9a-fA-F]{3}(?:[0-9a-fA-F]{2})?)?$/;   # 색 번호
        $tags{$t} = 1;
    }
    my $words = () = $body =~ /\S+/g;
    my $n = {
        id => $rel, name => $name, title => substr($title, 0, 120), folder => $folder,
        top => $folder eq '' ? '' : (split m{/}, $folder)[0],
        aliases => [@{ $fm->{aliases} || [] }, @{ $fm->{alias} || [] }],
        tags => [sort keys %tags], mtime => \($st[9] || 0), words => \$words, preview => preview($body),
    };
    push @notes, $n;
    $note{$rel} = $n;
    $scan{$rel} = "$fm_text\n$code_free";
}

# 다른 노트를 가리키는 바로가기 파일은 점을 따로 찍지 않고 그 노트의 별명으로 넣는다
for my $l (@links_to_file) {
    my ($rel, $path) = @$l;
    my $to = readlink $path or next;
    $to = norm(($rel =~ m{^(.*)/} ? "$1/" : '') . nfc(Encode::decode('UTF-8', $to)));
    (my $alias = $rel) =~ s/\.md$//i;
    push @{ $note{$to}{aliases} }, $alias if defined $to && $note{$to};
}

# ---------- 링크 잇기 ----------
sub norm {                                            # a/./b/../c -> a/c. 회사 폴더 밖이면 undef
    my @out;
    for my $p (split m{/}, $_[0]) {
        next if $p eq '' || $p eq '.';
        if ($p eq '..') { return undef unless @out; pop @out; next }
        push @out, $p;
    }
    return join '/', @out;
}
my (%by_path, %by_name, %by_alias);
for my $n (@notes) {
    (my $stem = lc $n->{id}) =~ s/\.md$//;
    $by_path{$stem} = $n->{id};
    push @{ $by_name{ (split m{/}, $stem)[-1] } }, $n->{id};
    push @{ $by_alias{ lc $_ } }, $n->{id} for @{ $n->{aliases} };
}
# 이름이 같은 노트가 여럿이면 같은 폴더, 그다음 가까운 폴더의 노트를 고른다
sub closest {
    my ($src, @cand) = @_;
    my @from = split m{/}, $note{$src}{folder};
    my @scored = map {
        my @to = split m{/}, $note{$_}{folder};
        my $common = 0;
        $common++ while $common < @from && $common < @to && $from[$common] eq $to[$common];
        [$note{$_}{folder} eq $note{$src}{folder} ? 0 : 1, -$common, scalar @to, $_];
    } @cand;
    return (sort { $a->[0] <=> $b->[0] || $a->[1] <=> $b->[1] || $a->[2] <=> $b->[2] || $a->[3] cmp $b->[3] } @scored)[0][3];
}
sub resolve {
    my ($src, $target) = @_;
    (my $t = lc $target) =~ s/\.md$//;
    my $rel = norm("$note{$src}{folder}/$t");
    return $by_path{$rel} if defined $rel && $by_path{$rel};
    $t =~ s{^\.?/|/$}{}g;
    return undef if $t eq '';
    return $by_path{$t} if $by_path{$t};
    if ($t =~ m{/}) {
        my @c = map { $by_path{$_} } grep { m{/\Q$t\E$} } keys %by_path;
        return closest($src, @c) if @c;
    }
    my $name = (split m{/}, $t)[-1];
    return closest($src, @{ $by_name{$name} }) if defined $name && $by_name{$name};
    return closest($src, @{ $by_alias{$t} }) if $by_alias{$t};
    return undef;
}

my (%edge, %ghost, %ghost_edge);
for my $n (@notes) {
    my $src = $n->{id};
    my @targets;
    while ($scan{$src} =~ /\[\[([^\]\n]+?)\]\]/g) {
        (my $t = $1) =~ s/\\?\|.*//s;
        $t =~ s/[#^].*//s; $t =~ s/^\s+|\s+$//g;
        push @targets, $t if $t ne '' && $t !~ $FILE_EXT;
    }
    while ($scan{$src} =~ /(?<!!)\[[^\]\n]*\]\(<?([^)\n]+?)>?(?:\s+"[^"]*")?\)/g) {
        (my $t = $1) =~ s/#.*//s;
        next if $t =~ /^[a-z][a-z0-9+.\-]*:/i || $t !~ /\.md$/i;
        $t =~ s/((?:%[0-9a-fA-F]{2})+)/my $x = $1; $x =~ s{%(..)}{chr hex $1}ge; Encode::decode('UTF-8', $x)/ge;
        push @targets, nfc($t);
    }
    for my $t (@targets) {
        my $dst = resolve($src, $t);
        if (defined $dst) { $edge{$src}{$dst} = 1 if $dst ne $src; next }
        next if $src eq 'CLAUDE.md';                  # 규칙 설명에 적힌 [[링크]] 같은 예시는 세지 않는다
        (my $label = (split m{/}, $t)[-1] // '') =~ s/\.md$//i;
        next if $label eq '';
        $ghost{$label} = 1; $ghost_edge{$src}{$label} = 1;
    }
}
my @links;
for my $s (sort keys %edge)       { push @links, { s => $s, t => $_, k => 'note' } for sort keys %{ $edge{$s} } }
my $real = @links;
for my $s (sort keys %ghost_edge) { push @links, { s => $s, t => "?$_", k => 'ghost' } for sort keys %{ $ghost_edge{$s} } }
my %tag_count;
$tag_count{$_}++ for map { @{ $_->{tags} } } @notes;

# ---------- 파일 쓰기 ----------
my $company = -f bytes('office/회사규칙.md') && read_text(bytes('office/회사규칙.md')) =~ /^회사 이름:[ \t]*(\S.*?)[ \t]*$/m ? $1 : '나의 위키';
my $data = json({
    vault => $company, notes => \@notes, links => \@links,
    ghosts => [map { { id => "?$_", name => $_ } } sort keys %ghost],
    tags => [map { { name => $_, count => \$tag_count{$_} } } sort { $tag_count{$b} <=> $tag_count{$a} || $a cmp $b } keys %tag_count],
});

(my $self = $0) =~ s{\\}{/}g;
my $here = $self =~ m{^(.*)/} ? $1 : '.';
my $html = read_text("$here/../templates/synapse-map.html");
my $slot = '/*__MAP_DATA__*/null';
my $at = index $html, $slot;
fail('templates/synapse-map.html is missing or broken. Reinstall the plugin.') if $at < 0;
substr($html, $at, length $slot) = $data;

-d $OUT_DIR or mkdir $OUT_DIR or fail("cannot make $OUT_DIR: $!");
sub save {
    my ($path, $text) = @_;
    my $tmp = "$path.tmp";
    open my $fh, '>:raw', $tmp or fail("cannot write in $OUT_DIR: $!");
    print {$fh} bytes($text);
    close $fh or fail("cannot write in $OUT_DIR: $!");
    rename $tmp, $path or fail("cannot write in $OUT_DIR: $!");
}
save("$OUT_DIR/.gitignore", "# 노트 앞부분이 들어 있어 git 에 올리지 않는다\n*\n");
save(bytes("$OUT_DIR/$OUT_FILE"), $html);

my %linked = map { $_->{s} => 1, $_->{t} => 1 } grep { $_->{k} ne 'ghost' } @links;
printf "ok notes=%d links=%d unlinked=%d tags=%d skipped=%d\n",
    scalar @notes, $real, scalar(grep { !$linked{ $_->{id} } } @notes), scalar(keys %tag_count), $skipped;
