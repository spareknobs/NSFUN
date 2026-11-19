
(
~nchans = 2;
s.options.numOutputBusChannels = ~nchans;
s.reboot;
s.waitForBoot({
	Ndef.clear();
	s.sync;
	Ndef(\fiss).play;
	s.sync;
	Ndef(\fiss).fadeTime = 4;
	Ndef(\fiss).gui;
	s.meter(0,~nchans)
});
)


(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// PHM MIDI CONTRL
MIDIClient.init;
MIDIIn.connectAll;
MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 0.5, 1000);
	Ndef(\fiss).set(\rrate,val);
}, 50 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 10, 80);
	Ndef(\fiss).set(\xrate,val);
}, 51 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 0, 3);
	Ndef(\fiss).set(\fun,val);
}, 52 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 1, 20);
	Ndef(\fiss).set(\niters,val);
}, 53 );
MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 5, 20000);
	Ndef(\fiss).set(\cutdown,val);
}, 54 );
MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 50, 20000);
	Ndef(\fiss).set(\cutup,val);
}, 55 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, -3, 3);
	Ndef(\fiss).set(\xmin,val);
}, 44 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, -3, 3);
	Ndef(\fiss).set(\xmax,val);
}, 45 );
)

(
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// ICON MIDI CONTRL
MIDIClient.init;
MIDIIn.connectAll;

MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 0.5, 1000);
	Ndef(\fiss).set(\rrate,val);
}, 13, 0 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 0, 100);
	Ndef(\fiss).set(\xrate,val);
}, 13, 1 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 0, 3);
	Ndef(\fiss).set(\fun,val);
}, 13,2 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 1, 20);
	Ndef(\fiss).set(\niters,val);
}, 13,3 );
MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 5, 20000);
	Ndef(\fiss).set(\cutdown,val);
}, 13,4 );
MIDIFunc.cc( { arg val;
	val = val.linexp(0, 127, 50, 20000);
	Ndef(\fiss).set(\cutup,val);
}, 13,5 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, -3, 3);
	Ndef(\fiss).set(\xmin,val);
}, 13,6 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, -3, 3);
	Ndef(\fiss).set(\xmax,val);
}, 13,7 );
MIDIFunc.cc( { arg val;
	val = val.linlin(0, 127, 0.01, 16);
	Ndef(\fiss).set(\rr1,val);
}, 13,8 );
)

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// PRESETS

// medium sweet rain
(
Ndef('fiss', {
		arg rrate=500, xrate=80, rr1 = 1.0, xmin= 0.01, xmax = 1.0, niters=8;
		var x,r,out;
		var rr = rrate.dup(~nchans);
		var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,2]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
		x = LFNoise2.ar(rr).range(xmin, xmax);
		r = LFNoise2.ar(xr).range(1, rr1);
		out = FISGen.ar( x, r, niters, gain:2, function:fun );
		out = LeakDC.ar(out);
		out = HPF.ar(out,cutdown);
		out = LPF.ar(out,cutup);
		out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('xrate', 701.72126875076, 'cutup', 19769.766203998, 'niters', 4.3114512509515, 'rrate', 10000.0, 'rr1', 0.8399988229398, 'fadeTime', 4, 'xmin', 0.0005, 'cutdown', 10.0, 'xmax', 0.89498076982366);
Ndef('fiss').play;
);


//~~~~~~~~~~~~
(
Ndef('fiss', {
		arg rrate=500, xrate=80, rr1 = 1.0, xmax = 1.0,niters=8;
		var x,r,out;
		var rr = rrate.dup(~nchans);
		var xr = xrate.dup(~nchans);
		var xm = \xmin.ar(0,spec:[-1.0,1.0]);
		var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
		var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
		x = LFNoise2.ar(rr).range(xm, xmax);
		r = LFNoise2.ar(xr).range(1, rr1);
		out = FISGen.ar( x, r, niters, gain:0.1 );
		out = LeakDC.ar(out);
		out = HPF.ar(out,cutdown);
		out = LPF.ar(out,cutup);
		out = Limiter.ar( out, level:0.8, dur:0.05);
});
Ndef('fiss').set('xrate', 11.753181409381, 'cutup', 22892.592592593, 'niters', 7.3904554609962, 'rrate', 433.52704448674, 'rr1', 1.228821597107, 'fadeTime', 4, 'cutdown', 2154.2857142857, 'xmin', -0.13227513227513, 'xmax', 1.228821597107);
Ndef('fiss').play;
);



// cracklin
(
Ndef('fiss', {
		arg rrate=500, xrate=80, rr1 = 1.0, xmin= 0.01, xmax = 1.0, niters=8;
		var x,r,out;
		var rr = rrate.dup(~nchans);
		var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,2]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
		x = LFNoise2.ar(rr).range(xmin, xmax);
		r = LFNoise2.ar(xr).range(1, rr1);
		out = FISGen.ar( x, r, niters, gain:2, function:fun );
		out = LeakDC.ar(out);
		out = HPF.ar(out,cutdown);
		out = LPF.ar(out,cutup);
		out = Limiter.ar( out, level:0.9, dur:0.01);
});

);



