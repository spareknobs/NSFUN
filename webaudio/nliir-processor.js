// ============================================================
//  nliir-processor.js   (runs on the AudioWorklet / audio thread)
// ------------------------------------------------------------
//  Web Audio port of the SuperCollider "NLIIR" UGen.
//
//  NLIIR = NonLinear IIR. It is a 2nd-order IIR recurrence whose
//  feedback path is passed through a nonlinear map. That nonlinearity
//  turns an ordinary resonator into a nonlinear iterative map that can
//  ring, distort, and break into chaotic/quasi-periodic behaviour.
//
//  Original C++ core loop (from NLIIR.cpp):
//
//      w  = 2*pi*freq / sampleRate
//      a1 = 2*r*cos(w)
//      a2 = -(r*r)
//      y  = x + tan( a1*y1 + a2*y2 )
//      y2 = y1;  y1 = y
//      out = zapgremlins(y)      // scrub NaN/Inf/denormals -> 0
//
//  SC arguments (from NLIIR.sc):  in, r=0.999, freq=10, function=0
//
//  NOTE ON `function`: the C++ enum declares kSine/kCos/kTanh and the
//  SC class exposes a `function` arg, but the shipped next() loop always
//  used tan() (the switch was commented out). We keep tan() as the
//  default to match real behaviour, and additionally make the selector
//  live (sine/cos/tanh/tan) since the interface intended it to choose
//  the nonlinear map. Pick "tan" to reproduce the original exactly.
// ============================================================

// Mirror the C++ zapgremlins(): if a sample is NaN, Infinity, or a
// tiny denormal, replace it with 0. Feedback through tan() can diverge,
// and this keeps a blow-up from latching the filter into garbage.
function zapgremlins(x) {
  if (!Number.isFinite(x)) return 0;      // NaN or +/-Infinity
  if (x < 1e-15 && x > -1e-15) return 0;  // denormal-ish -> 0
  return x;
}

