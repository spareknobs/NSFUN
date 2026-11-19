
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// RSGen
// Recurrent Sequences
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


// first boot the server
(
s.reboot;
s.meter(0,2);
s.scope(2);
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\buzzes, {
	arg gain=0, chan=0, dur=8, a=1111, ival=211;
	var gate = Impulse.kr(0.2);
	var out = RSGen.ar( in: 0, dur: dur, a: a,ival: ival, gate: gate);
	var env = EnvGen.ar(Env.linen(0.05, dur-0.1, 0.05), gate);
	out = LeakDC.ar(out) * env;
	out = Compander.ar(out, out,
        thresh: 0.1,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.9,0.1) * 0.5;
	Out.ar(chan, out.dup);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\pulses, {
	arg gain=0, chan=0, dur=8, a=1000, ival=25;
	var gate = Impulse.kr(1/dur);
	var out = RSGen.ar( in: 0, dur: dur, a: a,ival: ival,gate: gate);
	var env = EnvGen.ar(Env.linen(0.05, dur-0.1, 0.05), gate);
	out = LeakDC.ar(out) * env;
	out = Compander.ar(out, out,
        thresh: 0.1,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.9,0.1) * 0.5;
	Out.ar(chan, out.dup);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metallic, {
	arg gain=0, chan=0, dur=5, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var out = RSGen.ar( in: 0, dur: dur, a: a,ival: ival,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: a+1,ival: ival+1,gate: gate);
	var env = EnvGen.ar(Env.linen(0.01, dur-0.2, 0.1), gate);
	out = LeakDC.ar([out,out2]) * env;
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * 2;
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metal_mod, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var am = LFNoise1.kr(1).range( a, a+500 );
	var out = RSGen.ar( in: 0, dur: dur, a: am,ival: ival,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: am+1,ival: ival+1,gate: gate);
	var env = EnvGen.ar(Env.linen(0.01, dur-0.2, 0.1), gate);
	out = LeakDC.ar([out,out2]) * env;
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * 2;
	Out.ar(chan, out);
}).play;
)

(
SynthDef(\metal_mod_loop, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var am = LFNoise1.kr(1).range( a, a+500 );
	var out = RSGen.ar( in: 0, dur: dur, a: am,ival: ival,gate:0,loop:1);
	var out2 = RSGen.ar( in: 0, dur: dur, a: am+1,ival: ival+1,gate:0,loop:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * 2;
	Out.ar(chan, out);
}).play;
)
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metal_mod_2, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var am = LFNoise1.kr(1).range( a, a );
	var vm = LFNoise1.kr(1).range( ival, ival+50 );
	var out = RSGen.ar( in: 0, dur: dur, a: am,ival: vm,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: am+1,ival: vm+1,gate: gate);
	var env = EnvGen.ar(Env.linen(0.01, dur-0.2, 0.1), gate);
	out = LeakDC.ar([out,out2]) * env;
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metal_mod_2_loop, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var am = LFNoise1.kr(1).range( a, a );
	var vm = LFNoise1.kr(1).range( ival, ival+50 );
	var out = RSGen.ar( in: 0, dur: dur, a: am,ival: vm,gate:0, loop:1);
	var out2 = RSGen.ar( in: 0, dur: dur, a: am+1,ival: vm+1,gate:0, loop:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\blips, {
	arg gain=0, chan=0, dur=6, a=5558, ival=2000;
	var gate = Impulse.kr( 1/dur );
	var out = RSGen.ar( in: 0, dur: dur, a: a,ival: ival,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: a,ival: ival+50, gate: gate);
	var env = EnvGen.ar(Env.linen(0.01, dur-0.2, 0.01), gate);
	out = LeakDC.ar([out,out2]) * env * 0.1;
	out = Compander.ar(out, out,
        thresh: 0.6,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(chan, out);
}).play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\blips2, {
	arg gain=0, chan=0, dur=5, a=5558, ival=1999;
	var gate = Impulse.kr(1/dur);
	var out = RSGen.ar( in: 0, dur: dur, a: a, ival: ival,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: a, ival: ival+1, gate: gate);
	var env = EnvGen.ar(Env.linen(0.1, dur-0.2, 0.1), gate);
	out = LeakDC.ar([out,out2]) * env;
	out = Compander.ar(out, out,
        thresh: 0.1,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\blips3, {
	arg gain=0, chan=0, dur=10, a=7777, ival=2224;
	var gate = Impulse.kr(1/dur);
	var out = RSGen.ar( in: 0, dur: dur, a: a,ival: ival,gate: 0, loop:1);
	var out2 = RSGen.ar( in: 0, dur: dur, a: a,ival: ival+1, gate: 0, loop:1);
	var env = EnvGen.ar(Env.linen(0.1, dur-0.2, 0.1), gate);
	out = LeakDC.ar([out,out2]) * env;
	out = Compander.ar(out, out,
        thresh: 0.1,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

(
SynthDef(\blops, {
	arg gain=0.5, chan=0, pan=0;
	var out = RSGen.ar( in:0, dur:12,a:12000,ival:1000, gate:Impulse.kr(0.1));
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.1,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.9,0.1) * gain;
	Out.ar(0,out.dup);
}).play;
)

(
SynthDef(\blops_loop, {
	arg gain=0.5, chan=0, pan=0;
	var out = RSGen.ar( in:0, dur:3, a:12000, ival:1000, gate:0, loop:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.2,
        slopeBelow: 1,
        slopeAbove: 0.1,
        clampTime:  0.001,
        relaxTime:  0.02,
		mul: 2
    );
	out = Limiter.ar(out,0.9,0.1) * gain;
	Out.ar(0,out.dup);
}).play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// driving the buf index with external signal
(
SynthDef(\driven, {
	arg gain=0.5, chan=0, dur=8, a=2000, ival=21;
	var a2 = [a, a];
	var i2 = [ival, ival+1];
	var ctrl = LFNoise1.ar(0.1).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

// driven. note: there are usually 2 cycles of assestamento before going into regime
// ...why?
(
SynthDef(\driven, {
	arg gain=0.5, chan=0, dur=8, a=4000, ival=221;
	var a2 = [a, a];
	var i2 = [ival, ival+22];
	var ctrl = LFTri.ar(1/dur * LFNoise0.kr(16).range(0.25,1),iphase:3).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// aspetta assestamento
(
SynthDef(\metal_mod_2_driven, {
	arg gain=0, chan=0, dur=4, a=2000, ival=21;
	var ctrl = LFTri.ar(1/dur * 0.5,iphase:3).range(0,1).scope("ctrl");
	var am = LFNoise1.kr(3).range( a, a );
	var vm = LFNoise1.kr(3).range( ival, ival+50 );
	var out = RSGen.ar( in: ctrl, dur: dur, a: am, ival: vm,gate:0, loop:0,drive:1);
	var out2 = RSGen.ar( in: ctrl, dur: dur, a: am+1, ival: vm+1,gate:0, loop:0,drive:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\turbulent_driven, {
	arg gain=0, chan=0, dur=4, a=2222, ival=333;
	var ctrl = LFNoise1.ar(1/dur * 0.2).range(0,1).scope("ctrl");
	var am = LFNoise1.kr(0.1).range( a, a );
	var vm = LFNoise1.kr(0.1).range( ival, ival+1 );
	var out = RSGen.ar( in: ctrl, dur: dur, a: am, ival: vm,gate:0, loop:0,drive:1);
	var out2 = RSGen.ar( in: ctrl, dur: dur, a: am+1, ival: vm+1,gate:0, loop:0,drive:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

(
SynthDef(\turbulent_driven_2, {
	arg gain=0, chan=0, dur=10, a=5111, ival=66;
	var ctrl = LFNoise1.ar(1/dur * 0.1).range(0,1).scope("ctrl");
	var am = LFNoise1.kr(0.1).range( a, a );
	var vm = LFNoise1.kr(0.1).range( ival, ival+1 );
	var out = RSGen.ar( in: ctrl, dur: dur, a: am, ival: vm,gate:0, loop:0,drive:1);
	var out2 = RSGen.ar( in: ctrl, dur: dur, a: am+1, ival: vm+1,gate:0, loop:0,drive:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metal_mod_2_driven_one_shot, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var ctrl = LFSaw.ar(1/dur,iphase:1).range(0,1).scope("ctrl");
	var am = LFNoise1.kr(1).range( a, a );
	var vm = LFNoise1.kr(1).range( ival, ival );
	var out = RSGen.ar( in: ctrl, dur: dur, a: am,ival: vm,gate:0, loop:0, drive:1);
	var out2 = RSGen.ar( in: ctrl, dur: dur, a: am+1,ival: vm+1,gate:0, loop:0, drive:1);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
(
SynthDef(\metal_mod_2_gated, {
	arg gain=0, chan=0, dur=8, a=2000, ival=21;
	var gate = Impulse.kr(1/dur);
	var am = LFNoise1.kr(1).range( a, a );
	var vm = LFNoise1.kr(1).range( ival, ival );
	var out = RSGen.ar( in: 0, dur: dur, a: am,ival: vm,gate: gate);
	var out2 = RSGen.ar( in: 0, dur: dur, a: am+1,ival: vm+1,gate: gate);
	out = LeakDC.ar([out,out2]);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1);
	Out.ar(chan, out);
}).play;
)

(
SynthDef(\brown_driven, {
	arg gain=0.5, chan=0, dur=8, a=2000, ival=21;
	var a2 = [a, a];
	var i2 = [ival, ival+1];
	var ctrl = BrownNoise.ar().range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

// broken?
(
SynthDef(\heli_coptera, {
	arg gain=0.5, chan=0, dur=8, a=4000, ival=211;
	var a2 = [a, a];
	var i2 = [ival, ival+2];
	var ctrl = SinOsc.ar(50).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

// broken, unsless run frsh after rebooting lang
(
SynthDef(\robo, {
	arg gain=0.5, chan=0, dur=8, a=5000, ival=21;
	var a2 = [a, a];
	var i2 = [ival, ival+2];
	var ctrl = LFTri.ar(1/dur * LFNoise0.kr(30).range(0.1,1.9),iphase:3).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

// broken, unsless run frsh after rebooting lang
(
SynthDef(\scary_glasses, {
	arg gain=0.5, chan=0, dur=8, a=500, ival=21;
	var a2 = [a, a];
	var i2 = [ival, ival+2];
	var ctrl = LFTri.ar(1/dur * LFNoise0.kr(30).range(0.1,1.9),iphase:3).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

(
a = SynthDef(\scary_glasses, {
	arg gain=0.5, chan=0, dur=4, a=4000, ival=321;
	var a2 = [a, a];
	var i2 = [ival, ival+2];
	var ctrl = LFNoise1.ar(  LFNoise0.kr(30).range(0.1, 30.1), iphase:3 ).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

(
a = SynthDef(\scary_random_story, {
	arg gain=0.5, chan=0, dur=4, a=1000, ival=21;
	var a2 = [a, a];
	var i2 = [ival, ival+2];
	var ctrl = LFNoise1.ar( 1/dur * LFNoise0.kr(20).range(0.1,6.9),iphase:1).range(0,1).scope("ctrl");
	var out = RSGen.ar( in:ctrl, dur:dur, a:a2, ival:i2, gate:0, loop:0, drive:1);
	out = LeakDC.ar(out);
	out = Compander.ar(out, out,
        thresh: 0.7,
        slopeBelow: 1,
        slopeAbove: 0.25,
        clampTime:  0.001,
        relaxTime:  0.01,
		mul: 2
    );
	out = Limiter.ar(out,0.99,0.1) * gain;
	Out.ar(chan, out);
}).play;
)

a.free;

s.reboot;







