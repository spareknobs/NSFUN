(
/*******************************************************************
S-COMP is an experiment inspired by the SSP workflow. The goal was to build a computer-assisted sound composition program that treats limitation as a creative resource, designed around three constraints:

- **Conversational:** Enforces a sequence of steps with iterative back-and-forth.

- **Semi-offline:** Excludes real-time sound synthesis and live knob tweaking.

- **SuperCollider-based:** Keeps the setup simple by reusing an environment students already know.


Following the original SSP workflow, the program is structured as a state machine that guides users through three stages: **GENERATE**, **POOL**, and **MOUNT**. It is driven by keyboard controls. No graphical user interface (GUI) is provided; menus and prompts are printed to the post window as text commands.
*******************************************************************/

// GLOBALS

// program states
~generate = 0;
~pool = 1;
~mount = 3;
~mount_series = 31;
~mount_alea = 32;
~mount_group = 33;
~mount_series_repeat = 35;
~mount_select_mask = 36;
~mount_set_dur_lo = 37;
~mount_set_dur_hi = 38;
~input = 4;
~generate_select_ugen = 11;
~generate_batch = 12;
~generate_select_mask = 13;
~generate_set_dur = 14;
~generate_set_nsegs = 15;

// command strings
~menu_gen = '>>> [N]ew | [B]atch | [U]gen | mas[K] | dur[C] | nse[G]s | [D]iscard | [P]ool | [M]ount ';
~menu_pool = '>>> [L]ist | 0...9 = listen | st[O]p | [D]iscard | [M]ount | [G]enerate ';
~menu_mount = '>>> [S]eries | [A]lea | mas[K] | dur[C] | [G]roup | [P]ool | [G]enerate';

~nsavedmax = 50;
~saved = Array.newClear(~nsavedmax);
~nsaved = 0;
~state = ~generate;
~idle_state = ~state;
~playing = false;
~cursound = -1;
~commands = ~menu_gen;
~input_buf = String.newClear;
~input_val = 0;
~input_valid = false;
~input_default = 0;  // value used when ENTER is pressed with no input
~nrepeats = 1;
~series_nsegs = 1;  // carries segment count between the two series input steps
~nchans = 2;
~chunkdur = 1;  // max Rendered sound chunk for each sound
~ugen_choice = -1;  // -1 = pick randomly among ~ugens; else index into ~ugens

// palette of Env curve shapes for the ssplike tendency masks.
// \hump / \dip are non-monotonic (rise-then-fall / fall-then-rise).
~mask_shapes = [\lin, \exp, \sin, \wel, -4, -2, 2, 4, \hump, \dip];
~mask_choice = -1;  // -1 = random shape per bound; else index into ~mask_shapes
~force_dur = -1;    // -1 = natural env length; else forced sound duration (s)
~nsegs_choice = -1; // -1 = random nsegs per sound; else fixed nsegs for ssplike

// SERIES chunk-length tendency masks: chunk durations (seconds) sweep across the
// series index via masks (short -> long etc), same logic as the ssplike masks.
~series_mask_choice = -1;   // -1 = random shape; else index into ~mask_shapes
~series_dur_lo = 0.001;     // low bound of the chunk-duration range (s)
~series_dur_hi = 0.05;       // high bound of the chunk-duration range (s)
~series_jitter = 0.1;      // per-chunk random jitter around the mask, as fraction

// UGENS (see ugen file)
~ugens = [
	\nliir,
	\ssplike,
	\rsgen,
];

// ENVELOPES
~envs = [
	[ Env.linen(0.0001, ~chunkdur - 0.0001, 0.0001)], [ Env.perc(0.05,1,curve:-4)], [ Env.perc(0.02,1,curve:-4)],
	[ Env.perc(0,1,curve:-4) ],  [ Env.perc(2,0.001,curve:4) ], [ Env.perc(1,0.001,curve:4) ],
	[ Env.perc(0.5,1,curve:4)],  [ Env.perc(1,0.001,curve:4)], [ Env.perc(2,0.001,curve:4) ],
	[ Env.triangle(2)],  [ Env.triangle(1)],  [ Env.triangle(1) ],
	[ Env.sine(0.5)],  [ Env.sine(1)],  [ Env.sine(0.5) ], [ Env.sine(3) ],
];


//***********************************************************************
// MAIN LOOP
Task({
	s.options.numAudioBusChannels(~nchans);
	s.waitForBoot({
		s.meter(0,2);
		s.scope();
		// 1. Prepare Buffers and Audio Bus
		~nbufs = ~nsavedmax;
		~bufs = Array.fill(~nbufs, {
			Buffer.alloc(s, s.sampleRate * ~chunkdur, 1)
		});
		~bus = Bus.audio(s, 1);
		~synthGroup = Group.new;

		// rec bus --> rec buffer
		SynthDef(\rec, { |inBus = 0, bufnum = 0|
			var input = In.ar(inBus, 1);
			RecordBuf.ar(input, bufnum, loop: 0, doneAction: 2);
		}).add;

		// rec bus ---> hw output (fan mono signal to both output channels)
		SynthDef(\monitor, { |inBus = 0|
			var input = InFeedback.ar(inBus, 1);
			Out.ar(0, input ! 2);
		}).add;

		this.executeFile(thisProcess.nowExecutingPath.dirname +/+ "ugens.scd");

		s.sync;

		this.executeFile(thisProcess.nowExecutingPath.dirname +/+ "aux.scd");

		~monitor = Synth.new( \monitor, [\inBus,~bus], ~synthGroup, 'addAfter');

		w = Window.new("keycatcher", Rect(100, 100, 200, 200)).front;

		~handleKey = {
			|view, char, modifiers, unicode, keycode|
			//			[char, keycode].postln;

			switch( ~state )

			//**************************************************************
			// STATE: GENERATE
			// [N]ew  |  [S]ave  |  [D]iscard |  st[O]p  |  [P]ool ';
			{ ~generate } {

				if ( char == $n, {
					">>> Generating sound...".post;
					p = ~make_params.value;
					p[\ugen].postln;
					~play_sound.value(p);
				}, {});

				if ( char == $b, {
					~state = ~generate_batch;
					">>> HOW MANY SOUNDS TO GENERATE? [default 10] ".postln;
					~prepare_for_input.value(10);
				}, {});

				if ( char == $u, {
					~state = ~generate_select_ugen;
					">>> SELECT UGEN:".postln;
					"    0 = RANDOM".postln;
					~ugens.do { |name, i| ("    " ++ (i + 1) ++ " = " ++ name).postln };
					">>> ENTER NUMBER: [default 0 = RANDOM] ".postln;
					~prepare_for_input.value(0);
				}, {});

				if ( char == $k, {
					~state = ~generate_select_mask;
					">>> SELECT SSP MASK SHAPE:".postln;
					"    0 = RANDOM".postln;
					~mask_shapes.do { |name, i| ("    " ++ (i + 1) ++ " = " ++ name).postln };
					">>> ENTER NUMBER: [default 0 = RANDOM] ".postln;
					~prepare_for_input.value(0);
				}, {});

				if ( char == $c, {
					~state = ~generate_set_dur;
					(">>> FORCE SOUND DURATION (s), 0 = natural, max " ++ ~chunkdur ++ " [default 0]: ").postln;
					~prepare_for_input.value(0);
				}, {});

				if ( char == $g, {
					~state = ~generate_set_nsegs;
					(">>> SSP NSEGS, 0 = random, max " ++ ~ssplikeMaxSegs ++ " [default 0]: ").postln;
					~prepare_for_input.value(0);
				}, {});

				if ( char == $o, {
					">>> STOP.".postln;
					~sound.free;
					postln('');
					postln(~commands);
				}, {});

				if ( char == $d, {
					// discard the last saved sound (frees its slot for reuse)
					if ( ~nsaved > 0, {
						~nsaved = ~nsaved - 1;
						~saved[~nsaved] = nil;
						">>> DISCARDED LAST. SAVED SOUNDS: ".post; ~nsaved.postln;
					}, {
						">>> NOTHING TO DISCARD.".postln;
					});
					postln('');
					postln(~commands);
				}, {});

				if ( char == $p, {
					~goto_pool.value;
				}, {});

				if ( char == $m, {
					~goto_mount.value;
				}, {});
			}
			//*************************************************************
			// STATE: POOL
			{ ~pool } {

				if ( char == $l, {
					">>> LIST: ".postln;
					for(0, ~nsaved-1) {
						arg i; i.post; post(" "); ~saved[i].postln;
					};
					// plot all saved buffers in one window
					if (~nsaved > 0, {
						var collected = Array.newClear(~nsaved);
						var count = 0;
						~nsaved.do { |i|
							~bufs[i].loadToFloatArray(action: { |data|
								collected[i] = data;
								count = count + 1;
								if (count == ~nsaved) {
									defer { collected.plot("saved sounds") };
								};
							});
						};
					});
					~goto_pool.value;
				}, {});

				if ( char == $r, {
					n = ~nsaved.rand;
					">>> RANDOM SOUND: ".post; n.postln;
					p = ~saved[n];
					a = Synth.new( u, p );
					~goto_pool.value;
				}, {});

				if ( ( keycode >= 18 ) && ( keycode < 27 ), {
					~cursound = keycode - 18;
					">>> PLAY SELECTED: ".post; ~cursound.postln;
					p = ~saved[~cursound];
					~sound = Synth.new( u, p );
					~goto_pool.value;
				}, {});

				if ( char == $x, {
					">>> STOP.".postln;
					~sound.free;
					~goto_pool.value;
				}, {});

				if ( char == $d, {
					">>> DISCARDING SOUND...".postln;
					~goto_pool.value;
				}, {});

				if ( char == $g, { ~goto_gen.value; }, {});
				if ( char == $m, { ~goto_mount.value; }, {});
			}

			//*****************************************************************
			// STATE: Mount
			// [S]eries = a random series (no repetition)
			// [A]lea  = a random bunch ( with repetition)
			// [G]roup
			// [P]ool
			{ ~mount } {

				if ( char == $s, {
					~state = ~mount_series;
					">>> HOW MANY SEGMENTS? [default 8] ".postln;
					~prepare_for_input.value(8);
				}, {});

				if ( char == $a, {
					~state = ~mount_alea;
					">>> HOW MANY SEGMENTS? [default 8] ".postln;
					~prepare_for_input.value(8);
				}, {});

				if ( char == $k, {
					~state = ~mount_select_mask;
					">>> SELECT SERIES CHUNK MASK SHAPE:".postln;
					"    0 = RANDOM shape".postln;
					~mask_shapes.do { |name, i| ("    " ++ (i + 1) ++ " = " ++ name).postln };
					("    " ++ (~mask_shapes.size + 1) ++ " = NO MASK (flat random dur)").postln;
					">>> ENTER NUMBER: [default 0 = RANDOM] ".postln;
					~prepare_for_input.value(0);
				}, {});

				if ( char == $c, {
					~state = ~mount_set_dur_lo;
					(">>> CHUNK DURATION MIN (s) [default " ++ ~series_dur_lo ++ "]: ").postln;
					~prepare_for_input.value(~series_dur_lo);
				}, {});

				if ( char == $g, { ~goto_gen.value; }, {});
				if ( char == $p, { ~goto_pool.value; }, {});

			}

			{ ~mount_select_mask } {
				v = ~input_val.asInteger;
				if ( v == 0, {
					~series_mask_choice = -1;
					">>> SERIES MASK: RANDOM shape".postln;
				}, {
					if ( v == (~mask_shapes.size + 1), {
						~series_mask_choice = -2;
						">>> SERIES MASK: NONE (flat random dur)".postln;
					}, {
						if ( (v >= 1) && (v <= ~mask_shapes.size), {
							~series_mask_choice = v - 1;
							">>> SERIES MASK: ".post; ~mask_shapes[~series_mask_choice].postln;
						}, {
							">>> INVALID CHOICE, keeping: ".post;
							case
								{ ~series_mask_choice == -2 } { "NONE".postln }
								{ ~series_mask_choice == -1 } { "RANDOM".postln }
								{ ~mask_shapes[~series_mask_choice].postln };
						});
					});
				});
				~goto_mount.value;
			}

			{ ~mount_set_dur_lo } {
				~series_dur_lo = ~input_val.max(0.0001);
				~state = ~mount_set_dur_hi;
				(">>> CHUNK DURATION MAX (s) [default " ++ ~series_dur_hi ++ "]: ").postln;
				~prepare_for_input.value(~series_dur_hi);
			}

			{ ~mount_set_dur_hi } {
				~series_dur_hi = ~input_val.max(~series_dur_lo);
				">>> CHUNK DURATION RANGE (s): ".post; ~series_dur_lo.post; " .. ".post; ~series_dur_hi.postln;
				~goto_mount.value;
			}

			// series flow: first ask segments, then ask how many repeats,
			// then render. The repeat count is now part of building a series.
			{ ~mount_series } {
				~series_nsegs = ~input_val;
				~state = ~mount_series_repeat;
				">>> HOW MANY REPEATS? [default 1] ".postln;
				~prepare_for_input.value(1);
			}

			{ ~mount_series_repeat } {
				~nrepeats = ~input_val.asInteger.max(1);
				">>> nrepeats set to ".post; ~nrepeats.postln;
				~render_series.value(~series_nsegs, 1.0);
			}

			{ ~generate_select_ugen } {
				v = ~input_val.asInteger;
				if ( v == 0, {
					~ugen_choice = -1;
					">>> UGEN: RANDOM".postln;
				}, {
					// list is shown 1-based; store as 0-based index if valid
					if ( (v >= 1) && (v <= ~ugens.size), {
						~ugen_choice = v - 1;
						">>> UGEN: ".post; ~ugens[~ugen_choice].postln;
					}, {
						">>> INVALID CHOICE, keeping: ".post;
						if (~ugen_choice < 0) { "RANDOM".postln } { ~ugens[~ugen_choice].postln };
					});
				});
				~goto_gen.value;
			}

			{ ~generate_set_dur } {
				v = ~input_val;
				if ( v <= 0, {
					~force_dur = -1;
					">>> DURATION: NATURAL (env length)".postln;
				}, {
					~force_dur = v.min(~chunkdur);
					">>> DURATION forced to ".post; ~force_dur.post; "s".postln;
				});
				~goto_gen.value;
			}

			{ ~generate_set_nsegs } {
				v = ~input_val.asInteger;
				if ( v <= 0, {
					~nsegs_choice = -1;
					">>> SSP NSEGS: RANDOM".postln;
				}, {
					~nsegs_choice = v.clip(1, ~ssplikeMaxSegs);
					">>> SSP NSEGS set to ".post; ~nsegs_choice.postln;
				});
				~goto_gen.value;
			}

			{ ~generate_select_mask } {
				v = ~input_val.asInteger;
				if ( v == 0, {
					~mask_choice = -1;
					">>> SSP MASK: RANDOM".postln;
				}, {
					// list is shown 1-based; store as 0-based index if valid
					if ( (v >= 1) && (v <= ~mask_shapes.size), {
						~mask_choice = v - 1;
						">>> SSP MASK: ".post; ~mask_shapes[~mask_choice].postln;
					}, {
						">>> INVALID CHOICE, keeping: ".post;
						if (~mask_choice < 0) { "RANDOM".postln } { ~mask_shapes[~mask_choice].postln };
					});
				});
				~goto_gen.value;
			}

			{ ~generate_batch } {
				v = ~input_val.asInteger;
				~state = ~generate;  // return to generate; batch runs in its own Task
				~commands = ~menu_gen;
				if ( v > 0, {
					~batch_generate.value(v);
				}, {
					">>> BATCH: nothing to do.".postln;
					postln(~commands);
				});
			}

			//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
			// waiting for numerical input
			{ ~input } {
				~collect_numeric_input.value(char, keycode);
				if (~input_valid, {
					~state = ~idle_state;
					~input_buf = String.newClear;
					// dispatch straight to the target state in this same event
					~handleKey.value(view, char, modifiers, unicode, keycode);
				},{});
			}

		};
		w.view.keyDownAction = ~handleKey;

		1.wait;
		postln('>>> READY.  ');
		postln('');
		~goto_gen.value;
	});
}).start;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// TEST TEST~
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

this.executeFile(thisProcess.nowExecutingPath.dirname +/+ "ugens.scd");

(
////////////////////////////////////////////////
// SSP with tendency masks
var nsegs = 500;
var nrepeats = 1;



~gen_ssplike.value(
    nsegs,
    -0.5,   // ampMin mask
    0.5,   // ampMax mask
	[5, 5, 5, 5000],             // durMin scalar
    [10, 10, 10, 15000],         // durMax ramp
    action: { |bufs| var ampBuf = bufs[0], durBuf = bufs[1];

	// read both buffers back to arrays and plot them stacked in one window
	ampBuf.loadToFloatArray(action: { |ampData|
		durBuf.loadToFloatArray(action: { |durData| });
	});

	// record the output so we can plot the interpolated signal too
	b = Buffer.alloc(s, s.sampleRate * 1, 1);
	{ RecordBuf.ar(In.ar(0, 1), b, loop: 0, doneAction: 2) }.play;
	x = Synth.new(\ssplike,
		[
			\gate, 1,
			\tscale, 1,
			\gain, 0.5,
			\pan, 0,
			\nsegs, nsegs,
			\shape, 1, // 2 is forbidden!
			\nrepeats, nrepeats,
			\ampBuf, ampBuf.bufnum,
			\durBuf, durBuf.bufnum
	] );
	// stash bufs for cleanup
	~testSsplikeBufs = bufs;
});
)

b.plot("ssplike output");
b.free;
~testSsplikeBufs.do { |b| b.free };


(
var nsegs = 430;
var nrepeats = 1;
~gen_ssplike.value( nsegs, -0.1, 0.1, 200, 5000, action: { |bufs|

	var ampBuf = bufs[0], durBuf = bufs[1];

	// read both buffers back to arrays and plot them stacked in one window
	ampBuf.loadToFloatArray(action: { |ampData|
		durBuf.loadToFloatArray(action: { |durData|
			defer {
				// buffer stores durs in seconds; show them in microseconds
			//	[ampData, durData * 1e6].plot("amps / durs (us)").superpose_(false);
			};
		});
	});

	// record the output so we can plot the interpolated signal too
	b = Buffer.alloc(s, s.sampleRate * 1, 1);
	{ RecordBuf.ar(In.ar(0, 1), b, loop: 0, doneAction: 2) }.play;
	x = Synth.new(\ssplike,
		[
			\gate, 1,
			\tscale, 1,
			\gain, 0.5,
			\pan, 0,
			\nsegs, nsegs,
			\shape, 1, // 2 is forbidden!
			\nrepeats, nrepeats,
			\ampBuf, ampBuf.bufnum,
			\durBuf, durBuf.bufnum
	] );
	// stash bufs for cleanup
	~testSsplikeBufs = bufs;
});
)

b.plot("ssplike output");
b.free;
~testSsplikeBufs.do { |b| b.free };


b = String.newClear;

b.size
