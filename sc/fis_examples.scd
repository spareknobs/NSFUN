/*
FISGen: some examples.
*/

(
SynthDef(\fis_01, {
	arg out=0, rrate=10000, xrate=701.721, rr1=0.84,
	xmin=0.0005, xmax=0.895, niters=4, fun=0,
	cutup=19770, cutdown=10;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	sig = FISGen.ar(x, r, niters, gain:1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out * 0.1, sig);
}).play;
);


(
SynthDef(\fis_02, {
	arg out=0, rrate=433.527, xrate=11.753, rr1=1.229,
	xmin=(-0.132), xmax=1.229, niters=7,
	cutup=20000, cutdown=2000;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	sig = FISGen.ar(x, r, niters, gain:20);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.05);
	Out.ar(out, sig);
}).play;
);

(
SynthDef(\fis_03, {
	arg out=0, rrate=500, xrate=80, rr1=1.0, xmin=0.01, xmax=1.0, niters=8, fun=0,
	cutup=20000, cutdown=10;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	sig = FISGen.ar(x, r, niters, gain:2, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// more rain
(
SynthDef(\fis_04, {
	arg out=0, rrate=10000, xrate=305.219, rr1=0.886,
	xmin=(-0.386), xmax=1.846, niters=10, fun=2,
	cutup=23000, cutdown=10;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	sig = FISGen.ar(x, r, niters, gain:1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// 05
(
SynthDef(\fis_05, {
	arg out=0, rrate=160198, xrate=16.784, rr1=0.078,
	xmin=0.016, xmax=1.698, niters=7, fun=3,
	cutup=20900, cutdown=10;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	sig = FISGen.ar(x, r, niters, gain:2, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.8, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// 06 periodic driven
(
SynthDef(\fis_06, {
	arg out=0, rrate=200, xrate=200, xmin=(-1), xmax=1, niters=3, fun=0,
	cutup=20000, cutdown=10;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFTri.ar(xr).range(xmin, xmax);
	r = LFNoise1.ar(rr).range(0.1, 2);
	sig = FISGen.ar(x, r, niters, gain:0.1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// 07
(
SynthDef(\fis_07, {
	arg out=0, rrate=89.947, xrate=31.746,
	xmin=(-2.778), xmax=2.397, niters=3, fun=0,
	cutup=23019, cutdown=5;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFTri.ar(xr).range(xmin, xmax);
	r = LFNoise1.ar(rr).range(0.1, 2);
	sig = FISGen.ar(x, r, niters, gain:0.1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// 08
(
SynthDef(\fis_08, {
	arg out=0, rrate=820.106, xrate=37.037,
	xmin=(-1.349), xmax=0.27, niters=15, fun=0,
	cutup=1737, cutdown=5;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFTri.ar(xr).range(xmin, xmax);
	r = LFNoise1.ar(rr).range(0.1, 2);
	sig = FISGen.ar(x, r, niters, gain:0.1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);


// 09
(
SynthDef(\fis_09, {
	arg out=0, rrate=126.984, xrate=60,
	xmin=(-1.032), xmax=0.365, niters=3, fun=3,
	cutup=21885, cutdown=5;
	var x, r, sig;
	var rr = rrate.dup(2);
	var xr = xrate.dup(2);
	x = LFTri.ar(xr).range(xmin, xmax);
	r = LFNoise1.ar(rr).range(0.1, 2);
	sig = FISGen.ar(x, r, niters, gain:0.1, function:fun);
	sig = LeakDC.ar(sig);
	sig = HPF.ar(sig, cutdown);
	sig = LPF.ar(sig, cutup);
	sig = Limiter.ar(sig, level:0.9, dur:0.01);
	Out.ar(out, sig);
}).play;
);

