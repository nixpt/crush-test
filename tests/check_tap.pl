#!/usr/bin/env perl
# Reads the TAP stream of tests/fixtures/tap_tricky.crush on stdin and checks
# that TAP::Parser sees exactly 4 tests: 1 skipped, 1 failed, no parse errors.
use strict;
use warnings;
use TAP::Parser;

my $tap = do { local $/; <STDIN> };
my $parser = TAP::Parser->new({ tap => $tap });
my @tests;
while (my $r = $parser->next) {
    push @tests, $r if $r->is_test;
}
my @errors = $parser->parse_errors;
my @want = (
    [1, 'ok', 'multi line name', ''],
    [2, 'ok', 'issue \#12 regression', ''],
    [3, 'ok', 'skipped name', 'SKIP'],
    [4, 'not ok', 'fails \#3 here', ''],
);
my @fail;
push @fail, "parse errors: @errors" if @errors;
push @fail, "expected 4 tests, got " . scalar(@tests) if @tests != 4;
for my $w (@want) {
    my ($n, $ok, $desc, $dir) = @$w;
    my $t = $tests[$n - 1] or next;
    push @fail, "test $n: expected '$ok', got '" . $t->ok . "'" if $t->ok ne $ok;
    my $got = $t->description;
    $got =~ s/^- //;
    push @fail, "test $n: description '$got' ne '$desc'" if $got ne $desc;
    push @fail, "test $n: directive '" . $t->directive . "' ne '$dir'" if $t->directive ne $dir;
}
push @fail, "skipped count " . scalar($parser->skipped) if scalar($parser->skipped) != 1;
push @fail, "failed count " . scalar($parser->failed) if scalar($parser->failed) != 1;
if (@fail) {
    print "check_tap: FAIL\n", map { "  $_\n" } @fail;
    exit 1;
}
print "check_tap: OK (TAP::Parser: 4 tests, 1 skip, 1 fail, no parse errors)\n";
