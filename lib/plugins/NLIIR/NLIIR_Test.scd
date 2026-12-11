
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// NLIIR
// "Bended" IIR Oscillators
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


// first boot the server
(
~nch = 8;
s = Server.local;
s.options.numOutputBusChannels = ~nch;
s.reboot;
s.meter(0,~nch);
s.scope(~nch);

)


// function indices: 0 = sin, 1 = cos, 2 = tan, 3 = tanh

// sin
(
{
	var r = 0.99999;
	var a1 = 2.0 * r * cos(6.28 * 1 / 48000);
	var a2 = -1.0 * ( r * r );
	var exc = Dust2.ar(0.1, mul:0.001);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:0  );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(1, spec:[0.0,0.5]) );
	Out.ar(0, out);
}.play;
)

// cos
(
{
	var a1 = 1.999 * [1,0.999];
	var a2 = -0.999;
	var exc = LFNoise2.ar(150);
//	var exc = Dust2.ar(100);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:1 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(1, out);
}.play;
)

// tan
(
{
	var r = 0.99999 * [1,0.9];
	var a1 = 2 * r * cos(6.28 * 100 / 48000);
	var a2 = -1 * ( r * r);
	var exc = DC.ar(1);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, function:2, g:1000 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(4, out);
}.play;
)

// tan, driven
(
{
	var a1 = \a1.kr(0.9998,spec:[0,1.0]) * [1, 0.9999];
	var a2 = -0.9999;
	var exc = LFNoise0.ar(40, mul:1000);
//	var exc = Dust2.ar(10,mul:16000);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:2, g:1000 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// tanh
(
{
	var r = 0.99999;
	var a1 = 2 * r * cos(6.28 * 100 / 48000);
	var a2 = -1 * ( r * r);
	var exc = Dust2.ar(100);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:3 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// sincos
(
{
	var r = 0.99999 * [1,0.9];
	var a1 = 2 * r * cos(6.28 * 100 / 48000);
	var a2 = -1 * ( r * r);
	var exc = Dust2.ar(10);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:4 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.4, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// sincos, longer delays (drone)
(
{
	var a1 = 1.9999 + LFNoise2.kr(10,0.02);
	var a2 = [-0.9, -0.8] + LFNoise2.kr(0.5,0.01);
	var exc = DC.ar(0);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, m1:123, m2:111, function:4 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// cossin: a gong-like transient
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = DC.ar(0);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:333, m2:411, function:5 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.99,0.01);
	Out.ar(0, out);
}.play;
)

// cossin: subtle resonance (add some with different m12)
(
{
	var a1 = 1 * [1, 0.999];
	var a2 = -0.56;
	var m1 = 230;
	var m2 = 113;
	var exc = DC.ar(0);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:5 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.99,0.01);
	Out.ar(0, out);
}.play;
)

// switching funs & mod a1
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = LFNoise1.ar(20, mul:1);
	//var exc = Dust2.ar(2, 0.1);
	var fun = LFNoise2.ar(6).range(0,4);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:fun, g:1000);
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.98,0.01);
	Out.ar(0, out);
}.play;
)

// switching funs & mod a1
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = LFNoise2.ar(5, mul:0.1);
	var fun = LFNoise2.ar(8).range(0,6);
	var out = NLIIR.ar( exc, a1:a1, a2:a2, function:fun, g:1000);
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.98,0.01);
	Out.ar(0, out);
}.play;
)


