FISGen : UGen {
	*ar { arg in, in2, niters=8, gain=1, function=0;
		^this.multiNew('audio', in, in2, niters, gain, function);
	}

	checkInputs { ^this.checkNInputs(2); }
}
