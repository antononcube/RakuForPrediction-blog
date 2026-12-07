# 2027 Is Prime Year

Anton Antonov  
[RakuForPrediction at WordPress](https://rakuforprediction.wordpress.com)  
November-December 2026

---

## Introduction

This document ([notebook](https://github.com/antononcube/RakuForPrediction-blog/blob/main/Notebooks/Jupyter/2027-is-prime-year.ipynb)) discusses number theory properties and relationships of the integer 2027.

**2027 is a prime number.** It is also a safe prime, a strong prime, a twin prime, and a prime-indexed prime. In addition, 2 is one of its primitive roots.

This combination makes 2027 fairly notable. Among four-digit primes, it is relatively rare for a number to be both a twin prime and a safe prime while also having a small primitive root (namely 2).

Interesting visualizations can be created that highlight various properties of the number. Simple arithmetic expressions that evaluate to 2027 are given at the end of the document.

The computations in this document are done with the Raku package ["Math::NumberTheory"](https://raku.land/zef:antononcube/Math::NumberTheory), [AAp1]; the graphics plots are made with ["JavaScript::D3"](https://raku.land/zef:antononcube/JavaScript::D3), [AAp3], or ["Graph](https://raku.land/zef:antononcube/Graph), [AAp4].

---

## Setup

Load packages:

```raku
use Math::NumberTheory;
use Math::NumberTheory::Utilities;
use Math::Matrix;

use Data::Translators;
use Data::Reshapers;
use Data::TypeSystem;

use Graph;
use Graph::Classes;
use JavaScript::D3;
use Graphviz::DOT::Chessboard;
```
```
# (Any)
```

---

## 2027 Is a Notable Prime

First, 2027 is obviously prime — it can be represented as `2 * 1013 + 1` (and `1013` is prime, as discussed [here](https://raku-advent.blog/2025/12/22/day-22-numerically-2026-is-unremarkable-yet-happy/), [AA3]):

```raku
is-prime(2027)
```
```
# True
```


`2027` is also a [Gaussian prime](https://en.wikipedia.org/wiki/Gaussian_integer#Gaussian_primes) (but the integer `1013` is not):

```raku
[2027, 1013] ==> is-prime(:gaussian-integers)
```
```
# (True False)
```


A [**safe prime**](https://en.wikipedia.org/wiki/Safe_and_Sophie_Germain_primes) $p$ is a number which can be represented as $p = 2 q + 1$, where $q$ is also a prime -- those $q$'s are called **Sophie Germain primes**.  

As shown above `2027` is a safe prime.

Moreover, `2027` is a prime-indexed prime -- $2027$ is the $307$-th prime, and the index $307$ is also prime:

```raku
(&prime, &is-prime)».(307)
```
```
# (2027 True)
```

Not many 4-digit prime numbers have all these properties:

```raku
my @notable-primes = 
(168 ..^ 1230).grep({
    my $p = prime($_);
    is-prime($p) &&           # Prime number
    is-prime($p + 2) &&       # Twin prime
    is-prime(($p - 1) / 2) && # Safe prime
    (prime($_ - 1) + prime($_ + 1)) / 2 < $p # Strong prime
})».&prime();

say (:@notable-primes);
say "4-digit primes count: {1230 - 168}, notable primes count: {@notable-primes.elems}, fraction: {@notable-primes.elems / (1230 - 168)}"
```
```
# notable-primes => [1019 1319 1487 1619 2027 2999 3119 3167 3467 4127 4259 4547 4787 4799 5099 5639 5879 6659 6779 6827 7559 8819]
# 4-digit primes count: 1062, notable primes count: 22, fraction: 0.020716
```

Being prime means the multiplicative group modulo `2027` has primitive roots. A primitive root exists for an integer $n$ if and only if $n$ is $1$, $2$, $4$, $p^k$, or $2 p^k$, where $p$ is an odd prime and $k > 0$.

Let us compare the properties of $2027$ with those of the [feature-rich 2025](https://rakuforprediction.wordpress.com/2025/01/03/numeric-properties-of-2025/) 
and the just [happy 2026](https://raku-advent.blog/2025/12/22/day-22-numerically-2026-is-unremarkable-yet-happy/).
(In the next section.)

---

## Comparison with 2025 and 2026

Here is a side-by-side comparison of key number theory properties for `2025`, `2026`, and `2027`.

| Property                  | 2025                                      | 2026                                      | 2027       |
|---------------------------|-------------------------------------------|-------------------------------------------|------------|
| **Prime or Composite**    | Composite                                | Composite                                | Prime |
| **Prime Factorization**   | 3⁴ × 5² (81 × 25)                        | 2 × 1013                                 | 2 * 1013 + 1 (safe prime) |
| **Number of Divisors**    | 15 (highly composite for its size)       | 4 (1, 2, 1013, 2026)                     | 2 (1, 2027) |
| **Perfect Square**        | Yes (45² = 2025)                         | No                                       | No |
| **Sum of Cubes**          | Yes (1³ + 2³ + ... + 9³ = (1 + ... + 9)² = 2025)          | No                      | No |
| **Happy Number**          | No (process leads to cycle including 4)  | Yes (repeated squared digit sums reach 1) | No |
| **Harshad Number**        | Yes (divisible by 9)                      | No (not divisible by 10)                 | No (not divisible by 11) |
| **Primitive Roots**       | No                                       | Yes                                      | Yes |
| **Other Notable Traits**  | - (20 + 25)² = 2025<br>- Sum of first 45 odd numbers<br>- Deficient number<br>- Many pattern-based representations | - Even number<br>- Deficient number<br>- Few special patterns | - Prime indexed<br> - Safe<br> - Strong<br> - Twin prime |
| **Overall "Interest" Level** | Highly interesting -- for squares, cubes, and patterns | Relatively uninteresting -- basic semiprime with no standout properties | 👆Reinforces blog's angle. |

To summarize:

- **2025** stands out as a mathematically rich number, often highlighted in puzzles and articles for its perfect square status and connections to sums of cubes and odd numbers.  
- **2026** has fewer flashy properties -- it's a straightforward even semiprime -- but it qualifies as a *happy number* and it has a primitive root.
- **2027**, in contrast, is prime, with lots of properties that make it a *notable prime*. 

Here is a computationally generated comparison table of most of the properties found in the table above:

```raku, results=asis
my &divisors-count = { divisors($_).elems };
my &is-twin-prime = { is-prime($_) && is-prime($_ + 2) };
<is-prime is-composite divisors-count prime-omega euler-phi is-square-free is-happy-number is-harshad-number is-deficient-number primitive-root is-twin-prime>.map({ %(sub => $_, '2025' => ::("&$_")(2025), '2026' => ::("&$_")(2026), '2027' => ::("&$_")(2027) ) })
==> to-html(field-names => ['sub', '2025', '2026', '2027'], align => 'left')
```
<table border="1"><thead><tr><th>sub</th><th>2025</th><th>2026</th><th>2027</th></tr></thead><tbody><tr><td align=left>is-prime</td><td align=left>False</td><td align=left>False</td><td align=left>True</td></tr><tr><td align=left>is-composite</td><td align=left>True</td><td align=left>True</td><td align=left>False</td></tr><tr><td align=left>divisors-count</td><td align=left>15</td><td align=left>4</td><td align=left>2</td></tr><tr><td align=left>prime-omega</td><td align=left>6</td><td align=left>2</td><td align=left>1</td></tr><tr><td align=left>euler-phi</td><td align=left>1080</td><td align=left>1012</td><td align=left>2026</td></tr><tr><td align=left>is-square-free</td><td align=left>False</td><td align=left>True</td><td align=left>True</td></tr><tr><td align=left>is-happy-number</td><td align=left>False</td><td align=left>True</td><td align=left>False</td></tr><tr><td align=left>is-harshad-number</td><td align=left>True</td><td align=left>False</td><td align=left>False</td></tr><tr><td align=left>is-deficient-number</td><td align=left>True</td><td align=left>True</td><td align=left>True</td></tr><tr><td align=left>primitive-root</td><td align=left>(Any)</td><td align=left>3</td><td align=left>2</td></tr><tr><td align=left>is-twin-prime</td><td align=left>False</td><td align=left>False</td><td align=left>True</td></tr></tbody></table>


---

## Expansions


### Phi Number System

Digits of 2027 represented in the [Phi number system](https://mathworld.wolfram.com/PhiNumberSystem.html):

```raku
my @res = phi-number-system(2027)
```
```
# [15 13 10 6 0 -6 -11 -16]
```

Verification:

```raku
@res.map({ ϕ ** $_ }).sum.round(10e-11);
```
```
# 2027
```

An interesting "upgrade" of the Phi-number-system representation is to use the determinant of a `7x7` matrix of Phi-powers:

```raku, results=asis
my $mat = [[0, 3, -3, 1, 1, -3, 0], [-1, -1, 0, 1, -3, 3, 1], [-2, -2, 0, -1, 1, 1, 3], 
[-3, -1, 1, 4, 0, 1, -1], [-3, -2, 0, -1, 1, 3, -2], [-2, 2, 1, -2, 2, 1, -3], [2, 1, -2, -1, -1, -3, -5]];

$mat.deepmap({ "ϕ<sup>{$_}</sup>" })».Array.Array 
==> to-dataset()
==> rename-columns(map => (^$mat.elems).map({ $_ => $_ + 1 }).Hash».Str )
==> to-html(field-names => (1 ... $mat.elems)».Str, :!escape)
```
<table border="1"><thead><tr><th>1</th><th>2</th><th>3</th><th>4</th><th>5</th><th>6</th><th>7</th></tr></thead><tbody><tr><td>ϕ<sup>0</sup></td><td>ϕ<sup>3</sup></td><td>ϕ<sup>-3</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-3</sup></td><td>ϕ<sup>0</sup></td></tr><tr><td>ϕ<sup>-1</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>0</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-3</sup></td><td>ϕ<sup>3</sup></td><td>ϕ<sup>1</sup></td></tr><tr><td>ϕ<sup>-2</sup></td><td>ϕ<sup>-2</sup></td><td>ϕ<sup>0</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>3</sup></td></tr><tr><td>ϕ<sup>-3</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>4</sup></td><td>ϕ<sup>0</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-1</sup></td></tr><tr><td>ϕ<sup>-3</sup></td><td>ϕ<sup>-2</sup></td><td>ϕ<sup>0</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>3</sup></td><td>ϕ<sup>-2</sup></td></tr><tr><td>ϕ<sup>-2</sup></td><td>ϕ<sup>2</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-2</sup></td><td>ϕ<sup>2</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-3</sup></td></tr><tr><td>ϕ<sup>2</sup></td><td>ϕ<sup>1</sup></td><td>ϕ<sup>-2</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>-1</sup></td><td>ϕ<sup>-3</sup></td><td>ϕ<sup>-5</sup></td></tr></tbody></table>


```raku
my $mat2 = $mat.deepmap({ $golden-ratio ** $_ });
my $m = Math::Matrix.new($mat2);
$m.det.Rat
```
```
# 2027.000627
```


### Other expansions

[Zeckendorf expansion](https://en.wikipedia.org/wiki/Zeckendorf%27s_theorem) (using Fibonacci numbers):

```raku
my @res = number-expansion(2027, 'Zeckendorf')
```
```
# [1 0 0 1 0 0 0 0 1 0 1 0 1 0 0 1]
```

Derive the number from its expansion:

```raku
from-number-expansion(@res, 'Zeckendorf')
```
```
# 2027
```

Explicit reconstruction with `fibonacci`:

```raku
fibonacci((2...(@res.elems+1))) <<*>> @res.reverse
==> sum()
```
```
# 2027
```

----

## Triangular Numbers

There is a theorem by Gauss stating that any integer can be represented as a sum of at most three triangular numbers. Instead of programming such an integer decomposition representation in Raku, we can simply use [Wolfram|Alpha](https://www.wolframalpha.com), [AA1, AA3], or [`wolframscript`](https://www.wolfram.com/wolframscript/) to find an "interesting" solution:

```shell
wolframscript -code 'FindInstance[{2027 == PolygonalNumber[i] + PolygonalNumber[j] + PolygonalNumber[k], i > 10, j > 10, k > 10}, {i, j, k}, Integers]'
```
```
# {{i -> 13, j -> 43, k -> 44}}
```


Here, we verify the result using Raku:

```raku
say "Triangular numbers : ", <13 43 44>.&polygonal-number(:3sides);
say "Sum : ", <13 43 44>.&polygonal-number(:3sides).sum;
```
```
# Triangular numbers : (91 946 990)
# Sum : 2027
```


---

## Chord Diagrams

Here is the number of primitive roots of the [multiplication group modulo](https://mathworld.wolfram.com/ModuloMultiplicationGroup.html) 2027:

```raku
primitive-root-list(2027).elems
```
```
# 1012
```

Here are chord plots [AA2, AAp1, AAp2, AAv1] corresponding to a few selected primitive roots:

```raku, eval=FALSE
#% js
my $n = 2027;
<2 312 338 1015 1354 1161>.map( -> $p {
    my &f = -> $x { power-mod($p, $x, $n) => power-mod($p, $x + 1, $n) };
    
    my @segments = circular-chords-tracing($n, with => &f, :d);
    
    @segments .= map({ $_<group> = $_<group>.Str; $_ });
    
    js-d3-list-line-plot(
        @segments,
        stroke-width => 0.1,
        background => '#1F1F1F',
        :300width, :300height,
        :!axes,
        :!legends,
        :10margins,
        color-scheme => 'Ivory',
        #:$title-color, title => $p
        )
}).join("\n")
```

![](./Diagrams/2027-is-prime-year/04-chord-trail-plots.png)

---

## Zeckendorf representations matrix

Let us use [Zeckendorf's representation](https://en.wikipedia.org/wiki/Zeckendorf%27s_theorem) of the integers from 1 to to 2027 and make a corresponding matrix plot.

```raku
my @ns = 1 .. 2027;
my @repr01 = @ns.map({ number-expansion($_, 'Zeckendorf') });
my @fibs = fibonacci((2...(@repr01».elems.max+1)));
my @repr = @repr01.map({ ($_.reverse Z @fibs.head($_.elems)).grep(*.head)».tail });
my @edges = @repr.map({ $_.sum.Str X=> $_».Str.Array }).flat;
say deduce-type(@repr);
say deduce-type(@fibs);
```
```
# Vector((Any), 2027)
# Vector(Atom((Int)), 16)
```


```raku, eval=FALSE
#% js
my @mat = @repr01.map({ [|(0 xx (@fibs.elems - $_.elems)), |$_] });
say dimensions(@mat);
js-d3-matrix-plot(@mat.&transpose, width => 1200, height => 350, :!grid-lines, :!tooltip, color-palette => 'Reds')
```

![](./Diagrams/2027-is-prime-year/05-Zeckendorf-representation-matrix.png)

**Remark:** The plot above manifests a (common) optical illusion -- see the ["café wall illusion"](https://www.illusionsindex.org/i/cafe-wall-illusion).

----

## Known sequence membership

The number `2027` appears in [702 results of the search "2027"](https://oeis.org/search?q=2027&fmt=data) in [«The On-line Encyclopedia of Integer Sequences»](https://oeis.org/). Here is the first result (from 2026-11-25): [A235395](https://oeis.org/A235395), "
Primes whose decimal representation is a valid number in base 9 and interpreted as such is again a prime." Below, we display the prime numbers in A235395 in red, the prime numbers in green, anything else in white using Ulam's spiral:

```raku, results=asis
my $n = 13;
my @base9-primes = (1 .. $n²).grep({ is-prime($_) && is-prime($_.base(9).Int) });
my @other-primes = (1 .. $n²).grep({ is-prime($_) && !is-prime($_.base(9).Int) });
spiral-lattice($n, :dataset)
==> to-html(field-names => (^$n)».Str)
==> html-table-highlight(highlight => @base9-primes, color => 'Red', font-weight => 'bold')
==> html-table-highlight(highlight => @other-primes, color => 'Green', font-weight => 'bold')
==> html-table-highlight(highlight => (1 .. $n²), color => 'DarkGray')
```
<table border="1"><thead><tr><th>0</th><th>1</th><th>2</th><th>3</th><th>4</th><th>5</th><th>6</th><th>7</th><th>8</th><th>9</th><th>10</th><th>11</th><th>12</th></tr></thead><tbody><tr><td><span style="color: DarkGray; font-weight:normal">145</span></td><td><span style="color: DarkGray; font-weight:normal">144</span></td><td><span style="color: DarkGray; font-weight:normal">143</span></td><td><span style="color: DarkGray; font-weight:normal">142</span></td><td><span style="color: DarkGray; font-weight:normal">141</span></td><td><span style="color: DarkGray; font-weight:normal">140</span></td><td><span style="color: Green; font-weight:bold">139</span></td><td><span style="color: DarkGray; font-weight:normal">138</span></td><td><span style="color: Green; font-weight:bold">137</span></td><td><span style="color: DarkGray; font-weight:normal">136</span></td><td><span style="color: DarkGray; font-weight:normal">135</span></td><td><span style="color: DarkGray; font-weight:normal">134</span></td><td><span style="color: DarkGray; font-weight:normal">133</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">146</span></td><td><span style="color: Green; font-weight:bold">101</span></td><td><span style="color: DarkGray; font-weight:normal">100</span></td><td><span style="color: DarkGray; font-weight:normal">99</span></td><td><span style="color: DarkGray; font-weight:normal">98</span></td><td><span style="color: Green; font-weight:bold">97</span></td><td><span style="color: DarkGray; font-weight:normal">96</span></td><td><span style="color: DarkGray; font-weight:normal">95</span></td><td><span style="color: DarkGray; font-weight:normal">94</span></td><td><span style="color: DarkGray; font-weight:normal">93</span></td><td><span style="color: DarkGray; font-weight:normal">92</span></td><td><span style="color: DarkGray; font-weight:normal">91</span></td><td><span style="color: DarkGray; font-weight:normal">132</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">147</span></td><td><span style="color: DarkGray; font-weight:normal">102</span></td><td><span style="color: DarkGray; font-weight:normal">65</span></td><td><span style="color: DarkGray; font-weight:normal">64</span></td><td><span style="color: DarkGray; font-weight:normal">63</span></td><td><span style="color: DarkGray; font-weight:normal">62</span></td><td><span style="color: Red; font-weight:bold">61</span></td><td><span style="color: DarkGray; font-weight:normal">60</span></td><td><span style="color: Green; font-weight:bold">59</span></td><td><span style="color: DarkGray; font-weight:normal">58</span></td><td><span style="color: DarkGray; font-weight:normal">57</span></td><td><span style="color: DarkGray; font-weight:normal">90</span></td><td><span style="color: Green; font-weight:bold">131</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">148</span></td><td><span style="color: Green; font-weight:bold">103</span></td><td><span style="color: DarkGray; font-weight:normal">66</span></td><td><span style="color: Red; font-weight:bold">37</span></td><td><span style="color: DarkGray; font-weight:normal">36</span></td><td><span style="color: DarkGray; font-weight:normal">35</span></td><td><span style="color: DarkGray; font-weight:normal">34</span></td><td><span style="color: DarkGray; font-weight:normal">33</span></td><td><span style="color: DarkGray; font-weight:normal">32</span></td><td><span style="color: Green; font-weight:bold">31</span></td><td><span style="color: DarkGray; font-weight:normal">56</span></td><td><span style="color: Green; font-weight:bold">89</span></td><td><span style="color: DarkGray; font-weight:normal">130</span></td></tr><tr><td><span style="color: Green; font-weight:bold">149</span></td><td><span style="color: DarkGray; font-weight:normal">104</span></td><td><span style="color: Green; font-weight:bold">67</span></td><td><span style="color: DarkGray; font-weight:normal">38</span></td><td><span style="color: Green; font-weight:bold">17</span></td><td><span style="color: DarkGray; font-weight:normal">16</span></td><td><span style="color: DarkGray; font-weight:normal">15</span></td><td><span style="color: DarkGray; font-weight:normal">14</span></td><td><span style="color: Green; font-weight:bold">13</span></td><td><span style="color: DarkGray; font-weight:normal">30</span></td><td><span style="color: DarkGray; font-weight:normal">55</span></td><td><span style="color: DarkGray; font-weight:normal">88</span></td><td><span style="color: DarkGray; font-weight:normal">129</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">150</span></td><td><span style="color: DarkGray; font-weight:normal">105</span></td><td><span style="color: DarkGray; font-weight:normal">68</span></td><td><span style="color: DarkGray; font-weight:normal">39</span></td><td><span style="color: DarkGray; font-weight:normal">18</span></td><td><span style="color: Red; font-weight:bold">5</span></td><td><span style="color: DarkGray; font-weight:normal">4</span></td><td><span style="color: Red; font-weight:bold">3</span></td><td><span style="color: DarkGray; font-weight:normal">12</span></td><td><span style="color: Green; font-weight:bold">29</span></td><td><span style="color: DarkGray; font-weight:normal">54</span></td><td><span style="color: DarkGray; font-weight:normal">87</span></td><td><span style="color: DarkGray; font-weight:normal">128</span></td></tr><tr><td><span style="color: Green; font-weight:bold">151</span></td><td><span style="color: DarkGray; font-weight:normal">106</span></td><td><span style="color: DarkGray; font-weight:normal">69</span></td><td><span style="color: DarkGray; font-weight:normal">40</span></td><td><span style="color: Green; font-weight:bold">19</span></td><td><span style="color: DarkGray; font-weight:normal">6</span></td><td><span style="color: DarkGray; font-weight:normal">1</span></td><td><span style="color: Red; font-weight:bold">2</span></td><td><span style="color: Green; font-weight:bold">11</span></td><td><span style="color: DarkGray; font-weight:normal">28</span></td><td><span style="color: Green; font-weight:bold">53</span></td><td><span style="color: DarkGray; font-weight:normal">86</span></td><td><span style="color: Red; font-weight:bold">127</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">152</span></td><td><span style="color: Green; font-weight:bold">107</span></td><td><span style="color: DarkGray; font-weight:normal">70</span></td><td><span style="color: Green; font-weight:bold">41</span></td><td><span style="color: DarkGray; font-weight:normal">20</span></td><td><span style="color: Red; font-weight:bold">7</span></td><td><span style="color: DarkGray; font-weight:normal">8</span></td><td><span style="color: DarkGray; font-weight:normal">9</span></td><td><span style="color: DarkGray; font-weight:normal">10</span></td><td><span style="color: DarkGray; font-weight:normal">27</span></td><td><span style="color: DarkGray; font-weight:normal">52</span></td><td><span style="color: DarkGray; font-weight:normal">85</span></td><td><span style="color: DarkGray; font-weight:normal">126</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">153</span></td><td><span style="color: DarkGray; font-weight:normal">108</span></td><td><span style="color: Green; font-weight:bold">71</span></td><td><span style="color: DarkGray; font-weight:normal">42</span></td><td><span style="color: DarkGray; font-weight:normal">21</span></td><td><span style="color: DarkGray; font-weight:normal">22</span></td><td><span style="color: Green; font-weight:bold">23</span></td><td><span style="color: DarkGray; font-weight:normal">24</span></td><td><span style="color: DarkGray; font-weight:normal">25</span></td><td><span style="color: DarkGray; font-weight:normal">26</span></td><td><span style="color: DarkGray; font-weight:normal">51</span></td><td><span style="color: DarkGray; font-weight:normal">84</span></td><td><span style="color: DarkGray; font-weight:normal">125</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">154</span></td><td><span style="color: Red; font-weight:bold">109</span></td><td><span style="color: DarkGray; font-weight:normal">72</span></td><td><span style="color: Red; font-weight:bold">43</span></td><td><span style="color: DarkGray; font-weight:normal">44</span></td><td><span style="color: DarkGray; font-weight:normal">45</span></td><td><span style="color: DarkGray; font-weight:normal">46</span></td><td><span style="color: Green; font-weight:bold">47</span></td><td><span style="color: DarkGray; font-weight:normal">48</span></td><td><span style="color: DarkGray; font-weight:normal">49</span></td><td><span style="color: DarkGray; font-weight:normal">50</span></td><td><span style="color: Green; font-weight:bold">83</span></td><td><span style="color: DarkGray; font-weight:normal">124</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">155</span></td><td><span style="color: DarkGray; font-weight:normal">110</span></td><td><span style="color: Green; font-weight:bold">73</span></td><td><span style="color: DarkGray; font-weight:normal">74</span></td><td><span style="color: DarkGray; font-weight:normal">75</span></td><td><span style="color: DarkGray; font-weight:normal">76</span></td><td><span style="color: DarkGray; font-weight:normal">77</span></td><td><span style="color: DarkGray; font-weight:normal">78</span></td><td><span style="color: Green; font-weight:bold">79</span></td><td><span style="color: DarkGray; font-weight:normal">80</span></td><td><span style="color: DarkGray; font-weight:normal">81</span></td><td><span style="color: DarkGray; font-weight:normal">82</span></td><td><span style="color: DarkGray; font-weight:normal">123</span></td></tr><tr><td><span style="color: DarkGray; font-weight:normal">156</span></td><td><span style="color: DarkGray; font-weight:normal">111</span></td><td><span style="color: DarkGray; font-weight:normal">112</span></td><td><span style="color: Green; font-weight:bold">113</span></td><td><span style="color: DarkGray; font-weight:normal">114</span></td><td><span style="color: DarkGray; font-weight:normal">115</span></td><td><span style="color: DarkGray; font-weight:normal">116</span></td><td><span style="color: DarkGray; font-weight:normal">117</span></td><td><span style="color: DarkGray; font-weight:normal">118</span></td><td><span style="color: DarkGray; font-weight:normal">119</span></td><td><span style="color: DarkGray; font-weight:normal">120</span></td><td><span style="color: DarkGray; font-weight:normal">121</span></td><td><span style="color: DarkGray; font-weight:normal">122</span></td></tr><tr><td><span style="color: Green; font-weight:bold">157</span></td><td><span style="color: DarkGray; font-weight:normal">158</span></td><td><span style="color: DarkGray; font-weight:normal">159</span></td><td><span style="color: DarkGray; font-weight:normal">160</span></td><td><span style="color: DarkGray; font-weight:normal">161</span></td><td><span style="color: DarkGray; font-weight:normal">162</span></td><td><span style="color: Green; font-weight:bold">163</span></td><td><span style="color: DarkGray; font-weight:normal">164</span></td><td><span style="color: DarkGray; font-weight:normal">165</span></td><td><span style="color: DarkGray; font-weight:normal">166</span></td><td><span style="color: Green; font-weight:bold">167</span></td><td><span style="color: DarkGray; font-weight:normal">168</span></td><td><span style="color: DarkGray; font-weight:normal">169</span></td></tr></tbody></table>


Here is a visualization of the same groups of numbers for a larger span of integers -- 2027 is marked with the brightest square:

```raku, eval=FALSE
#% js
my @mat = spiral-lattice(91).deepmap({ 
    given $_ {
        when 2027 { 12 }
        when is-prime($_) && is-prime($_.base(9).Int) { 8 }
        when is-prime($_) { 4 }
        default { 0 }
    }
 });

js-d3-matrix-plot(@mat, width => 500, height => 500, :!grid-lines, :!tooltip, color-palette => 'Magma')
```

![](./Diagrams/2027-is-prime-year/06-Ulam-spiral-table.png)

---

## Little suns graphs

This section builds a squaring power graph modulo the safe prime 2027 (2 × 1013 + 1), connecting each number `x` to `x ** 2 mod 2027`. Because 2027 is a safe prime, the graph has disconnected components called "little suns" -- directed cycles with single-node "rays" pointing into each cycle vertex. For `n = 2027`, are obtained `11` identical little suns (each a `92`-node cycle with `92` rays), plus two trivial components that always appear: an isolated self-loop at `0`, and a self-loop at `1` with a single ray from `2026 (-1)`. For more theoretical details see ["Sophie Germain little suns"](https://dml.cz/handle/10338.dmlcz/129574), [MK1].

Make the graph (using the package ["Graph"](https://raku.land/zef:antononcube/Graph), [AAp4]):

```raku
my $n = 2027;
my @edges = |(0 .. $n - 1).map({ [$_,  ($_ ** 2) % $n] })».Str;
my $g = Graph.new(@edges):directed
```
```
# Graph(vertexes => 2027, edges => 2027, directed => True)
```

Alternatively, make the graph using `Graph::Relation` class (which takes longer to compute because of the inherent quadratic computation complexity for deriving the relations):

```raku
my $g2 = Graph::Relation.new({$^a == ($^b ** 2 mod $n) }, (0 ... $n-1))
```
```
# Graph(vertexes => 2027, edges => 2027, directed => True)
```

Plot the graph (using the [Graphviz engine _neato_](https://graphviz.org/docs/layouts/neato/)):

```raku, eval=FALSE
$g.dot(
    engine => 'neato', 
    graph-size => 12, 
    vertex-shape => 'circle', vertex-height => 0.3, vertex-width => 0.3,
    :5vertex-font-size,
    arrowsize => 0.2,
    edge-color => 'Ivory',
    edge-width => 6,
    splines => 'line',
    graph-size => 8,
):svg
```

![](./Diagrams/2027-is-prime-year/08-little-suns-graph.png)

Here is a plot of one of the "little suns":

```raku, eval=FALSE
#%  js
my $sun = $g.subgraph($g.weakly-connected-components.head);
$sun.edges ==> 
js-d3-graph-plot(
    title => "Little sun component with {$sun.vertex-count} vertices",
    title-color => 'Gray',
    background => 'none',
    :500width,
    :500height,
    vertex-label-color => 'none',
    vertex-size => 4,
    vertex-color => 'SteelBlue',
    force => {charge => {strength => -30}, collision => {radius => 2, iterations => 1}, link => {distance => 1}}
)
```

![](./Diagrams/2027-is-prime-year/09-little-suns-largest-component-graph.png)

----

## Ways to compute 2027

Here are a few ways to compute 2027:

```raku
sub postfix:<!>(UInt:D $n) { [*] 1..$n }

[ 
    1 * 2! * 3 / 4! * 5! * 67 + 8 + 9,
    12 * 3! * 4! + 5 * 6 * 7 + 89,
    1**2**3 /4 * 5! * 67 + 8 + 9,
    1 * 2! * 3 / 4! * 5! * 67 + 8 + 9,
    1 + 2**3! + 45*6*7 + 8 * 9,
    1 + 2 * (3 - 4 + 5! * 67 / 8 + 9),
    -1 + 2 * (3! * 45 + 6! + 7 + 8 + 9),
    98 + 76 +5 + 43 ** 2-1,
    98 * 7 + 6! + 5**4 - 3! + 2! * 1,
    2 ** 11 - 21,
    2 + 9**3 + 6**4 
]
```
```
# [2027 2027 2027 2027 2027 2027 2027 2027 2027 2027 2027]
```

**Remark:** See the brute force search script [here](https://github.com/antononcube/RakuForPrediction-blog/blob/main/Raku/Brute-force-expressions-search-by-result-value.raku).

**Remark:** The brute force search results would have been "impossible" to find without [Raku++](https://raku.online), [AS1]. The results above were obtained with ≈3 hours Raku++ computations on a ≈4 year old laptop. Currently, Raku++ is ≈15 times faster than Rakudo and ≈6.5 times faster than [Mutsu](https://tokuhirom.github.io/mutsu/index.html?lang=en). 

Here is a continued fraction based representation:

```raku
from-continued-fraction((45, ([45, 90] xx 120)).flat)
andthen $_ ** 2
andthen .Rat
```
```
# 2027
```

---

## Additional Comments

This section has a few additional (leftover) comments.

- This is the third Raku blog post with numeric properties of the new year; here are the other two:

    - ["Numeric properties of 2025"](https://rakuforprediction.wordpress.com/2025/01/03/numeric-properties-of-2025/), [AA1]
    - ["Day 22 – Numerically 2026 Is Unremarkable Yet Happy"](https://raku-advent.blog/2025/12/22/day-22-numerically-2026-is-unremarkable-yet-happy/), [AA3]

- One of my goals is to make Raku ***extremely good*** for researching Number theory phenomena. So, here are a the most significant [enhancements of "Math::NumberTheory"](https://github.com/antononcube/Raku-Math-NumberTheory/blob/main/Changes) in 2026:
    - Continued fractions
    - Number expansions and representations
    - Extended GCD, Frobenius solve and number
    - Powers representations

- There is a dedicated [Raku AI-agent skill](https://github.com/antononcube/Raku-Agent-Skills/tree/main/skills/raku-number-theory-computations) for using "Math::NumberTheory", [AAr1, AA4].

"Math::NumberTheory" provides a Command Line Interface (CLI) script -- here is an example for representing 2027 as a sum of three cubes:

```shell
number-theory powers representations 2027 3 3
```
```
# (3 10 10)
```


---

## References

### Articles, blog posts

[AS1] Andrew Shitov, ["Day 6 — Raku beyond Roast: what is enough?"](https://raku-advent.blog/2026/12/06/day-6-raku-beyond-roast-what-is-enough/),
(2026), 
[Raku Advent Calendar at WordPress](https://raku-advent.blog). 

[AA1] Anton Antonov, 
["Numeric properties of 2025"](https://rakuforprediction.wordpress.com/2025/01/03/numeric-properties-of-2025/), 
(2025), 
[RakuForPrediction at WordPress](https://mathematicaforprediction.wordpress.com/). 

[AA3] Anton Antonov, 
["Primitive roots generation trails"](https://mathematicaforprediction.wordpress.com/2025/04/08/primitive-roots-generation-trails/), 
(2025), 
[MathematicaForPrediction at WordPress](https://mathematicaforprediction.wordpress.com/). 

[AA3] Anton Antonov, 
["Day 22 – Numerically 2026 Is Unremarkable Yet Happy"](https://raku-advent.blog/2025/12/22/day-22-numerically-2026-is-unremarkable-yet-happy/), 
(2025), 
[Raku Advent Calendar at WordPress](https://raku-advent.blog). 

[AA4] Anton Antonov, 
["Day 4 – Raku AI-agent Skills"](https://raku-advent.blog/2026/12/04/day-4-raku-ai-agent-skills/), 
(2026), 
[Raku Advent Calendar at WordPress](https://raku-advent.blog). 

[MK1] Michal Křížek, Lawrence Somer,
["Sophie Germain little suns"](https://dml.cz/handle/10338.dmlcz/129574). (English). Mathematica Slovaca, vol. 54 (2004), issue 5, pp. 433-442.

### Notebooks

[AAn1] Anton Antonov, 
["Primitive roots generation trails"](https://community.wolfram.com/groups/-/m/t/3442027), 
(2025), 
[Wolfram Community](https://community.wolfram.com).
STAFFPICKS, April 9, 2025​.

[AAn2] Anton Antonov,
["Numerically 2026 is unremarkable yet happy: semiprime with primitive roots"](https://community.wolfram.com/groups/-/m/t/3594686), (2025)
[Wolfram Community](https://community.wolfram.com).
STAFFPICKS, December 22, 2025​.


[EPn1] Ed Pegg, [“Happy 2025 =1³+2³+3³+4³+5³+6³+7³+8³+9³!”](https://community.wolfram.com/groups/-/m/t/3347182), [​Wolfram Community](https://community.wolfram.com), STAFFPICKS, December 30, 2024​.

### Packages, paclets

[AAp1] Anton Antonov,
[Math::NumberTheory, Raku package](https://github.com/antononcube/Raku-Math-NumberTheory),
(2025),
[GitHub/antononcube](https://github.com/antononcube).

[AAp2] Anton Antonov,
[NumberTheoryUtilities, Wolfram Language paclet](https://resources.wolframcloud.com/PacletRepository/resources/AntonAntonov/NumberTheoryUtilities/),
(2025),
[Wolfram Language Paclet Repository](https://resources.wolframcloud.com/PacletRepository).

[AAp3] Anton Antonov,
[JavaScript::D3, Raku package](https://github.com/antononcube/Raku-JavaScript-D3),
(2021-2025),
[GitHub/antononcube](https://github.com/antononcube).

[AAp4] Anton Antonov,
[Graph, Raku package](https://github.com/antononcube/Raku-Graph),
(2024-2025),
[GitHub/antononcube](https://github.com/antononcube).

### Videos

[AAv1] Anton Antonov,
[Number theory neat examples in Raku (Set 3)](https://www.youtube.com/watch?v=6uCIoonlybk),
(2025),
[YouTube/@AAA4prediction](https://www.youtube.com/@AAA4prediction).
