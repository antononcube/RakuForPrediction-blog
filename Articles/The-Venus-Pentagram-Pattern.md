# The Venus Pentagram Pattern

Anton Antonov   
November–December 2026

---

## Introduction

Venus draws a pentagram in the sky! Not because its orbit is a five-sided polygon, but because the Earth–Venus relationship repeats with remarkable numerical regularity.

The important numbers are:

- Venus completes approximately **13 orbits** around the Sun in
- approximately **8 Earth years**;
- during those eight years, Earth and Venus return to nearly the same relative geometry after
- approximately **5 Venus synodic periods**.

That near-resonance is usually written as

$$
8\ \text{Earth years} \approx 13\ \text{Venus years}
$$

and also as

$$
5\ \text{synodic periods of Venus} \approx 8\ \text{Earth years}.
$$

If we mark the successive inferior conjunctions of Venus—when Venus passes between Earth and the Sun -- the five points nearly form a pentagram. The pattern is not exact: planetary orbits are elliptical, the orbital planes are inclined, and the resonance is approximate. Nevertheless, the geometry is impressive!

This document ([notebook](https://github.com/antononcube/RakuForPrediction-blog/blob/main/Notebooks/Jupyter/The-Venus-Pentagram-Pattern.ipynb)) reconstructs that pattern with Raku. We will:

1. retrieve planetary state vectors from [NASA/JPL Horizons](https://ssd.jpl.nasa.gov/horizons/);
2. inspect Earth-centered and Sun-centered trajectories;
3. connect corresponding Earth and Venus positions with chords;
4. compare Venus with Mercury and Mars;
5. use 3D plots to expose structure that is easy to miss in a conventional 2D orbit diagram.

**The calculations are deliberately simple.** The interesting result comes from choosing the right reference center and connecting the right samples. 

**Remark:** We go back to using Geo-centric models, but the hypothesis that Earth is flat is not needed or explored here.

**Remark:** The astronomical investigations in this document started during- and immediately after I wrote and published ["Day 1 — Chasing the Moon"](https://raku-advent.blog/2026/12/01/day-1-chasing-the-moon/), [AA1]. I looked into Wikipedia articles about [Venus](https://en.wikipedia.org/wiki/Venus) and [Synodic period](https://en.wikipedia.org/wiki/Orbital_period#Synodic_period), articles like ["The 5 petals of Venus and its 8-year cycle"](https://earthsky.org/astronomy-essentials/five-petals-of-venus/), [GO1], and videos like ["Understanding Planetary Motions and Retrograde Motion "](https://www.youtube.com/watch?v=oydxR0Kjsjc), [JKv1].

---

## What the pentagram represents

Venus has an orbital period of approximately

$$P_V \approx 224.7\ \text{days},$$

while Earth has an orbital period of approximately

$$P_E \approx 365.25\ \text{days}.$$

[The synodic period](https://en.wikipedia.org/wiki/Orbital_period#Synodic_period) of Venus -- the interval between equivalent Earth–Venus configurations—is

$$
S_V =
\left|
\frac{1}{P_E}-\frac{1}{P_V}
\right|^{-1}
\approx 583.9\ \text{days}.
$$

Five synodic periods are therefore

$$
5S_V \approx 2919.6\ \text{days}
\approx 7.995\ \text{years}.
$$

In the same interval, Venus completes approximately

$$
\frac{5S_V}{P_V} \approx 13
$$

orbits, while Earth completes approximately eight.
This is the source of the celebrated 8:13 relationship:

```text
5 Venus synodic periods
        ≈ 8 Earth years
        ≈ 13 Venus orbital periods
```

At each recurrence, the geometry is slightly displaced. After many repetitions the points drift, and the pentagram slowly changes. The figure is consequently a **near-pattern**, not a rigid orbit locked into a perfect fivefold symmetry.

A useful distinction is:
- the **heliocentric** plot shows the ordinary orbits of Earth and Venus around the Sun;
- the **geocentric** plot shows the apparent motion of Venus as seen from Earth;
- the **chord plot** connects simultaneous Earth and Venus positions, revealing the changing Earth–Venus separation.

The pentagram is most closely associated with the sequence of geocentric conjunctions, but the chord construction provides an especially attractive way to visualize the same resonance.

---

## Setup

Load the packages used in the document:

```raku
use WWW::HorizonsEphemerisSystem;

use Math::NumberTheory;
use Math::NumberTheory::Utilities;
use Data::Summarizers;
use Data::Translators;

use JavaScript::D3;
```

The plotting options below use a dark background and suppress most of the decorative axes. The Z dimension is intentionally stretched in several figures. The solar-system orbits are nearly coplanar, so a literal aspect ratio makes their inclination difficult to see.

```raku
my $background = '#1F1F1F';
my %opts =
    :$background,
    box-ratios => [1, 1, 1/3],
    :!axes,
    :!ticks,
    :boxed,
    :900width,
    :600height;
```


### A note about units and coordinates

Horizons returns Cartesian state-vector components in kilometres for this query. The coordinate system is heliocentric or geocentric according to the `center` parameter.

For the Sun-centered plots we use:

- Sun: `10`
- Earth: `399`
- Venus: `299`
- Mars: `499`
- Mercury: `199`
- solar-system barycenter: `500@10`

For Earth-centered plots we use `500@399`, the center of Earth.

The query requests positions only: `state vector → position → data modifier`.

The returned records include fields such as: `Calendar Date (TDB), X, Y, Z`.

The time scale is TDB, the dynamical time scale used by Horizons for this type of ephemeris.

---

## Retrieving daily ephemerides

We begin with a daily sample covering sixteen years. This interval is long enough to contain two approximate 8-year Venus cycles.

```raku
my @dates = (
    '2011-01-01 00:00:00',
    '2027-01-01 00:00:00',
    '1 d',
);
```


The first query retrieves Earth’s heliocentric position:

```raku
my @earth-position = horizons-ephemeris-data(
    'state',
    ['399', { center => '500@10', :@dates }],
    'position',
    :modifier<data>,
);

say "Earth samples: {@earth-position.elems}";
@earth-position.head
```

```
# Earth samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => -29.8265160574576, Vy => -5.304541891008766, Vz => -0.0007228119692199719, X => -25670302.40220619, Y => 144850898.7148778, Z => -3606.691986553371}
```

The date field lets us verify the sampling interval:

```raku
.say for @earth-position.head(4).map(*{'Calendar Date (TDB)'});
```

```
# A.D. 2011-Jan-01 00:00:00.0000
# A.D. 2011-Jan-02 00:00:00.0000
# A.D. 2011-Jan-03 00:00:00.0000
# A.D. 2011-Jan-04 00:00:00.0000

```

We can also inspect the inferred types of the coordinate columns:

```raku
deduce-type(@earth-position.map(*<X Y Z>)):tally
```

```
# Vector(Vector(Atom((Numeric)), 3), 5845)
```

A typical record has numeric `X`, `Y`, and `Z` values measured in kilometres. The exact number of records depends on the endpoint conventions used by Horizons, but a sixteen-year daily query should contain roughly 5,800 samples.

Now retrieve Venus in the same heliocentric frame:

```raku
my @venus-position = horizons-ephemeris-data(
    'state',
    ['299', { center => '500@10', :@dates }],
    'position',
    :modifier<data>,
);

say "Venus samples: {@venus-position.elems}";
@venus-position.head
```

```
# Venus samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => -23.29464244801778, Vy => -26.44591191367217, Vz => 0.9821053842696479, X => -80499993.98060875, Y => 70999634.62320687, Z => 5618547.642462082}
```

Because both arrays were requested with the same date range and step, their records can be compared sample by sample.

---

## The ordinary heliocentric orbits

The first combined plot contains the Sun, Earth, and Venus. The Sun is represented by a single point at the origin; Earth and Venus are represented by lines.

```raku
my @combined = (
    [0e0, 0e0, 0e0, 'Sun',   'point'],
    |@earth-position.map({
        [|$_<X Y Z>, 'Earth', 'line']
    }),
    |@venus-position.map({
        [|$_<X Y Z>, 'Venus', 'line']
    }),
).map({
    <x y z group type>.Array Z=> $_.Array
}).map(*.Hash);

say "Combined records: {@combined.elems}";
sink records-summary(@combined);
```

```
# Combined records: 11691
# +----------------+-------------------------------+-------------------------------+---------------+------------------------------+
# | type           | z                             | y                             | group         | x                            |
# +----------------+-------------------------------+-------------------------------+---------------+------------------------------+
# | line  => 11690 | Min    => -6443002.905934149  | Min    => -152036261.334239   | Earth => 5845 | Min    => -149021054.3051715 |
# | point => 1     | 1st-Qu => -65387.46908789128  | 1st-Qu => -89488279.09593637  | Venus => 5845 | 1st-Qu => -86785747.84867375 |
# |                | Mean   => -25143.895282455567 | Mean   => -2207598.7557037976 | Sun   => 1    | Mean   => 763094.7349890046  |
# |                | Median => 75.78946004621685   | Median => -2679244.471282296  |               | Median => 1028092.341450632  |
# |                | 3rd-Qu => 9236.52919331938    | 3rd-Qu => 85780639.27754375   |               | 3rd-Qu => 88349911.64540409  |
# |                | Max    => 6371950.444655635   | Max    => 147171705.3056611   |               | Max    => 150144414.445582   |
# +----------------+-------------------------------+-------------------------------+---------------+------------------------------+

```

```raku
#%js
js-d3-list-point-plot3d(
    @combined,
    background => $background,
    width => 800,
    height => 800,
    title => 'Sun-centered trajectories: Earth and Venus',
    :20title-font-size,
    box-ratios => Whatever,
    :boxed,
    :!axes,
    :!ticks,
    color-scheme => <orange steelBlue silver>,
)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/01-sun-centered-venus-and-earth-orbits.png)

The expected picture is familiar:

- Earth follows the larger orbit;
- Venus follows the smaller, faster orbit;
- both orbits are close to the same plane;
- the Sun is close to the common focus.

This plot alone does not yet look like a pentagram. It shows the two-body orbital architecture, not the sequence of relative configurations that produces the pattern.

To expose that relative geometry, we change the coordinate center.

---

## Venus as seen from Earth

The next query asks Horizons for Venus’s position relative to Earth:

```raku
my @venus-geocentric = horizons-ephemeris-data(
    'state',
    ['299', { center => '500@399', :@dates }],
    'position',
    :modifier<data>,
);

say "Geocentric Venus samples: {@venus-geocentric.elems}";
@venus-geocentric.head
```

```
# Geocentric Venus samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => 6.531873609439817, Vy => -21.1413700226634, Vz => 0.9828281962388674, X => -54829691.57840256, Y => -73851264.09167087, Z => 5622154.334448632}
```

For comparison, retrieve the Sun’s position in the same Earth-centered frame:

```raku
my @sun-geocentric = horizons-ephemeris-data(
    'state',
    ['10', { center => '500@399', :@dates }],
    'position',
    :modifier<data>,
);

say "Geocentric Sun samples: {@sun-geocentric.elems}";
@sun-geocentric.head
```

```
# Geocentric Sun samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => 29.8265160574576, Vy => 5.304541891008766, Vz => 0.0007228119692199719, X => 25670302.40220619, Y => -144850898.7148778, Z => 3606.691986553371}
```

The Earth-centered Venus trajectory is not a simple ellipse. Earth itself is moving, so the apparent position of Venus combines:

1. Venus’s orbital motion around the Sun;
2. Earth’s orbital motion around the Sun;
3. the changing Earth–Venus distance;
4. the slight inclination between their orbital planes;
5. perturbations from the other planets.

A direct 3D plot makes the resulting curve look surprisingly elaborate:

```raku
#%js
js-d3-list-line-plot3d(
    @venus-geocentric.map(*<X Y Z>),
    |%opts,
    color-palette => 'silver'
)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/02-venus-orbit-venzel.png)

### Why stretch the Z axis?

The inclination of Venus’s orbital plane relative to the ecliptic is only a few degrees. If the plot uses equal scales on all three axes, the vertical structure is visually suppressed. Stretching the displayed Z dimension is therefore not a claim that the physical Z coordinates are large. It is a visualization choice that makes small departures from planarity visible.

The same technique is common in topographic visualization: a small vertical signal is amplified or rescaled so that its structure can be inspected.

---

## Adding the apparent Sun

The Sun’s geocentric motion provides a useful reference direction. We can sample the Sun less densely and plot it as a set of points while retaining Venus as a continuous line.

```raku
my @sun-indices = 0, 225 ... (@sun-geocentric.elems / 2 - 1);

my @geocentric-combined = (
    [0e0, 0e0, 0e0, 'Earth', 'point'],

    |@sun-geocentric[@sun-indices].map({
        [|$_<X Y Z>, 'Sun', 'point']
    }),

    |@venus-geocentric.map({
        [|$_<X Y Z>, 'Venus', 'line']
    }),
).map({
    <x y z group type>.Array Z=> $_.Array
}).map(*.Hash);

say "Geocentric records: {@geocentric-combined.elems}";
```

```
# Geocentric records: 5859
```

```raku
#%js
js-d3-list-line-plot3d(
    @geocentric-combined,
    |%opts,
    :600width,
    color-palette => <dodgerBlue darkOrange silver>
)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/03-venus-orbit-venzel-with-sun-positions.png)

The origin is Earth. The Sun’s points trace the apparent annual path of the Sun around Earth, while Venus’s line records the apparent motion of Venus. The two motions are not independent: the same Earth-centered frame is used for both.

This view is useful for understanding why the Venus pattern is associated with conjunctions. The recurring geometry is defined by the changing angular relationship among Earth, Venus, and the Sun—not simply by Venus’s heliocentric orbit.

---

## The 8-year cycle in the data

Before constructing chords, it is helpful to express the resonance numerically.

Using approximate orbital periods:

```raku
my $earth-year  = 365.2568983;
my $venus-year  = 224.701;
my $venus-synodic = 1 / (1 / $earth-year - 1 / $venus-year);

say "Venus synodic period: {$venus-synodic.fmt('%.3f')} days";
say "Five synodic periods: {(5 * $venus-synodic).fmt('%.3f')} days";
say "Eight Earth years: {(8 * $earth-year).fmt('%.3f')} days";
say "Thirteen Venus years: {(13 * $venus-year).fmt('%.3f')} days";
```

```
# Venus synodic period: -583.921 days
# Five synodic periods: -2919.607 days
# Eight Earth years: 2922.055 days
# Thirteen Venus years: 2921.113 days
```

The values are close, but not identical. Their differences are the reason the pattern slowly precesses rather than repeating forever in exactly the same orientation.

A convenient integer summary is:

```raku
say "8 : 13 orbital-count relationship";
say "5 : 8 synodic-to-Earth-year relationship";
```

```
# 8 : 13 orbital-count relationship
# 5 : 8 synodic-to-Earth-year relationship
```

The integers are more important than the last decimal place. They tell us why five successive relative configurations are arranged almost symmetrically over approximately eight years.

---

## Chords between Earth and Venus

A particularly effective construction is to draw a line segment between Earth and Venus at each sampled instant.

In heliocentric coordinates, each chord has endpoints

$$
\mathbf E(t_i),\qquad \mathbf V(t_i).
$$

The chord vector is

$$
\mathbf C(t_i)=\mathbf V(t_i)-\mathbf E(t_i),
$$

which is also the Earth-to-Venus relative position at that instant.

We use every second daily sample to keep the plot responsive:

```raku
my @earth-sampled = @earth-position[0, 2 ... *].Array;
my @venus-sampled = @venus-position[0, 2 ... *].Array;

my $n = @earth-sampled.elems min @venus-sampled.elems;

my @chords = gather for ^$n -> $i {
    my $group = $i.Str;

    take {
        x => +@earth-sampled[$i]<X>,
        y => +@earth-sampled[$i]<Y>,
        z => +@earth-sampled[$i]<Z>,
        :$group,
        type => 'line',
    };

    take {
        x => +@venus-sampled[$i]<X>,
        y => +@venus-sampled[$i]<Y>,
        z => +@venus-sampled[$i]<Z>,
        :$group,
        type => 'line',
    };
}

say "Chord endpoints: {@chords.elems}";
deduce-type(@chords);
```

```
# Chord endpoints: 5846
# Vector(Struct([group, type, x, y, z], [Str, Str, Num, Num, Num]), 5846)
```

Each pair of records has the same `group` value. The plotting helper can therefore treat the two records as the endpoints of one segment.

```raku
#%js
js-d3-list-point-plot3d(
    @chords,
    :$background,
    width => 800,
    height => 800,
    stroke-width => 0.05,
    color-palette => <white white>,
    :!legends,
    :!axes,
    :!ticks,
    :boxed,
    box-ratios => [1, 1, 1/3],
).subst('#999','#555',:g)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/04-earth-venus-chord-plotd-3D.png)

The result resembles a woven or fan-like three-dimensional structure. The chords rotate as Earth and Venus progress through their orbits. At particular phases, the relative directions organize themselves into the fivefold pattern associated with Venus.

This plot should not be interpreted as five literal straight sides of a single static pentagram. Every chord belongs to a different time. The figure is a temporal trace: it records how the Earth–Venus segment changes as the planets move.

---

## A two-dimensional chord plot

The same construction is easier to inspect in the orbital plane. We simply omit the Z coordinate:

```raku
my @earth2d = @earth-position[0, 2 ... *].Array;
my @venus2d = @venus-position[0, 2 ... *].Array;

my $n2 = min(@earth2d.elems, @venus2d.elems);

my @chords2d = do gather for ^$n2 -> $i {
    my $group = $i.Str;
    my $type = 'line';

    take {
        x => +@earth2d[$i]<X>,
        y => +@earth2d[$i]<Y>,
        :$group,
        :$type,
    }

    take {
        x => +@venus2d[$i]<X>,
        y => +@venus2d[$i]<Y>,
        :$group,
        :$type,
    }
}

say "Two-dimensional chord endpoints: {@chords2d.elems}";
say deduce-type(@chords2d);
```

```
# Two-dimensional chord endpoints: 5846
# Vector(Struct([group, type, x, y], [Str, Str, Num, Num]), 5846)

```

```raku
#%js
js-d3-list-line-plot(
    @chords2d,
    :$background,
    width => 600,
    height => 600,
    stroke-width => 0.05,
    :!axes,
    :!legends
).subst('.attr("stroke", function(d){ return myColor(d[0]) })', '.attr("stroke", "white")')
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/05-earth-venus-chord-plotd-2D.png)

The 2D view removes the small inclination signal and concentrates on the dominant orbital geometry. It is also less visually ambiguous: the apparent pentagram-like structure is easier to compare with the familiar illustrations of the Venus cycle.

The 3D plot, however, adds an important reminder. The real Solar System is not a perfectly flat diagram, and the pattern is not exact. Both the vertical displacement and the gradual phase drift are physical consequences of the actual planetary ephemerides.

---

## Sampling conjunctions instead of every day

Daily sampling is useful for drawing continuous trajectories, but the classical pentagram is most naturally built from conjunction events.

A conjunction occurs when Venus and the Sun have nearly the same apparent ecliptic longitude as seen from Earth. In a production analysis, one could:

1. retrieve longitude or state-vector data at a fine interval;
2. compute the Earth-centered angular difference between Venus and the Sun;
3. locate sign changes or local minima;
4. refine each event’s time;
5. plot the geocentric direction of Venus at those event times.

The resulting five directions over approximately eight years are the vertices of the familiar Venus pentagram.

The daily position query used here is intentionally more general. It lets us inspect the entire trajectory, not only a set of selected events. It also makes the chord construction straightforward and allows the same data to be reused for other plots.

A simple angular diagnostic can be formed from the X and Y coordinates:

```raku
sub longitude($record) {
    atan2(+($record<X>), +($record<Y>))
}

my @venus-longitudes = @venus-geocentric.map(&longitude);
my @sun-longitudes   = @sun-geocentric.map(&longitude);

say "Computed Venus longitudes: {@venus-longitudes.elems}";
say "Computed Sun longitudes: {@sun-longitudes.elems}";
```

```
# Computed Venus longitudes: 5845
# Computed Sun longitudes: 5845
```

**Remark:** The exact convention used by `atan2` should be kept consistent when comparing angles. For serious event timing, unwrap the angular differences across the `-π`/`π` boundary and refine candidate minima rather than relying on a coarse daily sample.

---

## Comparing Venus with Mercury and Mars

Venus is special here because its orbital period participates in the near-integer relationship

$$
13P_V \approx 8P_E.
$$

Mercury and Mars do not produce the same conspicuous fivefold recurrence in the Earth-centered view.

### Mars around Earth

Retrieve Mars relative to Earth:

```raku
my @mars-position = horizons-ephemeris-data(
    'state',
    ['499', { center => '500@399', :@dates }],
    'position',
    :modifier<data>,
);

say "Mars samples: {@mars-position.elems}";
@mars-position.head
```

```
# Mars samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => 52.8911316614661, Vy => 17.20275088543199, Vz => -0.3163146770116434, X => 111274833.8300378, Y => -337979695.8046334, Z => -6145325.209862754}
```

Plot the trajectory:

```raku
#%js
js-d3-list-line-plot3d(
    @mars-position.map(*<X Y Z>),
    |%opts,
    color-palette => '#e8816f'
)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/06-mars-orbit-venzel.png)

Mars has a much longer orbital period than Earth—about 687 days—and its synodic period with Earth is about 780 days. The resulting geocentric curve has its own repeating structure, but it does not reproduce Venus’s five-point, eight-year arrangement.

### Mercury around Earth

Now retrieve Mercury:

```raku
my @mercury-position = horizons-ephemeris-data(
    'state',
    ['199', { center => '500@399', :@dates }],
    'position',
    :modifier<data>,
);

say "Mercury samples: {@mercury-position.elems}";
@mercury-position.head
```

```
# Mercury samples: 5845
# {Calendar Date (TDB) => A.D. 2011-Jan-01 00:00:00.0000, Date => 2455562.500000000, Vx => -0.3945604685975752, Vy => -36.96020948686866, Vz => -0.6795310903796903, X => -22388566.64159617, Y => -122960576.963128, Z => 6201838.193775035}
```

Plot it with the same display settings:

```raku
#%js
js-d3-list-line-plot3d(
    @mercury-position.map(*<X Y Z>),
    |%opts,
    color-palette => 'gainsboro'
)
```

![](https://raw.githubusercontent.com/antononcube/RakuForPrediction-blog/main/Articles/Diagrams/The-Venus-Pentagram-Pattern/07-mercury-orbit-venzel.png)

Mercury’s shorter orbital period produces more rapid apparent motion and a different synodic relationship with Earth. It is an excellent control case: the plotting method is unchanged, but the distinctive Venus pattern is absent.

This comparison is important. The pentagram is not an artifact of using D3, of exaggerating the Z axis, or of drawing lines between samples. Those choices affect presentation, but the underlying fivefold recurrence comes from Venus’s particular orbital period relative to Earth’s.

---

## What the plots do -- and do not -- show


The visualizations combine several transformations, so it is worth stating precisely what each one means.

| Component  | Description |
|------------|-------------|
| Sun-centered trajectory | The Sun is at the origin. Earth and Venus follow their heliocentric paths. This is the cleanest view of the two orbital periods. |
| Earth-centered trajectory | Earth is at the origin. Venus’s apparent path includes the motion of both Earth and Venus. This is the natural frame for discussing observations from Earth. |
| Chords | Each chord joins simultaneous heliocentric positions of Earth and Venus. The chord’s direction is the Earth–Venus relative direction, while its length is their instantaneous separation. |
| Exaggerated Z axis | The physical Z coordinates are not changed in the input data. Only the display ratio is changed. This makes the small inclination and out-of-plane structure visible. |
| Daily samples | The plots are sampled approximations to continuous motion. A line between consecutive points is a visualization of the sampled ephemeris, not an assertion that the planet travels in a straight line between samples. |
| Approximate resonance | The relation among five synodic periods, eight Earth years, and thirteen Venus years is close, not exact. The pentagram gradually shifts over time. Over sufficiently long intervals, the points do not return to precisely the same locations. |

---

## Conclusion

The Venus pentagram is a beautiful example of a large-scale pattern emerging from a simple numerical relationship.

Earth and Venus do not trace a literal pentagram through space. Instead:

- Earth completes approximately eight solar orbits;
- Venus completes approximately thirteen;
- five Venus synodic periods fit into nearly the same interval;
- successive Earth–Venus configurations therefore return to nearly five related directions.

The pattern becomes visible from several complementary perspectives:

- the Sun-centered plot shows the underlying orbital periods;
- the Earth-centered plot shows the apparent motion seen by an observer on Earth;
- the chord plot records the changing Earth–Venus relative vector;
- the 2D projection emphasizes the fivefold organization;
- the 3D rendering reveals the small but real departures from an ideal plane.

Raku is particularly well suited to this kind of exploration with the packages "WWW::HorizonsEphemerisSystem", [AAp1], and "JavaScript::D3", [AAp2]. From Horizons system query results both 2D and 3D plots can be produced (and rendered in Jupyter notebooks, [AAp3], or into HTML files).

---

## References

### Articles, blog posts

[AA1] Anton Antonov ["Day 1 — Chasing the Moon"](https://raku-advent.blog/2026/12/01/day-1-chasing-the-moon/), (2026), [Raku Advent Calendar](https://raku-advent.blog).

[GO1] Guy Ottewell, ["The 5 petals of Venus and its 8-year cycle"](https://earthsky.org/astronomy-essentials/five-petals-of-venus/), (2023), [EarthSky.org](https://earthsky.org).

### Packages

[AAp1] Anton Antonov, [WWW::HorizonsEphemerisSystem, Raku package](https://github.com/antononcube/Raku-WWW-HorizonsEphemerisSystem), (2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp2] Anton Antonov, [JavaScript::D3, Raku package](https://github.com/antononcube/Raku-JavaScript-D3), (2021-2026), [GitHub/antononcube](https://github.com/antononcube).

[AAp3] Anton Antonov, [Jupyter::Chatbook, Raku package](https://github.com/antononcube/Raku-Jupyter-Chatbook), (2023-2026), [GitHub/antononcube](https://github.com/antononcube).

### Videos

[JKv1] Jason Kendall, ["Understanding Planetary Motions and Retrograde Motion "](https://www.youtube.com/watch?v=oydxR0Kjsjc), (2023), [YouTube@JasonKendallAstronomer](https://www.youtube.com/@JasonKendallAstronomer).