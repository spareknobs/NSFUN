postln(" ");
postln('>> INIT UGENS... ');

SynthDef(\nliir, {
	arg gate=1, tscale=1,  gain=1, chan=0, trigrate=0.5, a1= -1.9, a2=0.9,m1=1,m2=2,fun=0,sgain=0;
	var envctl = \env.kr(Env.newClear(4).asArray);
	var env = EnvGen.ar(envctl, gate, gain, timeScale:tscale, doneAction:Done.freeSelf);
	var out = NLIIR.ar( DC.ar(1), a1:a1, a2:a2, m1:m1, m2:m2,
		function:fun,g:100,sgain:sgain,tgain:0.01 );
	out = out * 0.1;
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.1) * 0.5 * env;
	OffsetOut.ar(chan, out);
}).add;

SynthDef(\rsgen, {
	arg gate=1, tscale=1, gain=0.5, chan=0, rdur=8, a=2000, am=0, ival=21, ivalm=0, ar=0,vr=0;
	var out, out2;
	var envctl = \env.kr(Env.newClear(4).asArray);
	var env = EnvGen.ar(envctl, gate, gain, timeScale:tscale, doneAction:Done.freeSelf);
	var amod = LFNoise1.kr(ar).range( a, a + am);
	var vmod = LFNoise1.kr(vr).range( ival, ival + ivalm );
	out = RSGen.ar( in:0, dur:rdur, a:amod, ival:vmod, gate:1 );
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
		thresh: 0.7,
		slopeBelow: 1,
		slopeAbove: 0.25,
		clampTime:  0.001,
		relaxTime:  0.01,
		mul: 2
	);
	out = Limiter.ar(out,0.9,0.1) * env;
	OffsetOut.ar(chan, out);
}).add;


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
/* SSP-like ugen

The breakpoint arrays are generated lang-side (see ~gen_ssplike)
and passed in as amps and durs args, so the generation rule can be arbitrary language code driven by instance args.

*/


// max number of segments the control arrays can hold.
~ssplikeMaxSegs = 1024;

SynthDef(\ssplike, {
	// nsegs = how many of the allocated slots to actually use (runtime arg).
	arg gate=1, tscale=1, gain=0.5, chan=0, pan=0, nrepeats=1, nsegs=32, shape=1;
	// amplitude breakpoints and segment durations (microseconds)
	var ampBuf = \ampBuf.kr(-1);
	var durBuf = \durBuf.kr(-1);
	var out;
	var total = nsegs * nrepeats;

	// index streams: 0,1,..,nsegs-1, 0,1,.. wrapping within [0, nsegs), for a
	// total of nsegs*nrepeats steps. Window length is nsegs and nrepeats is fully
	// decoupled from buffer size, so nrepeats can be arbitrarily large (periodic
	// waveforms). Each Dbufrd gets its own index stream (no shared/nested DUGen).
	// Durations are stored in the buffer already in SECONDS, so nothing is done to
	out = DemandEnvGen.ar(
		level: Dbufrd(ampBuf, Dseries(0, 1, total) % nsegs, loop: 1),
		dur: Dbufrd(durBuf, Dseries(0, 1, total) % nsegs, loop: 1),
		shape: shape,      // linear interpolation between breakpoints
		gate: 1,
		doneAction:Done.freeSelf
	);
//	out = LeakDC.ar(out);
	out = Pan2.ar(out, pan);
//	out = Limiter.ar(out, 0.9, 0.1);
	OffsetOut.ar(chan, out);
}).add;

// read a tendency-mask bound at normalized position pos (0..1).
// bound can be a scalar (constant mask) or an array of breakpoints that is
// linearly interpolated across the segment index.
~ssplike_maskAt = { |bound, pos|
	if (bound.isNumber) {
		bound
	} {
		// array: map pos in [0,1] onto [0, size-1] and linearly interpolate
		var arr = bound.asArray;
		if (arr.size == 1) {
			arr[0]
		} {
			var x = pos.clip(0, 1) * (arr.size - 1);
			var i0 = x.floor.asInteger;
			var i1 = (i0 + 1).min(arr.size - 1);
			var f = x - i0;
			arr[i0].blend(arr[i1], f)
		}
	};
};

// lang-side generator for \ssplike breakpoint data. Runs at instance time so the
// rule can depend on args. Uses TENDENCY MASKS for amp and dur bounds: each of
// ampMin/ampMax/durMin/durMax may be a scalar (constant across all segments) OR
// an array of values, which is linearly interpolated across the segment index.
// For each segment the value is drawn uniformly between the interpolated min and
// max at that position, so the random field is shaped by the masks.
// Generates nsegs values, loads them into two buffers (amp buf, dur buf) and calls
// action.([ampBuf, durBuf]) once both are ready on the server. The synth reads the
// first nsegs frames of each buffer; caller is responsible for freeing the buffers
// (e.g. when the synth ends).
~gen_ssplike = { |nsegs=32, ampMin= -0.1, ampMax=0.1, durMin=1000, durMax=100000, action|
	var n = nsegs.clip(1, ~ssplikeMaxSegs).asInteger;
	var amps = Array.fill(n, { |i|
		var pos = if (n > 1) { i / (n - 1) } { 0 };
		var lo = ~ssplike_maskAt.value(ampMin, pos);
		var hi = ~ssplike_maskAt.value(ampMax, pos);
		rrand(lo, hi)
	});
	// durations generated in microseconds, stored in the buffer in SECONDS so the
	// def feeds them straight into DemandEnvGen with no arithmetic on the DUGen.
	var durs = Array.fill(n, { |i|
		var pos = if (n > 1) { i / (n - 1) } { 0 };
		var lo = ~ssplike_maskAt.value(durMin, pos);
		var hi = ~ssplike_maskAt.value(durMax, pos);
		rrand(lo, hi) * 1e-6
	});
	var ampBuf, durBuf, loaded = 0;
	var onLoad = { loaded = loaded + 1; if (loaded == 2) { action.value([ampBuf, durBuf]) } };
	ampBuf = Buffer.loadCollection(s, amps, 1, { onLoad.value });
	durBuf = Buffer.loadCollection(s, durs, 1, { onLoad.value });
};
