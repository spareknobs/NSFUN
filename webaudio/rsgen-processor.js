// ============================================================
//  rsgen-processor.js   (runs on the AudioWorklet / audio thread)
// ------------------------------------------------------------
//  Web Audio port of the SuperCollider "RSGen" UGen.
//
//  RSGen = Recurrent Sequences. Unlike a filter, this is a
//  self-referential INTEGER-INDEX sequence generator. It fills a
//  buffer y[] where each new sample is the sum of two EARLIER samples,
//  but the indices of those earlier samples are themselves derived from
//  previous sample values. That feedback-through-indexing produces the
//  characteristic metallic / buzzing / turbulent timbres.
//
//  Core recurrence (from RSGen.cpp header):
//      y[n] = y[ wrap(int(y[n-3]) - a) ] + y[ n - int(y[n-2]) ]
//
//  Mechanics faithfully ported from the C++ next():
//    - Buffer length M = clip(sampleRate*dur, 64, Mmax).
//    - _n starts at 3 (3 samples must be seeded first) and advances by
//      _dir (+1 normally).
//    - On trigger/init: y[0..2] = ival, filled = 3. A lazy reader yr(i)
//      returns the written value if i < filled, else ival.
//    - DC-trend removal: sig = y[_n] / (_n + 1000).
//    - Transient cut: first 50 samples output 0.
//    - loop: at either buffer end, _dir *= -1 (ping-pong).
//    - drive: input x in [0,1] sets _n directly (scrub) instead of
//      auto-advancing.
//    - Output: zapgremlins(sig * 10).
//
//  SC args (RSGen.sc):  in, dur=1.0, a=3, ival=1, gate=0, loop=0, drive=0
//
//  NOTE: raw RSGen output has strong DC and wild dynamics; the SC test
//  patches always follow it with LeakDC + Compander + Limiter. For a
//  playable standalone app we add a DC blocker + soft tanh limiter after
//  the generator (see the tail of process()). Turn "tame" off to hear
//  the raw signal.
// ============================================================

const Mmax = 48000 * 10; // 10 seconds at 48k, matching the C++ cap.

function zapgremlins(x) {
  if (!Number.isFinite(x)) return 0;
  if (x < 1e-15 && x > -1e-15) return 0;
  return x;
}

// Clip helper (SuperCollider sc_clip).
function clip(x, lo, hi) { return x < lo ? lo : (x > hi ? hi : x); }
// Wrap an integer into [lo, hi] inclusive (SuperCollider sc_wrap-ish).
function wrapInt(i, lo, hi) {
  const n = hi - lo + 1;
  let r = (i - lo) % n;
  if (r < 0) r += n;
  return lo + r;
}

class RSGenProcessor extends AudioWorkletProcessor {
  static get parameterDescriptors() {
    return [
      // dur: sequence length in seconds -> buffer length M.
      // Default 5 to match the SC "\metallic" example (dur=5, a=2000, ival=21).
      { name: "dur",   defaultValue: 5,    minValue: 0.01, maxValue: 10,    automationRate: "k-rate" },
      // a: the parameter subtracted inside the first index. Big effect on
      //    timbre. Test patches use ~1000..12000.
      { name: "a",     defaultValue: 2000, minValue: 0,    maxValue: Mmax,  automationRate: "k-rate" },
      // ival: initial/seed value (also the value of unwritten slots).
      { name: "ival",  defaultValue: 21,   minValue: 0,    maxValue: Mmax,  automationRate: "k-rate" },
      // loop: 0/1. Ping-pong through the buffer instead of stopping.
      { name: "loop",  defaultValue: 0,    minValue: 0,    maxValue: 1,     automationRate: "k-rate" },
      // drive: 0/1. When 1, the input (0..1) sets the buffer index.
      { name: "drive", defaultValue: 0,    minValue: 0,    maxValue: 1,     automationRate: "k-rate" },
      // driveRate: in this standalone app there's no `in` bus, so when
      //   drive is on we generate an internal 0..1 LFO to scrub the
      //   index. This is its rate in Hz. (App addition.)
      { name: "driveRate", defaultValue: 0.2, minValue: 0.01, maxValue: 20, automationRate: "k-rate" },
      // tame: 0/1. Apply the DC-blocker + soft limiter (app addition).
      { name: "tame",  defaultValue: 1,    minValue: 0,    maxValue: 1,     automationRate: "k-rate" },
      // Output level.
      { name: "amplitude", defaultValue: 0.3, minValue: 0, maxValue: 1,     automationRate: "k-rate" },
    ];
  }

  constructor() {
    super();
    // The sequence buffer and its bookkeeping (see header).
    this._y = new Float32Array(Mmax);
    this._M = 0;
    this._ival = 0;
    this._n = 3;
    this._filled = 0;
    this._dir = 1;
    this._enaTcut = 0;
    this._init = 1;      // force a reset on the first block
    this._prevGate = false;

    // Internal drive-LFO phase (0..1 ramp) for the standalone app.
    this._drivePhase = 0;

    // --- Post-processing chain state (LeakDC -> Compander -> Limiter),
    //     replicating the SC test patches so the quiet AC detail riding
    //     on the generator's DC is brought forward. ---
    // LeakDC one-pole high pass.
    this._dcX1 = 0;
    this._dcY1 = 0;
    // Compander envelope follower (tracks signal level).
    this._compEnv = 0;
    // Limiter peak follower.
    this._limEnv = 0;

    // A trigger message from the UI acts like the SC `gate` going high:
    // it resets and regenerates the sequence.
    this._triggerPending = false;
    this.port.onmessage = (event) => {
      if (event.data && event.data.type === "trigger") {
        this._triggerPending = true;
      }
    };
  }

