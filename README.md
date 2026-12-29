# blood-mold

[![Awesome Blood](https://img.shields.io/badge/Awesome-Blood-7a1f2b)](https://ngmisl.github.io/awesome-blood/)

A slime mold that finds short ways, written in [Blood](https://github.com/anomalyco/blood). It is a
port of the author's own Rust engine, based on the model by Tero, Kobayashi and Nakagaki (2007).

The ground is a net of nodes joined by thin tubes. Fluid is pressed in at one food point and drawn
off at another. A tube that carries much grows, one that carries little withers, and a thick tube
lets more through. Between one start and one goal, what remains is the shortest way.

`page/index.html` shows it live: a maze, open ground with stones, and a network between six food
points. Draw walls, erase them, move the food. One file, no server; the mold runs in it as
WebAssembly.

Live: <https://ngmisl.github.io/awesome-blood/blood-mold.html>, a copy of that file.

More tools and projects in Blood: [Awesome Blood](https://ngmisl.github.io/awesome-blood/).

## Use

    blood pkg update         # once, for Blood's own test package
    blood test
    blood build blood_mold.main -o blood_mold --opt 3
    ./blood_mold --help
    ./page/embed.sh          # builds the WebAssembly and writes it into the page

Take the latest Blood. Nothing here is pinned to a version.

As a library:

```blood
let tubes = Vec.with_capacity<blood_mold.Edge>(3)
tubes.push(blood_mold.Edge { u: 0u32, v: 1u32, length: 1.0 })
tubes.push(blood_mold.Edge { u: 1u32, v: 2u32, length: 1.0 })
tubes.push(blood_mold.Edge { u: 0u32, v: 2u32, length: 3.0 })
let start = [blood_mold.Terminal { node: 0u32 }]
let goal = [blood_mold.Terminal { node: 2u32 }]
let g = blood_mold.graph(3, tubes.view_of(), start, goal)?
let m = blood_mold.mold(move g, blood_mold.Config {})?
let steps = blood_mold.run(mut m)?
let alive = blood_mold.surviving(m.d.view_of(), 1e-3)   // [true, true, false]
```

## What is in it

| File | |
|---|---|
| `graph.blood` | nodes, tubes, food, rows of neighbours |
| `flow.blood` | pressures: grounded Laplacian in compressed rows, conjugate gradients with the diagonal as preconditioner, warm start, the residual computed anew at the end |
| `mold.blood` | growth and withering, half implicit, with a floor; when the mold counts as settled |
| `power.blood` | `x^y` in the very steps of FreeBSD's `e_pow.c`, with its notice |
| `ways.blood` | Dijkstra, and the way of the strongest flow |
| `ground.blood` | the page's uneven net, mazes, walls that cut tubes |
| `web.blood` | what the page calls |
| `main.blood` | JSON in, JSON out |

One pair of food points, or the weighted mean over all pairs. The flow feeds a tube in proportion,
by a power, or by a power that levels off.

Left out of the port: the mode that draws one pair at random per step, and the layer that turns
results into evidence for decisions.

## Is it the same mold?

Both engines ran, as native programs, on the same 246 graphs: three examples, each with both rules
for when the mold has settled, and 240 random graphs of 5 to 501 nodes, among them parallel tubes,
islands without food, starts spread over ten powers of ten, 60 graphs with all pairs, 80 with the
power and sigmoid responses. Compared were the conductivities after 1, 2, 5, 20 and 60 steps, the
flows after 60 and the conductivities at the end of a full run: 654,731 numbers. None differs, not
even in the last bit, and the numbers of steps and of solver rounds are the same as well. 20 of the
full runs stopped at the step limit before the mold had settled; those were compared at the limit.

With `std.f64.pow` instead of `power.blood`, the linear response stays equal, but all 80 graphs with
the other two responses differ somewhere. Blood's `pow` is no worse, it only rounds some results the
other way.

`blood test` also asks Dijkstra: on 256 random graphs whose best way is at least 5 % shorter than
the second best, the surviving tubes are exactly the shortest way. In 201 of them a part of that way
starts so thin that it has to grow back first.

## The page is not the measurement

The page takes small steps at first and larger ones later, a floor of 1e-6 and a looser solver, so
that it stays quick in a browser. The network there uses the sigmoid response with an exponent of 1.3;
its result depends on where the mold starts, and it is a good compromise, not the best net.

Mold's way on the page means: from the start, at each fork, on along the strongest flow.

## Sources

- A. Tero, R. Kobayashi, T. Nakagaki, *A mathematical model for adaptive transport network in path
  finding by true slime mold*, Journal of Theoretical Biology 244 (2007), 553–564.
- T. Nakagaki, H. Yamada, Á. Tóth, *Maze-solving by an amoeboid organism*, Nature 407 (2000), 470.

## Licence

MITNC, see LICENSE. `power.blood` keeps the notice of its origin.
