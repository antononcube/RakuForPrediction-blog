#!/usr/bin/env raku
use v6.d;

my %*SUB-MAIN-OPTS = :named-anywhere;

use Math::Factorial;

# What may stand between two digits, as the expression is written. '' glues the
# digits into one number; `e0` makes the number on its left a Num; `!` takes its
# factorial. Each candidate is one choice per gap, so a candidate is just an
# integer: its digits in base @SIGNS.elems say which join goes where.
my constant @SIGNS  = '', 'e0+', 'e0-', 'e0*', 'e0**', 'e0/', '!+', '!-', '!/', '!*';
my constant @IS-NUM = False, True, True, True, True, True, False, False, False, False;
my constant @OPN    = 0,     1,    2,    3,    5,    4,    1,    2,    4,    3;  # + - * / ** as 1 2 3 4 5
my constant B       = @SIGNS.elems;

# The join chosen for each gap, left to right.
sub signs-of(Int $code is copy, Int $gaps) {
    (^$gaps).map({ my $s = $code % B; $code div= B; $s }).List
}

sub text-of(@digits, @signs) {
    (@digits Z~ (|@SIGNS[@signs], '')).join
}

# A Num divided by zero is a Failure, which is undefined, so it must not flow
# on as a value: it throws here, as it did in EVAL.
sub quot($a, $b) {
    my $q = $a / $b;
    $q ~~ Failure ?? $q.exception.throw !! $q
}

# The value the expression has in Raku, worked out without compiling it, in one
# pass: ** binds tightest and groups to the right, * and / come before + and -.
# Nil when a factorial is larger than $max-factorial.
sub value-of(@digits, @signs, Int $max-factorial) {
    my $sum;  my $sumop = 1;           # the + and - level, still open
    my $prod; my $prodop = 3;          # the * and / level, still open
    my @pow;                           # bases waiting for their exponent (** groups to the right)
    my $term;
    my Int $n = @digits[0];
    my int $i = 0;
    for @signs -> int $s {
        $i++;
        if $s == 0 { $n = $n * 10 + @digits[$i]; next }
        if @IS-NUM[$s] { $term = $n.Num }
        else { return Nil if $n > $max-factorial; $term = factorial($n, :cache) }
        $n = @digits[$i];
        my int $op = @OPN[$s];
        if $op == 5 { @pow.push: $term; next }
        if @pow { $term = $_ ** $term for @pow.reverse; @pow = () }
        $prod = !$prod.defined ?? $term !! $prodop == 3 ?? $prod * $term !! quot($prod, $term);
        if $op >= 3 { $prodop = $op; next }
        $sum = !$sum.defined ?? $prod !! $sumop == 1 ?? $sum + $prod !! $sum - $prod;
        $sumop = $op; $prod = Nil;
    }
    $term = $n;
    $term = $_ ** $term for @pow.reverse;
    $prod = !$prod.defined ?? $term !! $prodop == 3 ?? $prod * $term !! quot($prod, $term);
    !$sum.defined ?? $prod !! $sumop == 1 ?? $sum + $prod !! $sum - $prod
}

#| Brute force of arithmetic expressions that yield target result.
sub MAIN(
        Numeric:D $target,                    #= Target numerical result.
        Str:D :$digits = '123456789',         #= Digits to use in the arithmetic expressions (order is preserved).
        UInt:D :s(:$sample-size) = 1_000,     #= How many distinct expressions to check (all of them if this is more).
        Numeric:D :tol(:$tolerance) = 1,      #= Tolerance of found candidates.
        UInt:D :d(:$degree) = 1,              #= Number of cores to use for parallel computations.
        UInt:D :f(:$max-factorial) = 10_000,  #= Skip expressions with a factorial of a larger number.
         ) {

    my @digits = $digits.comb>>.Int;
    my Int $gaps  = @digits.elems - 1;
    my Int $total = B ** $gaps;
    my Int $count = min($sample-size, $total);

    say "Using the digits: {@digits.raku}";

    # A sample without repeats and without a list: i -> (a*i + b) mod total
    # visits every code once when a and total share no factor, so the first
    # $count of them are $count distinct expressions spread over all of them.
    my Int $b = $total.rand.Int;
    my Int $a = ($total div 4 + ($total div 2).rand.Int) max 1;
    $a++ until $a gcd $total == 1;
    my &code = -> Int $i { ($a * $i + $b) % $total };

    say "Checking $count of $total expressions. Six of them:";
    say '    ', text-of(@digits, signs-of(code($count.rand.Int), $gaps)) for ^6;

    my atomicint $done    = 0;
    my atomicint $skipped = 0;
    my atomicint $failed  = 0;
    my atomicint $found   = 0;
    my $tStart = now;

    say "Within $tolerance of $target:";
    # Each worker takes every D-th expression and prints a hit the moment it
    # finds one: nothing is collected, so memory stays the same however many
    # expressions are checked.
    my Int $D = $degree max 1;
    await (^$D).map: -> $w {
        start {
            loop (my Int $i = $w; $i < $count; $i += $D) {
                my $k = ++⚛$done;
                note "  $k checked" if $k %% 1_000_000;

                my @signs = signs-of(code($i), $gaps);
                # (not `try` and `$!`: $! belongs to MAIN, so every worker would share it)
                my $ok = True;
                my $value = do { CATCH { default { $ok = False } }; value-of(@digits, @signs, $max-factorial) };
                if !$ok {
                    $failed⚛++;
                }
                elsif !$value.defined {
                    $skipped⚛++;
                }
                else {
                    my $off = try abs($value - $target);
                    if $off.defined && $off ≤ $tolerance {
                        $found⚛++;
                        say "    {text-of(@digits, @signs)} => $value";
                    }
                }
            }
        }
    };

    my $elapsed = now - $tStart;
    say "Found $found";
    say "Total time: {$elapsed.round(0.01)} s, {($elapsed / $count * 1e6).round(0.1)} µs per expression";
    say "Skipped $skipped with a factorial over $max-factorial" if $skipped;
    say "$failed could not be computed (division by zero and the like)" if $failed;
}
