NSFUN - A collection of algorithms for sound synthesis, (mostly) written for the Supercollider Language

This repository stems from the research project: *From Sonology’s Heritage to Future Pedagogies: Non-standard, Unconventional, ‘Heretical’ Sound Synthesis in Computer Music Education*
, Lectorate "Music, Information & Society", Royal Conservatory in The Hague.

More info here: [link]

## Building the UGens

The server plugins live in `lib/plugins`. To build and install them:

```
cd lib
cmake -B build -S . -DSC_PATH="/path/to/supercollider" -DCMAKE_INSTALL_PREFIX="$HOME/Library/Application Support/SuperCollider/Extensions"
cmake --build build --config Release --target install
```

Then recompile the class library and reboot the server.

## UGens

Each UGen has a full SuperCollider help file (`lib/plugins/<Name>/<Name>.schelp`) with arguments and examples. Short summaries follow.

### NLIIR - "bended" IIR oscillator

A second-order IIR recurrence with a nonlinear map in the feedback loop. The basic linear form is:

```
y[n] = x[n] + a1 * y[n - m1] + a2 * y[n - m2]
```

With a nonlinear map (e.g. sin) applied to the feedback sum, as in:

```
y[n] = x[n] + sin( a1 * y[n - m1] + a2 * y[n - m2] )
```

The delay lengths `m1` and `m2` (1 to 2047 samples, modulatable) let it work both as a resonator (`m1=1`, `m2=2`, with `a1 = 2 r cos(2π f / sr)`, `a2 = -r²`) and as a kind of nonlinear delay network with longer delays. The `function` argument (modulatable) picks the feedback equation:

| function | name | equation |
|---|---|---|
| 0 | sin | `x + sin( a1 y[n-m1] + a2 y[n-m2] )` |
| 1 | cos | `x + cos( a1 y[n-m1] + a2 y[n-m2] )` |
| 2 | tan | `x + tan( a1 y[n-m1] + a2 y[n-m2] )`, output divided by `g` |
| 3 | tanh | `x + tanh( a1 y[n-m1] + a2 y[n-m2] )` |
| 4 | sincos | `x + a1 sin( y[n-m1] ) + a2 cos( y[n-m2] )` |
| 5 | cossin | `x + a1 cos( y[n-m1] ) + a2 sin( y[n-m2] )` |
| 6 | sincos2 | `x + sin( a1 y[n-m1] ) + cos( a2 y[n-m2] )` |
| 7 | cossin2 | `x + sin( a1 y[n-m1] ) + cos( a2 y[n-m2] )` |
| 8 | sintan | `x + a1 sin( y[n-m1] ) + a2 tan( y[n-m2] )` |
| 9 | sincostan | `x + sgain ( a1 sin( y[n-m1] ) + a2 cos( y[n-m2] ) ) + tgain tan( a1 y[n-m1] + a2 y[n-m2] )` |

Other arguments: `in` (excitation, audio rate; use `DC.ar` for constants), `g` (gain divisor for the tan mode), `sgain` / `tgain` (function 9 only) and `init` (initial value of the whole history buffer, read at synth creation). `a1` is clipped to [0, 10] and `a2` to [-10, 0]. Post-processing with `LeakDC` and `Limiter` is recommended.

```supercollider
{
	var r = 0.99999 * [1, 0.9];
	var a1 = 2 * r * cos(2pi * 100 / SampleRate.ir());
	var a2 = -1 * (r * r);
	var out = NLIIR.ar(DC.ar(1), a1: a1, a2: a2, function: 2, g: 1000);
	Limiter.ar(LeakDC.ar(out) * 0.1, 0.9, 0.01);
}.play;
```

### RSGen - recursive sequence generator

Generates audio by iterating a self-indexing recurrence over a buffer of `M = sampleRate * dur` samples (capped at 10 s):

```
y[n] = y[ wrap( int(y[n-3] - a), 0, M-1 ) ] + y[ wrap( n - int(y[n-2]), 0, M-1 ) ]
```

It is a sort-of combination of FM synthesis with feedback and Hofstadter's nested recurrences: the fixed look-backs of those integer sequences are replaced by the signal's own floating-point values, and all indices wrap modulo M. The result is deterministic, self-similar, and its timbre is controlled by `a` and `ival` (the initial value seeding the buffer).

Arguments: `in` (normally 0; the position when `drive: 1`), `dur`, `a`, `ival`, `gate` (a rising edge resets the sequence), `loop` (1 = ping-pong through the buffer) and `drive` (1 = the input signal in [0, 1] sets the buffer index directly, to scrub through the sequence).

```supercollider
{
	var gate = Impulse.kr(1/8);
	var out = RSGen.ar(in: 0, dur: 8, a: 2000, ival: 21, gate: gate);
	out = LeakDC.ar(out) * EnvGen.ar(Env.linen(0.05, 7.9, 0.05), gate);
	Limiter.ar(out, 0.9, 0.1).dup;
}.play;
```

### FISGen - functional iteration synthesis

After Agostino Di Scipio's *functional iteration synthesis* (see Di Scipio, "The Synthesis of Environmental Sound Textures by Iterated Nonlinear Functions, and its Ecological Relevance to Perceptual Modeling", Journal of New Music Research, 2002). For every output sample a nonlinear map is applied `niters` times to the initial value `x`, with control parameter `r`, and the result is the output:

| function | map |
|---|---|
| 0 | sine: `x = sin( r x )` (original version, as in Di Scipio)|
| 1 | parabolic: `x = r x x` |
| 2 | tanh: `x = tanh( r x )` |
| 3 | logistic: `x = r x (1 - x)` |

Arguments: `in` (the initial value `x`, audio rate), `in2` (the parameter `r`, audio rate), `niters` (0 to 1000), `gain` and `function`. Both inputs are usually modulated by noise or oscillators.

```supercollider
{
	var x = LFNoise2.ar(500).range(-1, 1);
	var r = LFNoise2.ar(800.dup).range(1, 2.7);
	var out = FISGen.ar(x, r, niters: 8, gain: 0.5, function: 0);
	Limiter.ar(HPF.ar(LeakDC.ar(out), 100), 0.95, 0.01);
}.play;
```

## SuperCollider Examples

See `sc/` for some examples, or the relative help and test files in each plugin folder

## Web Audio Demos

The `webaudio/` folder contains browser versions of two of the algorithms, built on the Web Audio API with AudioWorklets and no dependencies:

- `nliir.html`: the NLIIR "bended" IIR oscillator, with a scope and preset recall:
  https://spareknobs.github.io/NSFUN/nliir.html
  
- `rsgen.html`: the RSGen recurrent sequence generator, with an index-position meter and preset recall.
  https://spareknobs.github.io/NSFUN/rsgen.html
  
You can access them from the menu page at: https://spareknobs.github.io/NSFUN/ Click Play on a page to start audio.

To run them locally, AudioWorklets need a web server (they do not load from `file://`):

```
cd webaudio
python3 -m http.server 8000
```

Then open `http://localhost:8000/`. When served from `localhost`, the pages also show the preset authoring controls (save, delete, export JSON). Exported presets go in `webaudio/nliir-presets.json` and `webaudio/rsgen-presets.json`.


## AI Disclosure

This repository uses some **AI-assisted development**.

- **Scope:** Code refactoring and assistance in debugging and testing. Porting of C++ code to WebAudio. Review and rewrite parts of the documentation for clarity and grammar
- **Tools / models:** `Kiro` 
  
