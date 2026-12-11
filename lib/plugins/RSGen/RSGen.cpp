/************************************************************ 
Recurrent Sequences

// parametrized with a and initial value:
// y[n] = y[ int(y[n-3] - a) ] + y[ n - int(y[n-2]) ]

// The parameter and the initial state highly affect the timbre.

*************************************************************/

#include "RSGen.hpp"

static InterfaceTable* ft;

namespace RSGen {

RSGen::RSGen() : _rgen(*mParent->mRGen) {
    mCalcFunc = make_calc_function<RSGen, &RSGen::next>();
    // the unit memory comes from the server's RT pool and is NOT zeroed: after a few
    // synths have been freed it contains leftovers. In drive mode the recurrence can read
    // slots that were never written, so the buffer must start from a known state.
    memset(_y, 0, sizeof(_y));
    next(1);
    //printf("loading: RSGen v 0.1 \n");
    _init=1;

}

void RSGen::next(int nSamples) {

    const float* x0 = in(0);
    float* out0 = out(0);
    float dur  = in0(1);
    float a    = sc_clip( in0(2), 0.f, (float)Mmax );
    float ival = sc_clip( in0(3), 0.f, (float)Mmax );
    bool gate = in0(4) > 0;
    bool loop = in0(5) > 0;
    bool drive = in0(6) > 0;
    int vs = nSamples;
    
    // reset rw direction if loop disabled
    if (loop==0){
        _dir=1;
    }
    
    _Mnew = sc_clip( (int)(sampleRate() * dur), 64, Mmax );
    _M  = _Mnew;
    _ival   = ival;

    // reset buffer on trigger
    bool trig = gate > _gate;
    _gate = gate;
    bool reset = ( _init || trig );
    if (reset) {    
        _n      = 3;
        _filled = 0;   // O(1) reset — no buffer fill needed
        // seed the three indices the recurrence reads before _n advances past them
        _y[0] = _ival;
        _y[1] = _ival;
        _y[2] = _ival;
        _filled = 3;
        _ena_tcut = 1; // enable transient cut when gated
        _init = 0;
    }

    // lazy read: returns _ival for any index not yet written by the recurrence
    auto yr = [&](int i) -> float {
        if (i < 0) return 0.f;   // (drive mode: _n - 3 can be negative) never read before the buffer
        return (i < _filled) ? _y[i] : _ival;
    };

    do {

        // if drive, input controls the rd/wr index (0,1) -> (0, M)
        float x = *x0++;   

        if (drive){
            _n = (int)( sc_clip( x, 0.f, 1.f ) * (_M-1) );
        }

        float sig = 0.f;

        if (_n < _M) {
            _y[_n]  = _ival;   // pre-seed slot so yr(_n) is safe if _nn1/_nn2 land here
            _filled = _n + 1;
            _n1  = (int)(yr(_n - 3) - a);
            _nn1 = sc_wrap( _n1, 0, _M - 1 );
            _n2  = _n - (int)yr(_n - 2);
            _nn2 = sc_wrap( _n2, 0, _M - 1 );
            _y[_n] = yr(_nn1) + yr(_nn2);

            // remove DC trend
            sig = _y[_n] / (float)(_n + 1000);

            // cut initial transient
            if ( _ena_tcut && _n < 50 ) { 
                sig = 0.f; 
            }

            // if loop, reverse direction and keep on
            if ( loop && ( _n==_M-1 || _n==0 ) ){
                _dir *= -1;
                //printf("RSgen: loop \n");
            }
        
            if (drive==0){
                _n += _dir;
            }

            // switch off transient cut
            if (_n >= 50 ){
                _ena_tcut = 0;
            }
        }

        *out0++ = zapgremlins(sig * 10.f);

    } while (--vs);
}

} // namespace RSGen


PluginLoad(RSGenUGens) {
    ft = inTable;
    registerUnit<RSGen::RSGen>(ft, "RSGen", false);
}
