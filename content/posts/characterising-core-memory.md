+++
date = '2026-11-30T19:36:09Z'
draft = false
title = 'Characterising core memory'
+++

A long time ago I bought some core memory on ebay, inspired by
the work of Ben North and Oliver Nash, [link](https://corememoryshield.com/).

{{< figure src="/images/core_memory1.jpg" width="400" align="center">}}
{{< figure src="/images/core_memory2.jpg" width="400" align="center">}}
{{< figure src="/images/core_memory_plane.jpg" width="400" align="center">}}


I even made a 128 bit trial piece, but never did anything with it as
life intervened.

But now I've got the time to play with this idea again; build some 
core memory, make a custom TTL processor to talk to it, and have fun
with it. 

## Principle
 The principle behind core memory is that the rings of ferrite keep their direction of magnetisation as long as the
current through a wire or wires threading it remain below a threshold.
Above that threshold, the direction of magnetisation can flip, if the
current direction is opposite to the magnetisation direction. By having
X and Y wires, and sending subthreshold currents through each, only 
at the core of a grid where both wires cross is the total current above the 
threshold, *coincident-current* selection. 

The above just describes how you might magnetise a particular core, 
but not how you read it. That needs a third wire, the *sense* wire, threaded
through many cores. When a core flips magnetisation it induces a current
in the wires threading it. We can then tell what the state of the core
was before the selection. If we try and magnetise in the '1' direction
and there is a detected flip, the value of that bit was '0', if not, it
was already '1'. This is a *destructive read*, so core memory systems
always have a second phase to an access cycle, when the now known previous value
is written back by driving the X and Y lines the correct direction. So:

1. Drive X and Y to select core
2. Sense for core flip
3. Write/restore the old value

This means the memory *always* does read-modify-write, which has implications
for processor architectures designed to use core. 

The cores I have are 1.25mm OD, 0.50mm ID, 0.375mm cross section, but I've never
measured their electrical characteristics.

## Characterisation
We cannot design a plane and associated drive electronics without
characterising the cores. In particular, we need to know the threshold 
current, how that varies across cores, what the margin is. At what
point do many subthreshold pulses degrade the magnetisation state,
this is *half-select disturb*. 

I have a reasonable electronics workshop, but nothing capable of driving
fast current pulses up to, say, an amp in both directions, with 
sub-microsecond edges. This is fairly basic electronics, but my analog
skills are pretty rusty. Lets use Claude Code to build one! Kicad designs
are stored in entirely text-based files, can I get CC to design me a fast current
source based on a classic class AB amplifier directly? Well, yes, mostly. It
designed the schematic, even quite nicely laying it out, and 
running spice sims on it, selecting reasonable fast opamp and transistors.
I down-specc'd the transistors and opamp it chose to more easily available
and cheaper ones, finding that old-school opamps which 
run off +-15V are rarities these days. Anyway, design and component selection
was about a morning. Laying out the board was the afternoon, then ordered
PCBs from JLCPCB, and components from Farnell. A week later I had a board.

{{< figure src="/images/current_drive.png" width="400" align="center">}}
<!-- {{< figure src="/images/test_small.jpg" width="400" align="center">}} -->
{{< figure src="/images/current_drive_pcb.jpg" width="400" align="center">}}

First problem, I'd forgotten to order any SOT23 3904 transistors for Q3, so I just used a leaded one I had lying around, which likely made the second problem worse; 
the Vbe multipler it forms was not thermally coupled to the output pair. 
Thermal runaway. I'd completely forgotten about that, and Claude Code's simulations
worked perfectly, of course! Oh well, the crossover distortion is not
really a big issue for this application so I just lifted R13 to keep Q3 on
and tie the output pair bases together.

Next, automation. I have a DHO914S scope. Its quite nice, has an integrated 
arbitrary waveform generator, and full SCPI controllability over ethernet.
Not that keen on the UI, too many touchscreen gestures to get to basic
functions, but the functionality itself is great. I asked CC to characterise 
a core which I'd threaded onto the board (you can just about see it above) with
drive and sense wires. It proposed a campaign, but found that the arbitrary
waveform function could only be set with a csv file already on the scope,
suggesting that it could work around that with pulse waves of various duty
cycles. I asked if it could use `scp` or `adb` to directly get the csv files
onto the scope, that worked, but the SCPI command to load the file still
wouldn't do anything. I suggested using the remote screen interface, CC built
a flow that directly took screenshots and sent tap commands to load
the wave file!

### Basic characterisation of seven cores
Run time about 15 minutes per core.

  | Test | What it measures |
  |---|---|
  | Pulse width | Flux switched by read pulses of 0.25, 0.5, 1 and 2 µs, at nine currents from 0.34 to 1.0 A |
  | Half-select disturb | Signal from a stored one after 1, 4 and 16 opposing half-current pulses, and from a stored zero after the same number of half-current pulses the other way, at ten full-select currents from 0.40 to 0.80 A |
  | Slow loop | A single 80 µs bipolar triangle at four peak currents, with the sense voltage integrated into a flux loop |

**Individual core g:**
{{< figure src="/images/core_g_suite.png" width="800" align="center">}}

**Major stats over all measured cores:**
{{< figure src="/images/compare_core_a_to_g.png" width="800" align="center">}}

| | `a` | `b` | `c` | `d` | `e` | `f` | `g` |
|---|---|---|---|---|---|---|---|
| Current at which 5 nV·s switches (A) | 0.299 | 0.325 | 0.295 | 0.306 | 0.305 | 0.290 | 0.294 |
| Flux at 0.40 A (nV·s) | 26.8 | 24.8 | 26.4 | 26.5 | 25.5 | 26.4 | 29.1 |
| Flux at 0.60 A (nV·s) | 39.7 | 37.1 | 39.7 | 40.8 | 37.8 | 38.6 | 40.6 |
| Flux at 1.19 A (nV·s) | 45.8 | 43.4 | 46.2 | 46.7 | 44.6 | 44.4 | 46.2 |
| Peak at full select 0.50 A (mV) | 80 | 73 | 77 | 80 | 75 | 76 | 82 |
| One after 16 disturbs at half-select 0.301 A (nV·s) | 39.3 | 36.7 | 39.3 | 40.3 | 37.6 | 38.3 | 40.2 |
| One after 16 disturbs at half-select 0.324 A (nV·s) | 32.4 | 37.1 | 30.5 | 34.9 | 38.2 | 36.7 | 22.4 |

### Stored one after disturbs toward zero
Run time about an hour. Flux read in nV·s, with full select at twice the half-select current. Two shots per point, except one shot at 10 M.

#### Core c
| Half-select | Undisturbed | 1.4 k | 14 k | 102 k | 1 M | 10 M |
|---|---|---|---|---|---|---|
| 0.25 A | 37.4 | 37.1 / 36.8 | 36.7 / 36.7 | 36.7 / 36.6 | 36.5 / 36.6 | 36.9 |
| 0.275 A | 38.6 | 37.9 / 38.0 | 38.1 / 38.1 | 38.0 / 38.0 | 38.0 / 38.1 | 37.9 |
| 0.30 A | 40.05 | 39.5 / 39.4 | 39.3 / 39.4 | 39.4 / 39.4 | 39.3 / 39.3 | not run |
| 0.31 A | 40.3 | 39.6 / 39.5 | 39.7 / 39.8 | 39.7 / 39.5 | 39.5 / 39.6 | not run |
| 0.32 A | 40.4 | 24.8 / 40.0 | 40.0 / 39.9 | 24.6 / 24.5 | 24.6 / 39.8 | not run |
| 0.33 A | 41.2 | 0.2 | skipped | skipped | skipped | not run |

#### Core f
| Half-select | Undisturbed | 1.4 k | 14 k | 102 k | 1 M | 10 M |
|---|---|---|---|---|---|---|
| 0.25 A | 36.6 | 36.2 / 36.0 | 36.0 / 35.9 | 35.9 / 35.9 | 35.8 / 35.8 | 36.0 |
| 0.275 A | 37.7 | 37.3 / 37.2 | 37.1 / 37.2 | 37.1 / 37.2 | 37.1 / 37.1 | 37.1 |
| 0.30 A | 39.0 | 38.4 / 38.4 | 38.4 / 38.4 | 38.4 / 38.3 | 38.4 / 38.3 | not run |
| 0.31 A | 39.1 | 38.6 / 38.6 | 38.6 / 38.6 | 38.6 / 38.7 | 38.7 / 38.6 | not run |
| 0.32 A | 39.4 | 38.7 / 38.9 | 23.9 / 38.9 | 38.8 / 38.8 | 38.6 / 38.8 | not run |
| 0.33 A | 40.0 | 22.2 / 22.2 | 23.1 / 39.5 | 22.0 / 22.2 | 22.5 / 21.6 | not run |

Core c is showing signs of disturbance at 0.32A and is completely disrupted at 
0.33A. Core f showing disturbance at 0.33A.


### Temperature dependence
The switching threshold of a core is dependent on the temperature, with lower
currents needed at higher temps. This is compensated by either adjusting the 
overall current to match, or temperature stabilising the cores. 

To measure this, I made a very simple oven; a small cartridge heater taped to
the board, with a K-type thermocouple nearby, all covered with a little cardboard
enclosure. No active control, just drove the heater direct from a PSU in 0.5V increments
and let the temp stabilise before taking readings.

Setting this up meant I realised all the earlier measurements were assumed made 
at room temperature, about 25C, but with no heating the 
thermocouple measured about 36C, due to the warmth
of the board itself, with a quescent power dissipation of 700mW. With a fan blowing over 
the board and the enclosure removed, the temperature dropped to 32C.

{{< figure src="/images/oven.jpg" width="400" align="center">}}

Pretty clean data, given how crude the setup is.

{{< figure src="/images/tempco_knee.png" width="800" align="center">}}

A temperature coefficient of **0.77%/C**.

The core g threshold current is around 300mA at a temp of about 35C, which fits with the
detailed individual plot of half-select disturb above.



### Operating point
With the assumption that all earlier measurements were made at 35C, a half-select
current of 0.25A is fairly conservative, at 17% below the weakest cores disturb limit
of 0.30A. A 2us pulse, needed to get full flux,
also sets the cycle time for the memory. Assuming activation of X, allow for settle 
of sense amps of 1us, then Y held for 2us and sense capture,
followed by deselect, change dir, reselect, say 1.5us, then by a write/restore of 2us
activating X and Y together, then recovery, we're looking at about an 8us cycle time, 
125kHz.

Quite a steep temperature compensation curve though, and compensating at a single 
meaurement assumes that cores are all at the same temperature, not necessarily 
true at all. What about self-heating with a fast toggling core? Can that move 
the temp much? At worst case the toggling of one core could reach 250kHz. The flux 
swing in a magnetised core is about 40nV.s, energy is current times flux, so to flip at 500mA, 
thats 40e-9 * 500e-3 = 20nJ. At 250kHz, 
thats a power of 5mW. A rise of 10C would imply a thermal resistance to ambient 
of 2000C/W, and a shift of the knee threshold of about 8%, eating a lot of margin.
What is the actual thermal resistance? We can measure this with the rig too.

By running fast reversals and gradually decreasing pulse amplitude, we
will find the place where flips stop happening, the knee current, using the core itself
as a thermometer calibrated against the earlier measured values. I got Claude Code to
run a campaign to measure the thermal resistance in still air, and with a fan blowing
over the core. 

**Fan on against fan off**

| | Rise from switching | Core power | Core to surroundings |
|---|---|---|---|
| Still air | 6.5 °C | 8.6 mW | about 750 °C per watt |
| Fan over the core | 3.6 °C | 9.2 mW | about 400 °C per watt |

This is much less than expected from a core in air alone, and implies conduction 
along the wires. The switching on this run is more aggressive than the operating point, 
our 5mW worst case with these thermal resistances will produce a 3.8C core 
temperature rise, enough to move the knee
current by 3%, leaving plenty of margin even without forced cooling.



## Conclusion
Running this has been a lot of fun, and it looks like a pretty good basis to
design an actual memory plane. Of course, the next issue is how to make a reasonable 
amount of memory in a reasonable time. For a small computer that can do interesting 
things, we want, say 2kbytes, but thats 16384 cores to thread! Better work out
some labour-saving methods..

