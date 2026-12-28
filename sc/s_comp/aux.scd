//*******************************************************************
// AUX FUNCTIONS

~goto_gen = {
	postln('');
	">>> GENERATE".postln;
	~state = ~generate;
	~commands = ~menu_gen;
	postln(~commands);

};

~goto_pool = {
	">>> POOL".postln;
	~state = ~pool;
	~commands = ~menu_pool;
	postln(~commands);
};

~goto_mount = {
	">>> MOUNT".postln;
	~state = ~mount;
	~commands = ~menu_mount;
	postln(~commands);
};

// suspend cur state and wait for input. `default` is used when the user presses
// ENTER without typing anything.
~prepare_for_input = { | default = 0 |
	~idle_state = ~state;
	~state = ~input;
	~input_valid = false;
	~input_default = default;
};

// function to input data, followed by enter key
~collect_numeric_input = { | char, keycode |
	if ( char.isDecDigit, {
		v = char.digit;
		~input_buf = ~input_buf ++ format("%", v);
		v.post; // echo
	},{});
	if ( keycode == 47, { // dot
		~input_buf = ~input_buf ++ '.';
		'.'.post; // echo
	},{});
	if ( keycode == 36, { // enter
		// empty input -> use the default supplied to ~prepare_for_input
		if ( ~input_buf.isEmpty, {
			~input_val = ~input_default;
			("(default " ++ ~input_default ++ ")").postln; // echo
		}, {
			~input_val = ~input_buf.asFloat;
			' '.postln; //echo
		});
		~input_valid = true;
	},{});
};


//*******************************************************************
// Render Functions

~render_alea = { | n, dscale |
	">>> RENDER ALEA... ".postln;
	Task({
		//~rec = Synth.new(\rec,[\inBus,~bus, \bufnum, ~bufs[~bufIdx]], ~synthGroup, 'addAfter');
		// when all synths inside ~synthGroup are freed, stop recording
		NodeWatcher.register(~synthGroup);
		~synthGroup.onFree({
			"All synths finished! Stopping recorder...".postln;
			~rec.free;
		});
		~nrepeats.do({
			n.do({
				'choosing rand sound: '.postln;
				r = ~nsaved.rand.asInt.postln;

				dscale.rand.wait;
			});
		});
		//~goto_mount.value; // back to main menu
	}).start;
};

