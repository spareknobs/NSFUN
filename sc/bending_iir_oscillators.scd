//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Bending IIR Systems
//
// A tutorial
//
// Many of the algorithms presented below are available
// as presets for NLIIR ugen (see relative help file)
//
// Here, thanks to DynGen, you can see 'under the hood' what
// happens at sample rate - that is - the difference equation
// producing the actual sound output.
//
//
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

// first boot the server
(
s.reboot;
s.meter(0,2);
s.scope(2);
)

(
Ndef.clear;

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// The Classic IIR resonator
// To begin with, let's start with a 2nd order iir
// resonant filter scheme.
// We can tune the frequency of oscillation (freq)
// and the decay time (by tuning the pole radius)
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\iirclassic, "

@init
y += 0;
y1 += 1;
y2 += 0;

@sample

// compute the normalized angular frequency
w = 2 * $pi * _f / srate;

// filter coefficients
a1 = 2*_r*cos(w);
a2 = -( _r * _r );

// the difference equation:
y = in0 + a1 * y1 + a2 * y2;
y2 = y1;
y1 = y;

out0 = y;

").send;

Ndef(\iirclassic, {
	var radius = \radius.kr( 0.9997,spec:[0.99,1.0]);
	var freq = \freq.kr( 200, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
		inputs: Impulse.ar(0.1
			, mul:1 ),
		script: \iirclassic,
		params: [
			\r, radius,
			\f, freq,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out.dup);

}).play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Bended IIR with tangent function.
// the oscillator is fed with a single impulse,
// thus what you listen to is its impulse response.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\iirtan, "
@init
y += 0;
y1 += 1;
y2 += 0;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
y = in0 + tan ( a1 * y1 + a2 * y2 );
y2 = y1;
y1 = y;
out0 = y;
").send;

Ndef(\iirtan, {
	var radius = \radius.kr( 0.999999,spec:[0.99,1.0]);
	var freq = \freq.kr( 10, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
		//inputs: SinOsc.ar(40, mul:10000 ),
		script: \iirtan,
		params: [
			\r, radius,
			\f, freq,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out.dup);

}).play;
)

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// bended IIR with tan() - with clipping in the FB loop
// the oscillator is fed with a single impulse,
// thus what you listen to is the IR
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\iirtan, "
@init
y += 0;
y1 += 1;
y2 += 0;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
y = in0 + tan ( a1 * y1 + a2 * y2 );
y = clip( y, -_g, _g );
y2 = y1;
y1 = y;
out0 = y / _g;
").send;

Ndef(\iirtan, {
	var radius = \radius.kr( 0.999999,spec:[0.99,1.0]);
	var freq = \freq.kr( 10, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
		//inputs: SinOsc.ar(40, mul:10000 ),
		script: \iirtan,
		params: [
			\r, radius,
			\f, freq,
			\g, 120000,

		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out.dup);

}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Nth order IIR with sin() and cos():
// y[n] = x + a1 * sin( y[n - M1] ) + a2 * cos( y[n - M2] )
// metallic resonator - superbeautiful!
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\metal, "
@init
M = 512;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);

@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = in0 + a1 * sin( y[n1] ) + a2 * cos( y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\metal, {
	arg m1=123, m2=111, trigrate=0;
	var radius = [0.94,0.95] + LFNoise2.kr(10,0.02); //\radius.kr(0.93,spec:[0.99,1.0]);
	var freq = [100,300] + LFNoise2.kr(0.5,10); //\freq.kr(300, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
		//inputs: Impulse.ar(400, mul:1 ),
		script: \metal,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
		]
	);
	out = LeakDC.ar(out);
	out = LPF.ar(out,6000);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0, out);
}).play;
)

// try changing M
a.set( \m1, 503 );
a.set( \m2, 411 );



