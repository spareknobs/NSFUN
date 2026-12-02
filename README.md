NSFUN - A library for sound synthesis, written for the Supercollider Language

This repository stems from the research project: *From Sonology’s Heritage to Future Pedagogies: Non-standard, Unconventional, ‘Heretical’ Sound Synthesis in Computer Music Education*
, Lectorate "Music, Information & Society", Royal Conservatory in The Hague.

More info here: ...



NLIIR implements a second-order IIR recurrence with a nonlinear map applied in the feedback loop. The basic linear form is:

y[n] = x[n] + a1 * y[n - m1] + a2 * y[n - m2]

With a nonlinear map (e.g. sin) applied to the feedback sum, as in:

y[n] = x[n] + sin( a1 * y[n - m1] + a2 * y[n - m2] )