~render_series = { | n, dscale |
	">>> RENDER SERIES... ".postln;
	Task({
		var nChunks = n;
		var totalChunks = nChunks * ~nrepeats;
		// chunk durations (seconds) per slot. ~series_mask_choice == -2 means NO
		// mask: every chunk is a flat random duration in [dur_lo, dur_hi]. Otherwise
		// a SINGLE tendency mask defines the center duration, sweeping dur_lo ->
		// dur_hi along the chosen curve (short -> long), and each chunk jitters
		// around that center by +/- ~series_jitter (fraction). Curve shape locked
		// via mount mas[K] or random.
		var noMask = ~series_mask_choice == -2;
		var pickShape, centerMask, chunkFramesArr;
		var offsets = Array.newClear(totalChunks);
		var totalFrames = 0;
		var result;
		var count = 0;
		// number of output channels; when > 1, each chunk is placed on a random
		// channel (silence on the others for its span). result is INTERLEAVED:
		// frame f, channel c lives at index f*nchans + c.
		var nchans = ~nchans.max(1).asInteger;
		// per-chunk channel assignment (random when multichannel, else 0)
		var chunkChans = Array.fill(totalChunks, { if (nchans > 1) { nchans.rand } { 0 } });

		if (noMask.not, {
			pickShape = if (~series_mask_choice < 0)
				{ ~mask_shapes.choose }
				{ ~mask_shapes[~series_mask_choice] };
			// single center tendency built in normalized 0..1 space along the curve;
			// it is mapped to seconds exponentially below so that equal steps of the
			// mask give equal ratios of duration. Duration is perceived ~log, so a
			// linear-in-seconds mask barely visits the short end -> few short chunks.
			// Exp mapping spreads short and long chunks evenly by perception.
			centerMask = ~shaped_mask.value(0, 1, pickShape, 48);
		}, {});
		// pick a duration (in frames) for every chunk slot up front
		chunkFramesArr = Array.fill(totalChunks, { |k|
			var dur;
			if (noMask, {
				// flat random, but drawn in the LOG domain -> even density of shorts
				dur = rrand(0, 1).linexp(0, 1, ~series_dur_lo, ~series_dur_hi);
			}, {
				var pos = if (totalChunks > 1) { k / (totalChunks - 1) } { 0 };
				// normalized center from the mask, then exp-map to the dur range
				var normC = ~ssplike_maskAt.value(centerMask, pos).clip(0, 1);
				var center = normC.linexp(0, 1, ~series_dur_lo, ~series_dur_hi);
				// proportional jitter around the center, clamped to the range
				dur = (center * (1 + rrand(~series_jitter.neg, ~series_jitter)))
					.clip(~series_dur_lo, ~series_dur_hi);
			});
			(s.sampleRate * dur).asInteger.max(1)
		});

		totalChunks.do { |k|
			offsets[k] = totalFrames;   // offsets are in FRAMES (not samples)
			totalFrames = totalFrames + chunkFramesArr[k];
		};
		result = FloatArray.newClear(totalFrames * nchans);

		~nrepeats.do { |rep|
			nChunks.do { |i|
				var slot = (rep * nChunks) + i;
				var chunkFrames = chunkFramesArr[slot];
				var writeOffset = offsets[slot];       // frame offset in the series
				var ch = chunkChans[slot];             // target channel for this chunk
				// cycle through saved sounds when nChunks exceeds ~nsaved
				~bufs[i % ~nsaved].loadToFloatArray(action: { |data|
					// randomly pick a start frame so the chunk stays within the sound
					var maxStart = (data.size - chunkFrames).max(0);
					var startFrame = maxStart.rand.asInteger;
					var chunk = data.copyRange(startFrame, startFrame + chunkFrames - 1);
					// apply fade in/out envelope so chunk starts and ends at zero
					var fadeLen = (chunkFrames * 0.1).asInteger.max(1);
					fadeLen.do { |j|
						var amp = j / fadeLen;
						chunk[j] = chunk[j] * amp;
						chunk[chunk.size - 1 - j] = chunk[chunk.size - 1 - j] * amp;
					};
					// write the mono chunk into the interleaved result on channel ch:
					// dest index = (writeOffset + j) * nchans + ch
					chunk.do { |sample, j|
						result[((writeOffset + j) * nchans) + ch] = sample;
					};
					count = count + 1;
					if (count == totalChunks) {
						// all chunks collected — load into a new nchans-channel buffer
						Buffer.loadCollection(s, result, nchans, action: { |b|
							defer {
								(">>> SERIES: " ++ totalChunks ++ " chunks ( repeats: " ++ ~nrepeats ++ " x chunks: " ++ nChunks ++ "), " ++ (totalFrames / s.sampleRate) ++ "s, " ++ nchans ++ " ch").postln;
								(">>> chunk mask: " ++ (
									case
										{ ~series_mask_choice == -2 } { "NONE (flat random)" }
										{ ~series_mask_choice == -1 } { "RANDOM shape" }
										{ ~mask_shapes[~series_mask_choice] }
								) ++ ", range (s): " ++ ~series_dur_lo ++ " .. " ++ ~series_dur_hi ++ ", jitter: " ++ ~series_jitter).postln;
								(">>> chunk durations (s): " ++ (chunkFramesArr / s.sampleRate).round(0.0001)).postln;
								if (nchans > 1, {
									(">>> chunk channels: " ++ chunkChans).postln;
								}, {});
								//b.plot("series");
								// save the rendered series to a wav on the Desktop. Filename
								// includes channel count + a date-time stamp so renders don't
								// overwrite (e.g. ssp_series_8ch_20260923_142530.wav).
								~seriesPath = ("~/Desktop/ssp_series_" ++ nchans ++ "ch_"
									++ Date.getDate.stamp ++ ".wav").standardizePath;
								b.write(~seriesPath, "wav", "int24");
								(">>> SAVED: " ++ ~seriesPath).postln;
								// play the nchans-channel buffer (frees itself at end). For
								// mono, fan to both speakers; for multichannel, play channels
								// straight out to hardware outs 0..nchans-1.
								{
									var sig = PlayBuf.ar(nchans, b, BufRateScale.kr(b), doneAction: Done.freeSelf);
									if (nchans == 1) { sig ! 2 } { sig };
								}.play;
								~goto_mount.value; // back to main menu
							};
						});
					};
				});
			};
		};
	}).start;
};

//***********************************************************************
// Build a fresh randomized param dict for the currently selected/random ugen.
// Build a random tendency-mask array (npts control points) with each point in
// [lo, hi]. Used to shape ~ssplike amp/dur bounds across the segment index.
~rand_mask = { | lo, hi, npts = 3 |
	Array.fill(npts.max(1), { rrand(lo, hi) });
};

