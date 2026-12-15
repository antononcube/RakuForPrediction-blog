# Rakudo vs Raku++ vs Mutsu

Anton Antonov
[Raku Advent Calendar](https://raku-advent.blog)  
December 2026

## Introduction

In this document is showcased a collection of benchmark scripts and its results of three different Raku implementations over grammar-, mathematical-, and machine learning applications. Those Raku implementations are [Rakudo](https://rakudo.org), [Raku++](https://raku.online/install/), and [Mutsu](https://tokuhirom.github.io/mutsu/#install-section).

The GitHub repository [Raku Applications Benchmarks (RAB)](https://github.com/antononcube/Raku-Application-Benchmarks/) is composed and organized from the perspective of a ***research scientist*** *wanting* to use Raku for doing mathematics, data science, and machine learning. The repository has the benchmark scripts, driver shell scripts, benchmark results data, Jupyter notebooks for data statistics and related plots, and other additional documents and notebooks. 

Most of RAB's benchmark scripts used come for concrete Raku applications; some are just cool combinations of technologies. Both Raku++ and Mutsu have regularly executed benchmarks, [AS1, TM1], but they are essentially large(r) collections of localized, per computation feature, benchmarks. (And that is both desirable and expected at these development stages.) The benchmarks of RAB, on the other hand, come from complex, composite computational workflows. 

### Document structure 

The document is structured as follows:

1. TL;DR -- just stats and radar (polar?) graph
2. Benchmark components problem areas summary
3. Observations and comments
4. Brief benchmark scripts descriptions with examples

## How to read?

- Just look at following section (and be done)
- Examine the statistics and read with last section 4.
- Read the document in full and clone the [repository](https://github.com/antononcube/Raku-Application-Benchmarks), [AAr1], and read its scripts

---

## TL;DR: Speed Comparison Data

### **On 2026-12-13**

*Time is given in seconds.*

<table border="1"><thead><tr><th>computation-type</th><th>script-name</th><th>rakudo</th><th>rakupp</th><th>mutsu</th></tr></thead><tbody><tr><td>association-rules</td><td>Frequent-sets</td><td>2.25</td><td>1.8</td><td>4.23</td></tr><tr><td>clustering</td><td>Find-clusters</td><td>5.82</td><td>7.05</td><td>52.78</td></tr><tr><td>data-ingestion</td><td>File-imports</td><td>1.02</td><td>0.57</td><td>1.92</td></tr><tr><td>graphs</td><td>Grid-graph-shortest-path</td><td>8.76</td><td>6.24</td><td>29.45</td></tr><tr><td>number-theory</td><td>Brute-force-expressions-search</td><td>34.86</td><td>0.25</td><td>6.31</td></tr><tr><td>numeric-word-forms</td><td>Armenian-number-parsing</td><td>3.12</td><td>0.23</td><td>0.89</td></tr><tr><td>numerical-integration</td><td>1D-integrals</td><td>5.68</td><td>2.27</td><td>8.32</td></tr><tr><td>numerical-integration</td><td>nD-integrals</td><td>1.85</td><td>0.42</td><td>1.98</td></tr><tr><td>parsers</td><td>Geographic-names</td><td>0.7</td><td>0.26</td><td>1.24</td></tr><tr><td>prefix-trees</td><td>Trie-creation</td><td>17.21</td><td>28.27</td><td>60.26</td></tr><tr><td>prefix-trees</td><td>Trie-creation-native</td><td>2.06</td><td>1.84</td><td>10.32</td></tr><tr><td>quantile-regression</td><td>Quantile-regression-fittings</td><td>8.4</td><td>3.2</td><td>12.26</td></tr><tr><td>recommender-systems</td><td>Classification</td><td>6.81</td><td>3.3</td><td>11.63</td></tr><tr><td>stoichiometry</td><td>Balance-chemical-equations</td><td>0.46</td><td>0.34</td><td>0.29</td></tr></tbody></table>

The radial-axis-plot is done with logarithm (`.log(10)`) of the time values:

![](https://raw.githubusercontent.com/antononcube/Raku-Application-Benchmarks/main/docs/img/Log10-speed-polar-plot-2026-12-13-dark-mode.png)


See the [***older benchmark results***](https://github.com/antononcube/Raku-Application-Benchmarks/blob/main/docs/Older-benchmark-stats.md)

----

## Benchmark Components Motivation 

In case some readers might see the benchmark components and "random" or "peculiar" here is a summary of the problem domains where these components come from.   

### Applications

1. Association Rule Learning of transactions data
   - Also known as Market basket analysis
   - Fundamental (and "pure") data mining method
2. Conversational agents for geographic route finding queries
   - Named Entity Recognition (NER) of geographical locations
   - Graph theory algorithms (for shortest paths in a route network)
   - Geographical data retrieval
3. Recommender Systems (RS) for exploratory data analysis
   - RS can be seen as "first level regression" devices
   - RS can be used as classifiers
4. Tries with frequencies for Machine Learning (ML)
   - Bayesian classifiers
   - Sequence mining
   - Temporal chains of events simulations
   - Spelling correction suggestions
5. Quantile regression
   - Analysis of time series
   - Powerful outlier detections methods
   - Time series simulation or extrapolation
6. Numerical integration
   - Fundamental for many scientific computations

### Cool tech

1. Chemical equations balancing
   - Parser-interpreter of molecule chemical formulas to molecule masses
   - Translating chemical equations to systems of linear equations
   - Using matrix algebra to solve systems of linear equations
2. Number theory relationships discoveries and verifications
   - Various extensions of integer factorization, GCD, LCM to Gaussian integers or rational numbers  

----

## Observations and comments

- The main benchmark driver script is run twice.
- The benchmark statistics are saved for each day since 2020-12-10 (so far). 
- Raku++ is the fastest on almost all benchmarks.
- Mutsu evolves fairly dynamically and its stats change most significantly day-to-day.
- The developers of Raku++ and Mutsu are aware of the RAB benchmark
- The benchmark data format and statistics are not completely fixed yet.
- A few more benchmarks were considered
  - Latent Semantic Analysis
  - Functional parsers
  - Additional graphs benchmarking:
    - Knight tour problem solution
    - Finding shortest paths in random graphs
- Using random data should be done with care 
- Some of the scripts include data ingestion, but that inseparable part of machine learning and data science workflows.
  - Hence, separate benchmarks for data ingestion are made.
  - Known average data ingestion timings can subtracted from the overall timings when applicable.  
- Ideally, at least a few Raku enthusiasts would clone the benchmark repository and run its scripts on regular basis. 

---

## Benchmark scripts descriptions

In this section the benchmark scripts are briefly described using the same subsection structure. The code snippets correspond to the code in the benchmark scripts.

### Association rules learning

**Script:** [Frequent-sets.raku](./Raku/association-rules/Frequent-sets.raku)

**Why:** [Association Rule Learning (ARL)](https://en.wikipedia.org/wiki/Association_rule_learning) (aka "market basket analysis") is a true data mining method for finding quantifiable relationships in data. For example, for a given table of daily grocery store purchases can answer questions like:

> - Which groups of items are frequently bought together? (More than 1000 times or more 0.01%.)
> - What is the confidence that if peanut butter and jelly are purchased bread is also purchased?

**What:** Frequent sets found with both Apriori and Eclat algorithms are benchmarked using Titanic data.

### Clustering

**Script:** [Find-clusters.raku](./Raku/clustering/Find-clusters.raku)

**Why:** Clustering is a fundamental Machine Learning (ML) method. There are multiple clustering algorithms.
K-means is the basic one.

**What:** K-means of 1000 3D points is benchmarked.

```raku, eval=FALSE
#% js
use Data::Generators;
use ML::Clustering;
use JavaScript::D3;
use Statistics::Distributions;

# Make 2D points data with two clusters using product of Normal distributions
srand(131);
my $product1 = ProductDistribution.new([NormalDistribution.new(5, 2.5), NormalDistribution.new(5, 1)]);
my $product2 = ProductDistribution.new([NormalDistribution.new(9, 1), NormalDistribution.new(10, 1)]);
my @data = |random-variate($product1, 100), |random-variate($product2, 100);

my %res = find-clusters(@data, 2, prop => 'All', :2000max-steps, learning-parameter => 0.01, min-reassignment-fraction=> 0.01);
my @data = %res<Clusters>.kv.map( -> $i, @points { @points.map({ <x y group> Z=> [|$_, $i.Str] })».Hash }).flat(1);
@data.append(%res<MeanPoints>.map({ <x y group> Z=> [|$_, 'mean point'] })».Hash);
js-d3-list-plot(@data, :650width, :500height, background => 'none', color-scheme => 'Observable10')
```

![](./Diagrams/Rakudo-vs-Rakupp-vs-Mutsu-benchmarks/2D-clustering-by-K-means.png)

### Data ingestion

**Script:** [File-imports.raku](./Raku/data-ingestion/File-imports.raku)

**Why:** Loading data from common interchange formats is a prerequisite for most data-science workflows.

**What:** The same collection of 5,000 three-dimensional points is imported from JSON and CSV files using `Data::Importers`.

### Graph

**Script:** [Grid-graph-shortest-path.raku](./Raku/graphs/Grid-graph-shortest-path.raku)

**Why:** Graph theory is both mathematical and computer-sciency. It provides algorithms for many applied mathematics problems.

**What:** Finding the shortest path between two nodes of a [grid graph](https://en.wikipedia.org/wiki/Lattice_graph). Here is a smaller grid-graph example:

```raku
use Graph;
use Graph::Classes;

my $g = Graph::Grid.new(10, 20);
$g.find-shortest-path('1_1', '8_12')
```
```
# [1_1 1_2 1_3 1_4 1_5 1_6 2_6 2_7 3_7 3_8 4_8 4_9 5_9 6_9 7_9 7_10 7_11 7_12 8_12]
```

### Number theory

**Script:** [Brute-force-expressions-search.raku](./Raku/number-theory/Brute-force-expressions-search.raku)

**Why:** Searching arithmetic expressions is a combinatorial task that combines candidate generation with repeated numerical evaluation.

**What:** A sample of expressions formed from ordered digits, concatenation, arithmetic operators, and factorials is evaluated; expressions whose values are within a requested tolerance of a target are reported. For example, the following expressions that evaluate to `2027` were found using that brute force search script:

```raku
use Math::NumberTheory;

#factor-integer(33782002323272)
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
]
```
```
# [2027 2027 2027 2027 2027 2027 2027 2027 2027]
```

### Numeric word forms

**Script:** [Armenian-number-parsing.raku](./Raku/numeric-word-forms/Armenian-number-parsing.raku)

**Why:** Converting between numbers and natural-language forms is useful in multilingual data processing and exercises grammar-based parsing.

**What:** A collection of Armenian number phrases, spanning small values through billions, is parsed into numeric values with `Lingua::NumericWordForms`.

```raku
use Lingua::NumericWordForms;

[
    'three hundred and twenty eight', 
    'два милиона осемстотин и двадесет хиляди и четиридесет и седем', 
    'երկու հազար յոթանասուն-երկու'
]
==> from-numeric-word-form(:pairs)
```
```
# (english => 328 bulgarian => 2820047 armenian => 2072)
```

### Numerical integration

**Scripts:** [1D-integrals.raku](./Raku/numerical-integration/1D-integrals.raku) and [nD-integrals.raku](./Raku/numerical-integration/nD-integrals.raku)

**Why:** Numerical integration is a common scientific-computing operation with different accuracy and performance trade-offs among algorithms.

**What:** The benchmark evaluates one-dimensional polynomial, singular, improper, and trigonometric integrals with several quadrature rules, and two- and three-dimensional integrals with Monte Carlo, adaptive, and multidimensional methods.

```raku
use Math::NIntegrate;

nintegrate({ $^x.sqrt }, <x 0 10>, method => 'lobatto-kronrod-rule');
```
```
# 21.081851067810693
```

### Parsers

**Script:** [Geographic-names.raku](./Raku/parsers/Geographic-names.raku)

**Why:** Parsing semi-structured names is a routine data-cleaning task and tests grammar-based matching over ambiguous input.

**What:** City, state, and country-name variants are parsed with `DSL::Entity::Geographics`; the benchmark records unsuccessful parses across the input collection.
Here is an example of messy geographical location spec (i.e. multi-word names without separating commas):

```raku
use DSL::Entity::Geographics;

entity-city-and-state-name('Fort Lauderdale Florida United States of America');
```
```
# United_States.Florida.Fort_Lauderdale
```

### Tries-with-frequencies (prefix-trees)

**Scripts:** [Trie-creation.raku](./Raku/prefix-trees/Trie-creation.raku) and [Trie-creation-native.raku](./Raku/prefix-trees/Trie-creation-native.raku)

**Why:** Tries are useful for prefix lookup, tokenization, and frequency-based text analysis; their construction highlights both allocation and character-processing costs.

**What:** Tries are built from progressively larger samples of the system word list using the pure-Raku and native implementations of `ML::TriesWithFrequencies`.


```raku
use ML::TriesWithFrequencies;

my @words = <bar barman bask bell best>;

# Make a trie, shrink it, and print it
trie-create-by-split( @words ).shrink.form
```
```
# TRIEROOT => 5
# └─b => 5
#   ├─a => 3
#   │ ├─r => 2
#   │ │ └─man => 1
#   │ └─sk => 1
#   └─e => 2
#     ├─ll => 1
#     └─st => 1
```

### Quantile regression

**Script:** [Quantile-regression-fittings.raku](./Raku/quantile-regression/Quantile-regression-fittings.raku)

**Why:** Quantile regression describes the conditional distribution of a response, rather than only its mean, and is useful for noisy scientific data.

**What:** Multiple quantiles are fitted to synthetic heteroscedastic data using Chebyshev-polynomial and B-spline bases with `Math::Regressionizer`.

![](https://github.com/antononcube/Raku-Math-QuantileRegression/raw/main/docs/img/temp-data-outliers.png)

### Recommender systems

**Script:** [Classification.raku](./Raku/recommender-systems/Classification.raku)

**Why:** Recommender-style sparse-matrix methods can also support nearest-neighbor classification from categorical profiles.

**What:** A sparse matrix recommender is built from the Titanic data set and used to predict passenger survival for one profile and a sample of 100 profiles.

### Stoichiometry

**Why:** Balancing chemical equations is often taught in chemistry classes to be done by trial and error.
(Solving a linear [Diophantine equation](https://en.wikipedia.org/wiki/Diophantine_equation).)
A chemical equations balancer (i) can compute molecular masses, (ii) can parse chemical formulas, and (iii) can solve linear systems of equations.

**What:** Each equation of a collection of non-balanced chemical equations is balanced. The balancing coefficients are found using the package "Chemistry::Stoichiometry", [AAp1]. The equation balancing process includes parsing of the chemical formulas and solving linear system of equations. For example:

```raku
use Chemistry::Stoichiometry;

# A classic redox (oxidation-reduction) titration reaction used in analytical chemistry 
# to measure the concentration of an oxidizing agent, a process known as iodometry.
balance-chemical-equation('K2Cr2O7 + H2SO4 + KI = K2SO4 + Cr2(SO4)3 + I2 + H2O')
```
```
# [7*H2SO4 + 1*K2Cr2O7 + 6*KI -> 1*Cr2(SO4)3 + 7*H2O + 3*I2 + 4*K2SO4]
```

----

## References

### Articles, blog posts

[AS1] Andrew Shitov, ["Day 6 — Raku beyond Roast: what is enough?"](https://raku-advent.blog/2026/12/06/day-6-raku-beyond-roast-what-is-enough/), (2026), [Raku Advent Calendar at WordPress](https://raku-advent.blog).

[AS2] Andrew Shitov, ["Day 9 — Raku++ 101: What, Why and How"](https://raku-advent.blog/2026/12/09/day-9-raku-101-what-why-and-how/), (2026), [Raku Advent Calendar at WordPress](https://raku-advent.blog).

[AA1] Anton Antonov, ["Day 2 – Doing Data Science with Raku"](https://raku-advent.blog/2025/12/02/day-2-doing-data-science-with-raku/), (2025), [Raku Advent Calendar at WordPress](https://raku-advent.blog).

[TM1] Tokuhiro Matsuno, ["Day 12 — mutsu 1.0: Raku, implemented in Rust"](https://raku-advent.blog/2026/12/12/day-12-mutsu-1-0-raku-implemented-in-rust/), (2026),  [Raku Advent Calendar at WordPress](https://raku-advent.blog).

### Packages

[AAp1] Anton Antonov, [Chemistry::Stoichiometry, Raku package](https://github.com/antononcube/Raku-Chemistry-Stoichiometry), (2021-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp2] Anton Antonov, [DSL::Entity::Geographics, Raku package](https://github.com/antononcube/Raku-DSL-Entity-Geographics), (2021-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp3] Anton Antonov, [FunctionalParsers, Raku package](https://github.com/antononcube/Raku-FunctionalParsers), (2023-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp4] Anton Antonov, [Graph, Raku package](https://github.com/antononcube/Raku-Graph), (2024-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp5] Anton Antonov, [JavaScript::D3, Raku package](https://github.com/antononcube/Raku-JavaScript-D3), (2021-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp6] Anton Antonov, [Lingua::NumericWordForms, Raku package](https://github.com/antononcube/Raku-Lingua-NumericWordForms), (2021-2025), [GitHub/antononcube](https://github.com/antononcube).

[AAp7] Anton Antonov, [ML::AssociationRuleLearning, Raku package](https://github.com/antononcube/Raku-ML-AssociationRuleLearning), (2022-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp8] Anton Antonov, [ML::Clustering, Raku package](https://github.com/antononcube/Raku-ML-Clustering), (2022-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp9] Anton Antonov, [ML::SparseMatrixRecommender, Raku package](https://github.com/antononcube/Raku-ML-SparseMatrixRecommender), (2025-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp10] Anton Antonov, [ML::TriesWithFrequencies, Raku package](https://github.com/antononcube/Raku-ML-TriesWithFrequencies), (2021-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp11] Anton Antonov, [ML::TriesWithFrequencies::Native, Raku package](https://github.com/antononcube/Raku-ML-TriesWithFrequencies-Native), (2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp12] Anton Antonov, [Math::NIntegrate, Raku package](https://github.com/antononcube/Raku-Math-NIntegrate), (2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp13] Anton Antonov, [Math::NumberTheory, Raku package](https://github.com/antononcube/Raku-Math-NumberTheory), (2025-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp14] Anton Antonov, [Math::Regressionizer, Raku package](https://github.com/antononcube/Raku-Math-Regressionizer), (2026), [GitHub/antononcube](https://github.com/antononcube).

### Repositories

[AAr1] Anton Antonov [Raku Applications Benchmarks](https://github.com/antononcube/Raku-Application-Benchmarks), (2026), [GitHub/antononcube](https://github.com/antononcube).