  process(inputs, outputs, parameters) {
    const output = outputs[0];
    const channel = output[0];

    const dur   = parameters.dur[0];
    const a     = clip(parameters.a[0], 0, Mmax);
    const ival  = clip(parameters.ival[0], 0, Mmax);
    const loop  = parameters.loop[0] > 0.5;
    const drive = parameters.drive[0] > 0.5;
    const driveRate = parameters.driveRate[0];
    const tame  = parameters.tame[0] > 0.5;
    const amp   = parameters.amplitude[0];

    // Buffer length from dur, clamped like the C++.
    this._M = clip(Math.floor(sampleRate * dur), 64, Mmax) | 0;
    this._ival = ival;

    // reset rw direction if loop disabled
    if (!loop) this._dir = 1;

    // A pending UI trigger behaves like the gate rising edge.
    const trig = this._triggerPending;
    this._triggerPending = false;

    const reset = (this._init || trig);
    if (reset) {
      this._n = 3;
      this._y[0] = this._ival;
      this._y[1] = this._ival;
      this._y[2] = this._ival;
      this._filled = 3;
      this._enaTcut = 1;
      this._init = 0;
      this._drivePhase = 0;
    }

    // lazy read: returns ival for any index not yet written.
    const yr = (i) => (i < this._filled ? this._y[i] : this._ival);

    const driveInc = driveRate / sampleRate; // 0..1 ramp per sample

    for (let s = 0; s < channel.length; s++) {
      // In drive mode, an internal 0..1 triangle LFO scrubs the index
      // (stands in for the SC `in` bus). Otherwise _n auto-advances.
      if (drive) {
        // triangle 0..1..0
        const tri = 1 - Math.abs(2 * this._drivePhase - 1);
        this._n = (clip(tri, 0, 1) * (this._M - 1)) | 0;
        this._drivePhase += driveInc;
        if (this._drivePhase >= 1) this._drivePhase -= 1;
      }

      let sig = 0;

      if (this._n < this._M) {
        this._y[this._n] = this._ival; // pre-seed slot so yr(_n) is safe
        this._filled = this._n + 1;

        const n1  = (yr(this._n - 3) - a) | 0;
        const nn1 = wrapInt(n1, 0, this._M - 1);
        const n2  = this._n - (yr(this._n - 2) | 0);
        const nn2 = wrapInt(n2, 0, this._M - 1);
        this._y[this._n] = yr(nn1) + yr(nn2);

        // remove DC trend (divide by position + offset)
        sig = this._y[this._n] / (this._n + 1000);

        // cut initial transient
        if (this._enaTcut && this._n < 50) sig = 0;

        // loop: reverse direction at either end
        if (loop && (this._n === this._M - 1 || this._n === 0)) {
          this._dir *= -1;
        }

        if (!drive) this._n += this._dir;

        if (this._n >= 50) this._enaTcut = 0;
      }

      // The raw generator output (matches the C++ exactly).
      let out = zapgremlins(sig * 10);

      // --- Post-processing chain (on by default via "tame") ---
      // Faithful to the SC test patches: LeakDC -> Compander -> Limiter.
      // Without this, the useful signal is a tiny AC wiggle buried under
      // a large DC offset, so it sounds dull/quiet.
      if (tame) {
        // 1) LeakDC: one-pole high pass, y = x - x1 + 0.995*y1.
        const dc = out - this._dcX1 + 0.995 * this._dcY1;
        this._dcX1 = out;
        this._dcY1 = dc;
        out = dc;

        // 2) Compander (upward expansion of quiet detail). We track a
        //    smoothed level and, below the threshold, apply makeup gain
        //    (slopeBelow=1 keeps quiet parts, the makeup mul=2 lifts
        //    everything; slopeAbove<1 compresses loud parts). This is a
        //    simplified but behaviourally-close version of SC Compander
        //    with thresh=0.7, slopeAbove=0.25, mul=2.
        const absx = Math.abs(out);
        // attack/release envelope (clampTime ~1ms, relaxTime ~10ms).
        const atk = Math.exp(-1 / (0.001 * sampleRate));
        const rel = Math.exp(-1 / (0.010 * sampleRate));
        const coef = absx > this._compEnv ? atk : rel;
        this._compEnv = absx + coef * (this._compEnv - absx);

        const thresh = 0.7, slopeAbove = 0.25, makeup = 2;
        let gain = makeup;
        if (this._compEnv > thresh) {
          // Above threshold, compress: reduce gain as level exceeds thresh.
          gain = makeup * Math.pow(this._compEnv / thresh, slopeAbove - 1);
        }
        out *= gain;

        // 3) Limiter: fast peak follower clamping to ~0.99, then a small
        //    makeup (the metallic patch multiplies by 2 post-limit but we
        //    fold that into amplitude to avoid re-clipping).
        const limThresh = 0.99;
        const limRel = Math.exp(-1 / (0.1 * sampleRate));
        const peak = Math.abs(out);
        this._limEnv = Math.max(peak, this._limEnv * limRel);
        if (this._limEnv > limThresh) {
          out *= limThresh / this._limEnv;
        }
      }

      channel[s] = out * amp;
    }

    // Copy to any additional channels.
    for (let ch = 1; ch < output.length; ch++) {
      output[ch].set(channel);
    }

    // Report the current index position back to the UI once per block
    // (cheap: ~344 msgs/sec at 44.1k). The main thread draws a meter.
    this.port.postMessage({ type: "pos", n: this._n, M: this._M });

    return true;
  }
}

registerProcessor("rsgen", RSGenProcessor);