// Build a shaped mask array of `size` values going from `start` to `end` along
// a curve. `shape` is an Env curve spec: \lin, \exp, \sin, \wel, \sqr, \cub, or
// a number (0 = linear, <0 ease-in, >0 ease-out). Note \exp requires start/end
// to be strictly positive and same sign; use a numeric curve for signals that
// cross zero.
// Two extra NON-monotonic shapes are SYMMETRIC arcs (half-sine style) that
// return to where they started, so there is no net rise/fall:
//   \hump = low -> high peak -> low   (rises to the peak, falls back)
//   \dip  = high -> low trough -> high (falls to the trough, rises back)
// low/high are taken from the two endpoints (min/max of start,end).
~shaped_mask = { | start, end, shape = \lin, size = 16 |
	var env;
	if (shape == \hump) {
		var lo = min(start, end), hi = max(start, end);
		env = Env([lo, hi, lo], [1, 1], \sin);   // low -> peak -> low
	} {
		if (shape == \dip) {
			var lo = min(start, end), hi = max(start, end);
			env = Env([hi, lo, hi], [1, 1], \sin);   // high -> trough -> high
		} {
			env = Env([start, end], [1], shape);
		};
	};
	env.discretize(size.max(2));
};

// pick the mask shape: locked (~mask_choice) or a random one from the palette.
// `allowExp` = false forces \exp -> \lin for signals that cross zero (amps).
~pick_mask_shape = { | allowExp = true |
	var shape = if (~mask_choice < 0)
		{ ~mask_shapes.choose }
		{ ~mask_shapes[~mask_choice] };
	if ((shape == \exp) && allowExp.not) { shape = \lin };
	shape;
};

// pick two endpoints in [lo, hi] that are guaranteed WIDE apart, in a random
// direction (rising or falling). `minSpanFrac` = minimum span as a fraction of
// the full range (0..1). Each endpoint is drawn near opposite ends so masks
// actually sweep instead of collapsing to near-static ramps.
~wide_endpoints = { | lo, hi, minSpanFrac = 0.8 |
	var range = hi - lo;
	var span = rrand(minSpanFrac, 1.0) * range;   // how far the two ends are apart
	var lowStart = rrand(lo, hi - span);           // low endpoint of the span
	var a = lowStart, b = lowStart + span;         // the two endpoints, a < b
	if (0.5.coin) { [a, b] } { [b, a] };           // random direction
};

~make_params = {
	var u = if (~ugen_choice < 0)
		{ ~ugens[~ugens.size.rand] }
		{ ~ugens[~ugen_choice] };
	// shaped tendency masks for the ssplike amp/dur bounds. Each mask ramps from a
	// random start to a random end along a curve (locked via mas[K] or random per
	// bound); the array is interpolated across the segment index by ~gen_ssplike.
	// amp masks disallow \exp because amps cross zero. Endpoints are picked WIDE
	// apart (via ~wide_endpoints) so masks sweep instead of staying static.
	var res = 24;  // mask resolution (points along the curve)
	var ampLoEnds = ~wide_endpoints.value(-0.8, -0.001);
	var ampHiEnds = ~wide_endpoints.value(0.001, 0.8);
	var durLoEnds = ~wide_endpoints.value(2, 500);
	var durHiEnds = ~wide_endpoints.value(10, 5000);
	var ampLoMask = ~shaped_mask.value(ampLoEnds[0], ampLoEnds[1], ~pick_mask_shape.value(false), res);
	var ampHiMask = ~shaped_mask.value(ampHiEnds[0], ampHiEnds[1], ~pick_mask_shape.value(false), res);
	var durLoMask = ~shaped_mask.value(durLoEnds[0], durLoEnds[1], ~pick_mask_shape.value(true), res);
	var durHiMask = ~shaped_mask.value(durHiEnds[0], durHiEnds[1], ~pick_mask_shape.value(true), res);
	// force sound duration by time-scaling the envelope. ~envs[0] has a nominal
	// total of ~chunkdur seconds, so tscale = wanted/chunkdur. Clamp to chunkdur
	// because the record buffers are only ~chunkdur long.
	var tscale = if (~force_dur > 0)
		{ (~force_dur.min(~chunkdur)) / ~chunkdur }
		{ 1 };
	// params common to every ugen (gate, tscale, gain, chan, env are in all defs)
	var p = Dictionary.newFrom(
		[
			\ugen, u,
			\env, ~envs[0],
			\tscale, tscale,
			\chan, ~bus,
			\gain, 1,
			\fadeTime, 0.1,
	]);
	// ugen-specific params: only args that exist in the SynthDef are set, so
	// Synth.new does not warn about unknown parameters.
	case
	{ u == \nliir } {
		p.putAll(Dictionary.newFrom([
			\a1, rrand(-2.0, 0.0),
			\a2, rrand(0.0, 1.0),
			\m1, 1.rrand(8),
			\m2, 1.rrand(16),
			\fun, 0.rrand(9),
			\sgain, rrand(0.0, 1.0),
			\trigrate, exprand(0.1, 4.0),
		]));
	}
	{ u == \rsgen } {
		p.putAll(Dictionary.newFrom([
			\rdur, rrand(2.0, 16.0),
			\a, exprand(200, 4000),
			\am, rrand(0, 2000),
			\ival, rrand(10.0, 40.0),
			\ivalm, rrand(0.0, 20.0),
			\ar, exprand(0.1, 10.0),
			\vr, exprand(0.1, 10.0),
		]));
	}
	{ u == \ssplike } {
		p.putAll(Dictionary.newFrom([
			\pan, rrand(-1.0, 1.0),
			\nrepeats, 1.rrand(4),
			\shape, [1, 3, 4, 6, 7].choose,  // lin, sine, welch, squared, cubed. 2 (exp) is forbidden!
			\nsegs, if (~nsegs_choice > 0) { ~nsegs_choice } { 32.rrand(1000) },
			// generator-only params (consumed and removed by ~render_one)
			\ampMin, ampLoMask,
			\ampMax, ampHiMask,
			\durMin, durLoMask,
			\durMax, durHiMask,
		]));
	};
	p;
};

