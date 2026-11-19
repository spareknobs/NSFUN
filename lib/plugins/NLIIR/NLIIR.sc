NLIIR : UGen {
	*ar { arg in, a1=0.998, a2 = -0.999, m1=1, m2=2, function=0, g=1;
		^this.multiNew('audio', in, a1, a2, m1, m2, function, g);
	}

	checkInputs {
		^this.checkValidInputs;
	}
}