class NLIIRProcessor extends AudioWorkletProcessor {
  static get parameterDescriptors() {
    return [
      // r: pole radius. SC default 0.999, C++ clips to [0, 1000].
      // We restrict to the musically useful [0.7, 1.0] range: below 0.7
      // the resonance is too damped to be interesting, and 1.0 is the
      // edge of stability (self-sustaining).
      { name: "r",        defaultValue: 0.999, minValue: 0.7, maxValue: 1.0,  automationRate: "k-rate" },

      // freq: sets the recurrence angle. SC default 10 (C++ clipped [0,100],
      // widened here to [0,1000]).
      { name: "freq",     defaultValue: 10,    minValue: 0,   maxValue: 1000, automationRate: "k-rate" },

      // function: 0=sine 1=cos 2=tanh 3=tan. Default 3 (tan) to match
      // the actual shipped C++ loop. Used in "direct" mode only.
      { name: "function", defaultValue: 3,     minValue: 0,   maxValue: 3,    automationRate: "k-rate" },

      // mode: which recurrence to run.
      //   0 = direct form:  y = x + f(a1*y1 + a2*y2)        (original NLIIR)
      //   1 = delayline:    y = x + a1*sin(y[n-m1]) + a2*cos(y[n-m2])
      // In delayline mode the two nonlinearities are fixed (sin & cos,
      // one per tap) and the feedback comes from a 512-sample delay line
      // tapped at adjustable delays m1 and m2.
      { name: "mode",     defaultValue: 0,     minValue: 0,   maxValue: 1,    automationRate: "k-rate" },

      // m1, m2: delay-tap lengths in samples for delayline mode.
      // Clipped to [0, M] where M = 512. m1=1, m2=2 approximates the
      // original 2nd-order spacing.
      { name: "m1",       defaultValue: 1,     minValue: 0,   maxValue: 512,  automationRate: "k-rate" },
      { name: "m2",       defaultValue: 2,     minValue: 0,   maxValue: 512,  automationRate: "k-rate" },

      // f1, f2: nonlinearity applied to each delayline term (compose the
      // equation, e.g. sin/cos, sin/tan). Same map codes as `function`:
      // 0=sin 1=cos 2=tanh 3=tan. Defaults 0/1 reproduce the original
      // hardcoded sin(m1) + cos(m2). Used in delayline mode only.
      { name: "f1",       defaultValue: 0,     minValue: 0,   maxValue: 3,    automationRate: "k-rate" },
      { name: "f2",       defaultValue: 1,     minValue: 0,   maxValue: 3,    automationRate: "k-rate" },

      // --- Controls specific to this standalone app (no `in` bus here) ---
      // The UGen takes an external `in` signal. We synthesise one so the
      // instrument is playable on its own. "excite" picks the source and
      // "inGain" scales it before it enters the map.
      // excite: 0=impulse train, 1=white noise, 2=silence (self-oscillate)
      { name: "excite",   defaultValue: 0,     minValue: 0,   maxValue: 2,    automationRate: "k-rate" },
      { name: "inGain",   defaultValue: 0.5,   minValue: 0,   maxValue: 2,    automationRate: "k-rate" },

      // impulseRate: how many impulses per second in impulse-train mode (Hz).
      { name: "impulseRate", defaultValue: 8,  minValue: 0.1, maxValue: 20,   automationRate: "k-rate" },

      // g: clipping threshold. The output is clamped to [-g, +g] then
      // divided by g:  out = clip(y, -g, +g) / g.
      // Small g -> hard clipping (dense, saturated); large g -> barely
      // clips (clean). Wide range gives a broad sweep of densities.
      // Kept above 0 to avoid divide-by-zero.
      { name: "g",        defaultValue: 1.0,   minValue: 0.0001, maxValue: 20000, automationRate: "k-rate" },

      // Final output level (safety + mixing). Not in the original UGen.
      { name: "amplitude",defaultValue: 0.3,   minValue: 0,   maxValue: 1,    automationRate: "k-rate" },
    ];
  }

  constructor() {
    super();
    // --- Direct-form state: the two previous outputs. ---
    this._y1 = 0;
    this._y2 = 0;

    // --- Delayline-form state ---
    // A circular buffer of past outputs, length M, plus a write cursor.
    // Both recurrence forms share this instrument; only one runs at a time.
    this.M = 512;
    this._buf = new Float32Array(this.M);
    this._n = 0; // write index into _buf

    // Impulse-train countdown for the excitation source.
    this._phase = 0;

    // Set true when the next block should inject a seed (re-pluck the
    // self-oscillation). We start true so it fires once at startup.
    this._seedPending = true;

    // The main thread sends { type: "trigger" } when a control gesture
    // ends (mouse released), asking us to re-seed. Message-port comms
    // is how you send events (not just AudioParam numbers) to a worklet.
    this.port.onmessage = (event) => {
      if (event.data && event.data.type === "trigger") {
        this._seedPending = true;
      }
    };
  }

  // Apply the selected nonlinear map to the feedback sum.
  _nl(fun, v) {
    switch (fun) {
      case 0: return Math.sin(v);
      case 1: return Math.cos(v);
      case 2: return Math.tanh(v);
      default: return Math.tan(v); // 3 = tan, the original behaviour
    }
  }