// more rain
(
Ndef('fiss', {
	arg rr1 = 1.0;
	var x,r,out;
	var rrate = \rrate.kr(0,spec:[0,1000]);
	var xrate = \xrate.kr(0,spec:[0,1000]);
	var xmin = \xmin.kr(0,spec:[-3,3]);
	var xmax = \xmax.kr(0,spec:[-3,3]);
	var niters= \niters.kr(8,spec:[0,30]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
	x = LFNoise2.ar(rr).range(xmin, xmax);
	r = LFNoise2.ar(xr).range(1, rr1);
	out = FISGen.ar( x, r, niters, gain:1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('fun', 2.0, 'cutup', 23900.0, 'xrate', 305.21858168378, 'niters', 10.356133687932, 'rrate', 10000.0, 'rr1', 0.88636363636364, 'fadeTime', 4, 'xmin', -0.38636363636364, 'cutdown', 10.0, 'xmax', 1.8455243166577);
Ndef('fiss').play;
);


// noise bursts
(
Ndef('fiss', {
	arg rrate=500, xrate=80, rr1 = 1.0;
	var x,r,out;
	var xmin = \xmin.kr(0,spec:[-3,3]);
	var xmax = \xmax.kr(0,spec:[-3,3]);
	var niters= \niters.kr(8,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
		x = LFNoise2.ar(rr).range(xmin, xmax);
		r = LFNoise2.ar(xr).range(1, rr1);
		out = FISGen.ar( x, r, niters, gain:2, function:fun );
		out = LeakDC.ar(out);
		out = HPF.ar(out,cutdown);
		out = LPF.ar(out,cutup);
		out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('fun', 3.0, 'cutup', 23900.0, 'xrate', 281.9630417253, 'niters', 20.0, 'rrate', 4316.7897888066, 'rr1', 3.870805001073, 'fadeTime', 4, 'xmin', -1.3809523809524, 'cutdown', 10.0, 'xmax', 1.0);
Ndef('fiss').play;
);

// minimal rythm
(
Ndef('fiss', {
	arg rrate=500, xrate=80, rr1 = 1.0;
	var x,r,out;
	var xmin = \xmin.kr(0,spec:[-3,3]);
	var xmax = \xmax.kr(0,spec:[-3,3]);
	var niters= \niters.kr(8,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(5, spec:[5,s.sampleRate/2-100]);
		x = LFNoise2.ar(rr).range(xmin, xmax);
		r = LFNoise2.ar(xr).range(1, rr1);
		out = FISGen.ar( x, r, niters, gain:2, function:fun );
		out = LeakDC.ar(out);
		out = HPF.ar(out,cutdown);
		out = LPF.ar(out,cutup);
		out = Limiter.ar( out, level:0.8, dur:0.01);
});
Ndef('fiss').set('fun', 3.0, 'cutup', 20900.0, 'xrate', 16.783537906547, 'niters', 7.486772486772, 'rrate', 160198.11567083, 'rr1', 0.078414643463982, 'fadeTime', 4, 'xmin', 0.015873015873016, 'cutdown', 10.0, 'xmax', 1.6984126984127);
Ndef('fiss').play;
);


// periodic driven
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[0,1000]);
	var xrate=\xrate.kr(200,spec:[0,1000]);
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(10, spec:[2,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').play;
);


// fis-006-low waveshaping boiling
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[0,1000]);
	var xrate=\xrate.kr(200,spec:[0,1000]);
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[2,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('xrate', 31.746031746032, 'cutup', 23018.518518519, 'niters', 2.6455026455026, 'rrate', 89.94708994709, 'rr1', 0.8399988229398, 'fadeTime', 4, 'xmin', -2.7777777777778, 'cutdown', 5.0, 'xmax', 2.3968253968254);
Ndef('fiss').play;
);


// fis-007
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[0,1000]);
	var xrate=\xrate.kr(200,spec:[0,1000]);
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('xrate', 37.037037037037, 'cutup', 1737.037037037, 'niters', 14.708994708995, 'rrate', 820.10582010582, 'rr1', 0.8399988229398, 'fadeTime', 4, 'xmin', -1.3492063492063, 'cutdown', 5.0, 'xmax', 0.26984126984127);
Ndef('fiss').play;
);


// fiss-008-pitched-irreg-bass
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[0,1000]);
	var xrate=\xrate.kr(200,spec:[0,1000]);
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('xrate', 60.0, 'cutup', 21885.185185185, 'fun', 3.0, 'niters', 2.962962962963, 'rrate', 126.98412698413, 'rr1', 0.04199994114699, 'fadeTime', 4, 'xmin', -1.031746031746, 'cutdown', 5.0, 'xmax', 0.36507936507936);
Ndef('fiss').play;
);


//**************************************************
// fiss-tuned

(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[1,1000]);
	var xrate=\xrate.kr(60,spec:[1,127]).midicps;
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(5, spec:[5,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('xrate', 60.0, 'cutup', 1602.9100529101, 'fun', 0.0, 'niters', 3.2804232804233, 'rrate', 37.037037037037, 'xrate', 68.333333333333, 'rr1', 0.04199994114699, 'fadeTime', 4, 'xmin', -0.93650793650794, 'cutdown', 121.11111111111, 'xmax', 1.031746031746);
Ndef('fiss').play;
);

// low pitched drone
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[1,1000]);
	var xrate=\xrate.kr(60,spec:[1,127]).midicps;
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('fun', 0, 'cutup', 19078.372952471, 'xrate', 60.0, 'niters', 1.2992125984252, 'rrate', 39.466141732283, 'xrate', 35.0, 'rr1', 0.04199994114699, 'fadeTime', 4, 'cutdown', 100, 'xmin', -2.4803149606299, 'xmax', 1.488188976378);
Ndef('fiss').play;
);


// calliope
(
Ndef('fiss', {
	var x,r,out;
	var rrate=\rrate.kr(200,spec:[1,1000]);
	var xrate=\xrate.kr(60,spec:[1,127]).midicps;
	var xmin = \xmin.kr(-1,spec:[-3,3]);
	var xmax = \xmax.kr(1,spec:[-3,3]);
	var niters= \niters.kr(3,spec:[0,20]);
	var rr = rrate.dup(~nchans);
	var xr = xrate.dup(~nchans);
	var fun = \fun.kr(0,spec:[0,3]);
	var cutup = \cutup.ar(s.sampleRate/2, spec:[100,s.sampleRate/2-100]);
	var cutdown = \cutdown.ar(s.sampleRate/2, spec:[5,s.sampleRate/2-100]);
	x = LFTri.ar(xr).range( xmin, xmax );
	r = LFNoise1.ar(rr).range(0.1, 2);
	out = FISGen.ar( x, r, niters, gain:0.1, function:fun );
	out = LeakDC.ar(out);
	out = HPF.ar(out,cutdown);
	out = LPF.ar(out,cutup);
	out = Limiter.ar( out, level:0.9, dur:0.01);
});
Ndef('fiss').set('fun', 0, 'cutup', 19078.372952471, 'xrate', 60.0, 'niters', 2.0472440944882, 'rrate', 7.9732283464567, 'xrate', 54.0, 'rr1', 0.04199994114699, 'fadeTime', 4, 'cutdown', 100, 'xmin', -2.1496062992126, 'xmax', 1.7716535433071);
Ndef('fiss').play;
);



