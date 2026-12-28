//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Recursive Sequences
//
// A tutorial
//
// Many of the algorithms presented below are available
// as presets for RSGen ugen (see relative help file)
//
// Here, thanks to DynGen, you can see 'under the hood' what
// happens at sample rate - that is - the equation
// producing the actual sound output.
//
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

// first boot the server
(
s.boot;
s.meter(0,2);
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// # Hofstadter Q-sequence
// # Q(n)=Q(n-Q(n-1))+Q(n-Q(n-2)),
// # There are currently no rigorous analyses or detailed predictions of the rather erratic behavior of Q(n)
// (Guy 1994).
// # It has, however, been demonstrated that the chaotic behavior of the Q-numbers shows some signs of order,
// # namely that they exhibit approximate period doubling, self-similarity and scaling (Pinn 1999, 2000).
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\hof, "

@init

Mmax = srate * 12;
M=0;
n+=0;
y=0;

@sample

Mnew = clip( srate * _dur, Mmax);

// reset on trigger or duration changed
reset = ( Mnew != M ) || _trig;
reset ? (
M = Mnew;
n+=0;
y=0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);
y[0] = 1;
y[1] = 1;
n=2;
);

sig = 0;

n < M ? (

n1 = wrap(n - 1, 0, M);
n2 = wrap(n - 2, 0, M);
nn1 = n - y[n1];
nn1 = wrap( nn1, 0, M );
nn2 = n - y[n2];
nn2 = wrap( nn2, 0, M );

y[n] = y[nn1] + y[nn2];

sig = y[n] - (n/2);
n += 1;
);

out0 = clip( sig / M * 10 * _gain, -1, 1 );

").send;

a = Ndef(\hof, {
	var outs = DynGen.ar(
		numOutputs:2,
		script: \hof,
		params: [
			\trig, Impulse.kr(0.2),
			\dur, 12,
			\gain, 0.5,
		]
	);
	var out = outs[0];
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0,out.dup);
}).play;
)




(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// # Hofstadter-Conway $10,000 Sequence
//y[n] = y[ y[n-1] ] + y[n - y[n-1] ]
// # The values a(n)/n converge to 1/2, and this sequence acquired its name because
// # John Horton Conway offered a prize of $10,000 to anyone who could determine its rate of convergence.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\hofcon, "

@init

Mmax = srate * 6;
M=0;
n+=0;
y=0;

@sample

Mnew = clip( srate * _dur, Mmax);

// reset on trigger or duration changed
reset = ( Mnew != M ) || _trig;
reset ? (
M = Mnew;
n+=0;
y=0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);
y[1] = 1; // note the initial condition! does not work from 0
y[2] = 1;
n=3;
);

sig = 0;

n < M ? (

n1 = n-1;
n1 = wrap( n1, 0, N );
nn1 = wrap( y[n1], 0, N );

n2 = wrap( n - y[n1], 0, N);
nn2 = wrap( n2, 0, M );

y[n] = y[ nn1 ] + y[ nn2 ];

// remove dc trend
sig = y[n] / ( n + 100) - 0.5;

// cut initial transient
n < 1500 ? ( sig = 0; );

n += 1;

);

out0 = sig * _gain;

").send;

a = Ndef(\hofcon, {
	var out = DynGen.ar(
		numOutputs:1,
		script: \hofcon,
		params: [
			\trig, Impulse.kr(0.1),
			\dur, 5,
			\gain, 100,
		]
	);
	out = LeakDC.ar(out);
	out = HPF.ar(out,500);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0,out.dup);
}).play;
)




(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
/* A related chaotic sequence is given by the recurrence equation:
 b(n) = b( b(n-1)) + b( n - b(n-2) - 1 )
 with b(1)=b(2)=1,
 which gives the sequence 1, 1, 2, 2, 2, 3, 4, 4, 4, 4, 5, 6, 7, 8, 8, 8, 8, 8, 8, ...
(OEIS A055748; Pinn 2000; Wolfram 2002, pp. 129-130, sequence (g)).
*/
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\pinn2000, "

@init

Mmax = srate * 6;
M=0;
n+=0;
y=0;

@sample

Mnew = clip( srate * _dur, Mmax);

// reset on trigger or duration changed
reset = ( Mnew != M ) || _trig;
reset ? (
M = Mnew;
n+=0;
y=0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);
y[1] = 1; // note the initial condition! does not work from 0
y[2] = 1;
n=3;
);