  process(inputs, outputs, parameters) {
    const output = outputs[0];
    const channel = output[0];

    // Read k-rate params (constant across this 128-sample block).
    const r    = parameters.r[0];
    const freq = parameters.freq[0];
    const fun  = Math.round(parameters.function[0]);
    const mode = Math.round(parameters.mode[0]);
    // Delay taps, clamped to [0, M] and integer sample counts.
    const M = this.M;
    const m1 = Math.min(M, Math.max(0, Math.round(parameters.m1[0])));
    const m2 = Math.min(M, Math.max(0, Math.round(parameters.m2[0])));
    // Per-term nonlinearities for delayline mode.
    const f1 = Math.round(parameters.f1[0]);
    const f2 = Math.round(parameters.f2[0]);
    const excite = Math.round(parameters.excite[0]);
    const inGain = parameters.inGain[0];
    const impulseRate = parameters.impulseRate[0];
    const g      = parameters.g[0];
    const amp    = parameters.amplitude[0];

    // Coefficients, exactly as in the C++.
    const w  = (2 * Math.PI * freq) / sampleRate;
    const a1 = 2 * r * Math.cos(w);
    const a2 = -(r * r);

    // Samples between impulses in impulse-train mode, from the rate (Hz).
    const impulsePeriod = Math.max(1, Math.floor(sampleRate / impulseRate));

    // --- Self-oscillation seeding (on explicit trigger) ---
    // In silence mode there's no input, so a filter at rest (y1=y2=0)
    // stays at zero forever: the recurrence never starts. We inject a
    // small kick to (re)start it, but ONLY when a trigger has been
    // requested -- the main thread posts one when a control gesture
    // ends (mouse up), so you get a single clean re-pluck per edit
    // rather than a buzz while dragging. Consumed once per trigger.
    if (excite === 2 && this._seedPending) {
      const seed = 1e-3; // small kick; the resonance grows it from here
      if (mode === 1) {
        // Seed the sample the delay line will read next so the feedback
        // has something nonzero to work with.
        this._buf[this._n] = seed;
      } else {
        this._y1 = seed;
      }
      this._seedPending = false;
    }

    for (let i = 0; i < channel.length; i++) {
      // --- Build the excitation sample x[n] (the UGen's `in`) ---
      let x = 0;
      if (excite === 0) {               // impulse train
        if (this._phase <= 0) {
          x = 1;
          this._phase = impulsePeriod;
        }
        this._phase--;
      } else if (excite === 1) {        // white noise
        x = Math.random() * 2 - 1;
      }
      // excite === 2 -> x stays 0 (let the map self-oscillate)
      x *= inGain;

      // --- The nonlinear IIR recurrence (the heart of NLIIR) ---
      let y;
      if (mode === 1) {
        // Delayline form:
        //   n  = (n + 1) mod M                 (advance write cursor)
        //   n1 = (n - m1) mod M, n2 = (n - m2) mod M   (read taps)
        //   y[n] = x + a1*f1(y[n1]) + a2*f2(y[n2])
        // f1 and f2 are independently selectable (sin/cos/tanh/tan), so
        // the two terms can be composed, e.g. sin/cos, sin/tan, tanh/sin.
        this._n = (this._n + 1) % M;
        // JS % can be negative, so add M before the modulo for the taps.
        const n1 = ((this._n - m1) % M + M) % M;
        const n2 = ((this._n - m2) % M + M) % M;

        y = x + a1 * this._nl(f1, this._buf[n1]) + a2 * this._nl(f2, this._buf[n2]);
        y = zapgremlins(y);

        this._buf[this._n] = y; // write the new output into the delay line
      } else {
        // Direct form (original NLIIR): feedback from the two previous
        // outputs through one selectable nonlinearity.
        y = x + this._nl(fun, a1 * this._y1 + a2 * this._y2);
        y = zapgremlins(y);

        this._y2 = this._y1;
        this._y1 = y;
      }

      // Output clipping:  out = clip(y, -g, +g) / g.
      // Clamp to +/- g, then normalise by g. Small g clips hard (dense),
      // large g leaves the signal mostly untouched (clean).
      let out = y;
      if (out >  g) out =  g;
      else if (out < -g) out = -g;
      out /= g;

      channel[i] = out * amp;
    }

    // Copy to any additional channels (stereo).
    for (let ch = 1; ch < output.length; ch++) {
      output[ch].set(channel);
    }
    return true;
  }
}

registerProcessor("nliir", NLIIRProcessor);