// tan, delays
(
{
	var a1 = 1.998 * [1, 0.9999];
	var a2 = -0.99999;
	var exc = DC.ar(1); // need it
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:111, m2:222, function:2, g:1000 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)


//  vardelays
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = DC.ar(1); // need it
	var m1 = LFNoise1.kr(7).range(1,844);
	var m2 = LFNoise1.kr(2).range(1,844);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:1, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

//  blipsblooooooopsssoossmsops!
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = DC.ar(0); // need it
	var m1 = LFNoise1.kr(1).range(1,8);
	var m2 = LFNoise1.kr(1).range(1,9);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  gendy like
(
{
	var a1 = 1.9998 * [1, 0.9999];
	var a2 = -0.999;
	var exc = DC.ar(0.0);
	var rate1 = \rate1.kr(51,spec:[1,1023]);
	var rate2 = \rate2.kr(32,spec:[1,1023]);
	var m1min = 111;
	var m2min = 111;
	var m1 = m1min + LFNoise1.kr(rate1).range(0,42);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,58);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


(
{
	var a1 = \a1.kr(0.9999999,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.99999, spec:[-2,0]);
	var exc = DC.ar(0.0);
	var rate1 = \rate1.kr(1,spec:[1,1023]);
	var rate2 = \rate2.kr(3,spec:[1,1023]);
	var m1min = \m1min.kr(183,spec:[0,1023]);
	var m2min = \m2min.kr(125,spec:[0,1023]);
	var m1range = 0;
	var m2range = 0;
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:5, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// cool
(
{
	var a1 = \a1.kr(0.9999999,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.99999, spec:[-2,0]);
	var exc = DC.ar(0.0);
	var rate1 = \rate1.kr(1,spec:[1,1023]);
	var rate2 = \rate2.kr(1,spec:[1,1023]);
	var m1min = \m1min.kr(9,spec:[0,1023]);
	var m2min = \m2min.kr(855,spec:[0,1023]);
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// evolving
(
{
	var a1 = \a1.kr(0.9999999,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.99999, spec:[-2,0]);
	var exc = DC.ar( LFNoise1.ar(0.222).range(0,10) );
	var rate1 = 0.31;
	var rate2 = 0.23;
	var m1min = 5;
	var m2min = 1255;
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise2.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise2.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \gain.kr(0.1, spec:[0.0,0.5]) );
	out = LPF.ar(out, 4000);
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// perc1
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.999, spec:[-2,0]);
	var exc = DC.ar(0.9);
	var rate1 = \rate1.kr(23,spec:[1,1023]);
	var rate2 = \rate2.kr(18,spec:[1,1023]);
	var m1min = \m1min.kr(9,spec:[0,1023]);
	var m2min = \m2min.kr(855,spec:[0,1023]);
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// perc2
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.9, spec:[-2,0]);
	var exc = DC.ar(0.9);
	var rate1 = \rate1.kr(23,spec:[1,1023]);
	var rate2 = \rate2.kr(18,spec:[1,1023]);
	var m1min = \m1min.kr(12,spec:[0,1023]);
	var m2min = \m2min.kr(855,spec:[0,1023]);
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(2, out);
}.play;
)

// percussive nervoussss
(
{
	var a1 = \a1.kr(1.7,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.9, spec:[-2,0]);
	var dc = \dc.kr(1, spec:[0,10]);
	var exc = DC.ar(dc);
	var rate1 = \rate1.kr(23,spec:[1,1023]);
	var rate2 = \rate2.kr(18,spec:[1,1023]);
	var m1min = \m1min.kr(9,spec:[0,1023]);
	var m2min = \m2min.kr(855,spec:[0,1023]);
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(6, out);
}.play;
)

// PUNK
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.999, spec:[-2,0]);
	var dc = \dc.kr(1, spec:[0,10]);
	var exc = DC.ar(dc);
	var rate1 = \rate1.kr(11,spec:[1,1023]);
	var rate2 = \rate2.kr(9,spec:[1,1023]);
	var m1min = \m1min.kr(80,spec:[0,1023]);
	var m2min = \m2min.kr(855,spec:[0,1023]);
	var m1range = 3;
	var m2range = 5;
	var fun = \fun.kr(6,spec:[0,7]);
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:fun, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

// PUNK
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.999, spec:[-2,0]);
	var dc = \dc.kr(1, spec:[0,10]);
	var exc = DC.ar(dc);
	var rate1 = \rate1.kr(11,spec:[1,1023]);
	var rate2 = \rate2.kr(9,spec:[1,1023]);
	var m1min = \m1min.kr(155,spec:[0,1023]);
	var m2min = \m2min.kr(405,spec:[0,1023]);
	var m1range = 3;
	var m2range = 4;
	var fun = \fun.kr(6,spec:[0,7]);
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:fun, g:100 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// a chainsaw massacre
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.999, spec:[-2,0]);
	var dc = \dc.kr(7, spec:[0,10]);
	var exc = DC.ar(dc);
	var rate1 = \rate1.kr(2,spec:[1,1023]);
	var rate2 = \rate2.kr(3,spec:[1,1023]);
	var m1min = \m1min.kr(222,spec:[0,1023]);
	var m2min = \m2min.kr(500,spec:[0,1023]);
	var m1range = 2;
	var m2range = 1;
	var m1 = m1min + LFNoise1.kr(rate1).range(0,42);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,58);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:0, g:100 );
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = LeakDC.ar(out);
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// superzapper
(
{
	var a1 = \a1.kr(1.998,spec:[0, 2.0]) * [1, 0.9999];
	var a2 = \a2.kr(-0.999, spec:[-2,0]);
	var dc = \dc.kr(7, spec:[0,100]);
	var exc = DC.ar(dc);
	var rate1 = \rate1.kr(10,spec:[1,2048]);
	var rate2 = \rate2.kr(50,spec:[1,2048]);
	var m1min = \m1min.kr(200,spec:[0,2048]);
	var m2min = \m2min.kr(1000,spec:[0,2048]);
	var m1range = 200;
	var m2range = 190;
	var fun = LFNoise0.kr(37).range(0,7);
	var m1 = m1min + LFNoise1.kr(rate1).range(0, m1range);
	var m2 = m2min + LFNoise1.kr(rate2).range(0,m2range);
	var out = NLIIR.ar( in:exc, a1:a1, a2:a2, m1:m1, m2:m2, function:fun, g:1000 );
	out = LeakDC.ar(out);
	out = ( out * \amp.kr(0.1, spec:[0.0,0.5]) );
	out = Limiter.ar(out,0.9,0.01);
	Out.ar(0, out);
}.play;
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// A system which overwrites its own code: the function arg is modulated
// at block rate by its own output
(
{
	var exc = DC.ar(1);
	var fun = Normalizer.ar((LocalIn.ar(2))).range(0,9).poll;
	var out = NLIIR.ar( in:exc, a1:1.998, a2:-0.9999, m1:13, m2:133, function:fun, g:10, sgain:1, tgain:0.01 );
	out = LeakDC.ar(out) * 0.05;
	out = Limiter.ar(out,0.9,0.01);
	LocalOut.ar(out);
	Out.ar(0, out);
}.play;
)



