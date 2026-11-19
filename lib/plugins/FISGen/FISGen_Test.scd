s.quit;
(
s.reboot;
s.meter(0,2);
s.scope;
)


// waveshaping
(
{
	var rrate = 200.dup();
	var xrate = 500;
	var x = LFTri.ar(xrate).range( -1.0, 1.0 );
	var r = LFNoise1.ar(rrate).range(0.1, 2);
	var out = FISGen.ar( x, r, niters:3, gain:0.1, function:0 );
	out = LeakDC.ar(out);
	out = LPF.ar(out,freq:5000);
	out = Limiter.ar(out, level:0.95, dur:0.01);
	Out.ar(0,out);
}.play;
)


// scary dust
(
{
	var rrate = 10.dup();
	var x = SinOsc.ar(rrate*0.99).range( -1.0, 1.0 );
	var r = SinOsc.ar(rrate).range(0.14, 1.88);
	var out = FISGen.ar( x, r, niters:10, gain:0.1, function:1 );
	out = LeakDC.ar(out);
	out = Limiter.ar(out, level:0.95, dur:0.01);
	Out.ar(0,out);
}.play;
)

// scary dust 2
(
{
	var rrate = 19.2.dup();
	var x = SinOsc.ar(27).range( -2.0, 1.0 );
	var r = SinOsc.ar(rrate,phase:[0,0.23]).range(-1, 2);
	var out = FISGen.ar( x, r, niters:9, gain:1.5, function:1 );
	out = LeakDC.ar(out);
	out = Limiter.ar(out, level:0.95, dur:0.01);
	Out.ar(0,out);
}.play;
)

// scary dust 3
(
{
	var rrate = 800.dup();
	var x = LFNoise2.ar(500).range(-1, 1);
	var r = LFNoise2.ar(rrate).range(1, 2.7);
	var out = FISGen.ar( x, r, niters:8, gain:0.5, function:1 );
	out = LeakDC.ar(out);
	out = HPF.ar(out,100);
	out = Limiter.ar(out, level:0.95, dur:0.01);
	Out.ar(0,out);
}.play;
)


// bubbles
(
{
	var rrate = 200.dup();
	var x = LFNoise2.ar(400).range(-1, 1);
	var r = LFNoise2.ar(rrate).range(2.1, 3.7);
	var out = FISGen.ar( x, r, niters:3, gain:0.05, function:1 );
	out = LeakDC.ar(out);
	out = HPF.ar(out,100);
	out = Limiter.ar(out, level:0.98, dur:0.01);
	Out.ar(0,out);
}.play;
)


// medium sweet rain
(
{
	var x,r,out;
	var xrate = 700;
	var rrate = 10000;
	var niters = 4;
	var xmin = 0;
	var xmax = 0.9;
	var rr = rrate.dup();
	var xr = xrate.dup();
	var cutup = 20000;
	var cutdown = 10;
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, 0.8);
	out = FISGen.ar( x, r, niters, gain:2, function:1 );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
}.play;

);


// scary dustssss
(
{
	var rrate = 10.dup();
	var x = LFNoise2.ar(30).range(-1, 1);
	var r = LFNoise2.ar(rrate).range(0, 4.7);
	var out = FISGen.ar( x, r, niters:7, gain:0.5, function:1 );
	out = LeakDC.ar(out);
	out = HPF.ar(out,100);
	out = Limiter.ar(out, level:0.95, dur:0.01);
	Out.ar(0,out);
}.play;
)