// Render + record + auto-save a single sound. MUST be called from inside a
// Routine/Task (it waits on Conditions and node completion). Returns true if a
// sound was rendered, false if the pool was full. Used by ~play_sound (single)
// and ~batch_generate (looped sequentially).
~render_one = { | p |
	var rendered = false;
	// pool is full: refuse to generate (recording would index ~bufs out of range)
	if ( ~nsaved >= ~nsavedmax, {
		">>> POOL FULL (".post; ~nsavedmax.post; " sounds). Discard some before generating more.".postln;
	}, {
		var ssplikeBufs;
		">>> RENDER SOUND... ".postln;

		// \ssplike builds its breakpoint data lang-side at instance time so the
		// generation rule can depend on args. Generate the values, load them into
		// two buffers, and pass the bufnums as \ampBuf / \durBuf. nsegs/nrepeats
		// stay as synth args; the scalar min/max params are dropped afterwards.
		if ( p[\ugen] == \ssplike, {
			var cond = Condition.new;
			~gen_ssplike.value(
				p[\nsegs] ? 32,
				p[\ampMin] ? -0.1, p[\ampMax] ? 0.1,
				p[\durMin] ? 1000, p[\durMax] ? 100000,
				action: { |bufs| ssplikeBufs = bufs; cond.unhang; }
			);
			cond.hang;  // wait until both buffers are loaded on the server
			p[\ampBuf] = ssplikeBufs[0].bufnum;
			p[\durBuf] = ssplikeBufs[1].bufnum;
			// drop the generator-only params (not real synth args)
			[\ampMin, \ampMax, \durMin, \durMax].do { |k| p.removeAt(k) };
		}, {});

		// workaround to manage Env which is an array
		~args = p.asPairs.collect { |item|
			if (item.isKindOf(Env)) { item.asArray } { item }
		};
		~rec = Synth.new(\rec, [\inBus, ~bus, \bufnum, ~bufs[~nsaved]], ~synthGroup, \addAfter);
		~sound = Synth.new( p[\ugen], ~args, ~synthGroup ).waitForFree;
		// free the ssplike data buffers now that the synth has ended
		if ( ssplikeBufs.notNil, { ssplikeBufs.do { |b| b.free } }, {});
		// auto-save every generated sound (recording already went to ~bufs[~nsaved])
		~saved[~nsaved] = p;
		~nsaved = ~nsaved + 1;
		">>> SAVED SOUNDS: ".post; ~nsaved.postln;
		rendered = true;
	});
	rendered;
};

~play_sound = { | p |
	Task({
		~render_one.value(p);
		postln('');
		postln(~commands);
		~done = true;
	}).start;
};

// Generate n sounds back-to-back, each rendered + auto-saved sequentially.
// Stops early if the pool fills. Uses freshly randomized params per sound.
~batch_generate = { | n |
	Task({
		var made = 0;
		">>> BATCH: generating ".post; n.post; " sounds...".postln;
		block { |break|
			n.do {
				var p = ~make_params.value;
				if ( ~render_one.value(p).not, { break.value }, { made = made + 1 });
			};
		};
		">>> BATCH DONE: ".post; made.post; " generated. TOTAL SAVED: ".post; ~nsaved.postln;
		postln('');
		postln(~commands);
		~done = true;
	}).start;
};
