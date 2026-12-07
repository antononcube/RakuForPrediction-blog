#!/usr/bin/env raku
use v6.d;

#use experimental :cached;
my %*SUB-MAIN-OPTS = :named-anywhere;

#| Brute force of arithmetic expressions that yield target result.
sub MAIN(
        Numeric:D $target,                #= Target numerical result.
        Str:D :$digits = '123456789',     #= Digits to use in the arithmetic expressions (order is preserved).
        UInt:D :s(:$sample-size) = 1_000, #= Sample of candidates to check.
        Numeric:D :tol(:$tolerance) = 1,  #= Tolerance of found candidates.
        UInt:D :d(:$degree) = 1,          #= Number of cores to use for parallel computations.
         ) {

    use MONKEY-SEE-NO-EVAL;

    sub postfix:<!>(UInt:D $n) {
        [*] 1 .. $n
    }

    my @digits = $digits.comb>>.Int;

    say "Using the digits: {@digits.raku}";

    my @signs = '', 'e0+', 'e0-', 'e0*', 'e0**', 'e0/', '!+', '!-', '!/', '!*';

    my @candidates = (@digits Z @signs.roll(@digits.elems - 1)).flat.Array.push(@digits.tail).join xx $sample-size;

    @candidates = @candidates.unique;

    say "Sample of 6 from { @candidates.elems } candidates:";
    .say for @candidates.pick(6);

    my $batch = ceiling(@candidates.elems / $degree);
    my $tStart = now;

    my %candidateResults = @candidates.race(:$degree, :$batch).map({
        my $res = try $_.EVAL;
        $! ?? ($_ => 0) !! ($_ => $res)
    });

    my $tEnd = now;

    say "Total time: { $tEnd - $tStart }, per EVAL: { ($tEnd - $tStart) / (@candidates.elems / $degree) }";

    say "Sample result :";
    .say for %candidateResults.Array.pick(6);

    say "Close to $target :";
    .say for |%candidateResults.grep({ abs($_.value - $target) ≤ $tolerance });
}