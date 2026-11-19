RSGen : UGen {
	*ar { arg in, dur=1.0, a=3, ival=1, gate=0, loop=0, drive=0;
		^this.multiNew('audio', in, dur, a, ival, gate, loop, drive);
	}

	checkInputs {
		^this.checkValidInputs;
	}
}