(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// HIIR radio interferences
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\radio, "
@init
M = 8;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
n = wrap( n + 1, 0, M);
n1 = wrap(n - 1, 0, M);
n5 = wrap(n - 5, 0, M);
y[n] = in0 + a1 * sin( y[n1] ) + a2 * cos( y[n5] );
out0 = y[n] * 0.1;
").send;

a = Ndef(\radio, {
	var radius = [1, 1.001] * \radius.kr(0.9777,spec:[0.7,1.0]);
	var freq = \freq.kr(1, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
//		inputs: Impulse.ar(40, mul:10 ),
//		inputs: SinOsc.ar(500, mul:1 ),
		script: \radio,
		params: [
			\r, radius,
			\f, freq,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0, out);
}).play;
)

// try changing the radius
a.set( \radius, 0.96);
a.set( \radius, 0.99);
a.set( \radius, 0.975);
a.set( \radius, 0.976);
a.set( \radius, 0.98);
a.set( \radius, 0.999);

a.set( \freq, 2000);
a.set( \radius, 0.978, \freq, 260);
a.set( \radius, 0.97, \freq, 26);
a.set( \radius, 0.96, \freq, 2);
a.set( \radius, 0.978, \freq, 2600);
a.set( \radius, 0.999, \freq, 3000);
a.set( \radius, 0.977, \freq, 2000);
a.set( \radius, 0.977, \freq, 6555);
a.set( \radius, 0.96, \freq, 6555);


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// cracklin fire
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\fire, "
@init
M = 1024;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
n = wrap( n + 1, 0, M);
n1 = wrap(n - 919, 0, M);
n5 = wrap(n - 993, 0, M);
y[n] = in0 + a1 * sin( y[n1] ) + a2 * tan( y[n5] );
out0 = y[n] * 0.001;
").send;

a = Ndef(\iirfire, {
	var radius = [1, 1.001] * \radius.kr(0.9777,spec:[0.7,1.0]);
	var freq = \freq.kr(1, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
//		inputs: SinOsc.ar(400, mul:1000 ),
		script: \fire,
		params: [
			\r, radius,
			\f, freq,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// drone
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\drone, "
@init
M = 2048;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
n = wrap( n + 1, 0, M);
n1 = wrap(n - 777, 0, M);
n5 = wrap(n - 492, 0, M);
y[n] = in0 + a1 * sin( y[n1] ) + a2 * cos( y[n5] );
out0 = y[n] * 0.1;
").send;

a = Ndef(\drone, {
	var radius = [1, 1.01] * \radius.kr(0.9777,spec:[0.7,1.0]);
	var freq = \freq.kr(1, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
//		inputs: SinOsc.ar(12, mul:10 ), // you can inject some shit
		script: \drone,
		params: [
			\r, radius,
			\f, freq,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.1);
	Out.ar(0, out);
}).play;
)

a.set( \radius, 0.99);
a.set( \radius, 0.975);
a.set( \radius, 0.976);
a.set( \radius, 0.8);
a.set( \radius, 0.956);
a.set( \radius, 0.967);
a.set( \radius, 0.968);

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sento le voci
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\sentolevoci, "
@init
M = 512;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);

@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = _sgain * ( a1 * sin( y[n1] ) + a2 * cos( y[n2] ) ) + _tgain * tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\sentolevoci, {
	arg m1=12, m2=23;
	var radius = [0.94,0.95];
	var freq = [100,300];
	var out = DynGen.ar(
		numOutputs:1,
		script: \sentolevoci,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
			\tgain, 0.001,
			\sgain, 1,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// mixing tan, sin, cos together
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\allin, "
@init
M = 1024;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
y[0] = 1;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = _sgain * ( a1 * sin( y[n1] ) + a2 * cos( y[n2] ) ) + _tgain * tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\allin, {
	arg m1=2, m2=9;
	var radius = [0.94,0.95];
	var freq = [100, 300];
	var out = DynGen.ar(
		numOutputs:1,
		script: \allin,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
			\tgain, 0.001,
			\sgain, 1,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// everchanging noisy interferences
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\allin, "
@init
M = 1024;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
y[0] = 1;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = _sgain * ( a1 * sin( y[n1] ) + a2 * cos( y[n2] ) ) + _tgain * tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\interf, {
	arg m1=2, m2=9;
	var radius = [0.9,0.9] + LFNoise2.kr(0.5,0.1);
	var freq = [10, 30];
	var out = DynGen.ar(
		numOutputs:1,
		script: \allin,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
			\tgain, 0.001,
			\sgain, 1,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// digital bagpipes
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\allin, "
@init
M = 1024;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
y[0] = 1;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = _sgain * ( a1 * sin( y[n1] ) + a2 * cos( y[n2] ) ) + _tgain * tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\bagpipes, {
	arg m1=66, m2=77;
	var radius = [0.94,0.95];
	var freq = [100, 300];
	var out = DynGen.ar(
		numOutputs:1,
		script: \allin,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
			\tgain, 0.001,
			\sgain, 1,
		]
	);
	out = LeakDC.ar(out) * 0.01;
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// tan with delay lines - gets variety over time
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\mtan, "
@init
M = 4096;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);

y[0] = 1; // impulse

@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;
").send;

a = Ndef(\mtan, {
	arg m1=2002, m2=3823;
	var radius = [0.7,0.5];
	var freq = [1,3];
	var out = DynGen.ar(
		numOutputs:1,
		script: \mtan,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// transient
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\allin, "
@init
M = 1024;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 1;
i+=1;
);
y[0] = 1;
@sample
w = 2 * $pi * _f / srate;
a1 = 2*_r*cos(w);
a2 = -( _r * _r );
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = _sgain * ( a1 * sin( y[n1] ) + a2 * cos( y[n2] ) ) + _tgain * tan ( a1 *  y[n1] + a2 *  y[n2] );
out0 = y[n] * 0.1;

").send;

a = Ndef(\trans, {
	arg m1=666, m2=777;
	var radius = [0.94,0.95] + LFNoise2.kr(0.1,0.001); //\radius.kr(0.93,spec:[0.99,1.0]);
	var freq = [100, 300] + LFNoise2.kr(0.1,0); //\freq.kr(300, spec:[0.1,5000.0]);
	var out = DynGen.ar(
		numOutputs:1,
		script: \allin,
		params: [
			\r, radius,
			\f, freq,
			\m1, m1,
			\m2, m2,
			\tgain, 0.2,
			\sgain, 1,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// NONLINEAR FILTERS MODULO 1.0 (from Collins)
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
DynGenDef(\nlfilt1, "
@init
M = 4096;
n += 0;
y = 0;
i=0;
loop( M,
y[i] = 0;
i+=1;
);
y[0] = 1;
@sample
m2 = clip(_m2,0,M);
m1 = clip(_m1,0,M);
n = wrap( n + 1, 0, M);
n1 = wrap(n - m1, 0, M);
n2 = wrap(n - m2, 0, M);
y[n] = wrap( _c1 * y[n1] + _c2 * y[n2] + _c12 * y[n1] * y[n2], 0, 1 );
out0 = y[n] * 0.1;

").send;
)
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// some presets
(
SynthDef(\nlfilt1, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 124,
			\m2, 333,
			\c1, [0.11, 0.15],
			\c2, -0.8,
			\c12, 0.9,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
SynthDef(\nlfilt2, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 433,
			\m2, 1233,
			\c1, [0.5, 0.55],
			\c2, -0.5,
			\c12, 0.5,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
SynthDef(\nlfilt3, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 124,
			\m2, 333,
			\c1, [0.11, 0.15],
			\c2, -0.8,
			\c12, 0.9,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)
(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// drony
SynthDef(\nlfilt4, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 43,
			\m2, 123,
			\c1, [0.5, 0.55],
			\c2, -0.5,
			\c12, 0.5,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
SynthDef(\nlfilt5, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 424,
			\m2, 833,
			\c1, [0.11, 0.15],
			\c2, -0.8,
			\c12, 0.9,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)

(
SynthDef(\nlfilt6, {
	var out = DynGen.ar(
		numOutputs:2,
		script: \nlfilt1,
		params: [
			\m1, 900,
			\m2, 1807,
			\c1, [0.2,0.3],
			\c2, -1,
			\c12, 0.2,
		]
	);
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.98,0.1);
	Out.ar(0, out);
}).play;
)