sig = 0;

n < M ? (

n1 = n-1;
n1 = wrap( n1, 0, N );
nn1 = wrap( y[n1], 0, N );

n2 = y[n- 2];
n2 = wrap( n - n2 - 1, 0, N);
nn2 = wrap( n2, 0, M );

y[n] = y[nn1] + y[nn2];

// remove dc trend
sig = y[n] / ( n + 100);

// cut initial transient
//n < 15 ? ( sig = 0; );

n += 1;

);

out0 = sig * _gain;

").send;

a = Ndef(\pinn2000, {
	var out = DynGen.ar(
		numOutputs:1,
		script: \pinn2000,
		params: [
			\trig, Impulse.kr(0.1),
			\dur, 5,
			\gain, 10,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0,out.dup);
}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// The following are parametrized with a:
// y[n] = y[ int(y[n-3] - a ] + y[ n - int(y[n-2] ]
// the parameter and the initial state highly affects the timbre.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\seq_a, "
@init
Mmax = srate * 7;
M=0;
n+=0;
y=0;
@sample
Mnew = clip( srate * _dur, Mmax);
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// reset on trigger or duration changed
reset = ( Mnew != M ) || _trig;
reset ? (
M = Mnew;
n=0;
y=0;
i=0;
	loop( M,
	y[i] = _ival;
	i+=1;
	);
n=3;
);
sig = 0;
n < M ? (
n1 = y[n-3] - _a;
nn1 = wrap( n1, 0, M );
n2 = n - y[n-2];
nn2 = wrap( n2, 0, M );
y[n] = y[nn1] + y[nn2];
// remove dc trend
sig = y[n] / ( n + 1000);
// cut initial transient
n < 50 ? ( sig = 0; );
n += 1;
);
out0 = sig * 10;
").send;


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// buzzes
SynthDef(\buzzes, {
	arg gain=0, chan=0, pan=0;
	var trig = Impulse.kr(0.25);
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, trig,
			\dur, 6,
			\a, 1111,
			\ival, 211,
		]
	);
	out = LeakDC.ar(out);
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

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// pulses
SynthDef(\pulses, {
	arg gain=0, chan=0, pan=0;
	var trig = Impulse.kr(0.25);
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, trig,
			\dur, 6,
			\a, 1000,   // 311
			\ival, 25,  // 21 13  54
		]
	);
	out = LeakDC.ar(out);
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

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// metallic
SynthDef(\recmet, {
	arg gain=0, chan=0, pan=0;
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, Impulse.kr(0.1),
			\dur, 10,
			\a, 2000,
			\ival, 21,
		]
	);
	out = LeakDC.ar(out);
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

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// blips and bloops
SynthDef(\blips, {
	arg gain=0.5, chan=0, pan=0;
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, Impulse.kr(0.2),
			\dur, 20,
			\a, 6000,
			\ival, 2000,
		]
	);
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
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// blips and bloops
SynthDef(\blops, {
	arg gain=0.5, chan=0, pan=0;
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, Impulse.kr(0.1),
			\dur, 12,
			\a, 12000,
			\ival, 1000,
		]
	);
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
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// blips
SynthDef(\bliiips, {
	arg gain=0.5, chan=0, pan=0;
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, Impulse.kr(0.2),
			\dur, 10,
			\a, 1111,
			\ival, 10000,
		]
	);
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
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// blips to noise mayhem
SynthDef(\mayh, {
	arg gain=0.5, chan=0, pan=0;
	var out = DynGen.ar(
		numOutputs:1,
		script: \seq_a,
		params: [
			\trig, Impulse.kr(0.25),
			\dur, 6,
			\a, 5555,
			\ival, 5555,
		]
	);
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
