
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// NLIIR
// "Bended" IIR Oscillators
// riccardo marogna 2026
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

#include "NLIIR.hpp"

static InterfaceTable* ft;

namespace NLIIR {

NLIIR::NLIIR() : _rgen(*mParent->mRGen) {
    mCalcFunc = make_calc_function<NLIIR, &NLIIR::next>();
    // initial value of the whole history buffer (input 9, read once at construction)
    std::fill(_y, _y + M, in0(9));
    next(1);
}

void NLIIR::next(int nSamples) {
    
    const float* x0 = in(0);
    float* out0 = out(0);
    float a1 = sc_clip( in0(1), 0, 10 );
    float a2 = sc_clip( in0(2), -10, 0 );
    int m1 = sc_clip( in0(3), 1, M-1 );
    int m2 = sc_clip( in0(4), 1, M-1 );
    function fun = (function)sc_clip( in0(5), 0, knfunctions-1);
    float g = in0(6);
    float sgain = in0(7);
    float tgain = in0(8);
    int vs = nSamples;

    switch (fun){
        case kSine:
            do {
                _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M );
                int n2 = sc_wrap( _n - m2, 0, M );
                float x = *x0++;
                _y[_n] = x + sinf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kCos:
            do {
                  _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + cosf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kTan:
            do {
                 _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + tanf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins( _y[_n] / g );
                _n += 1;
            } while (--vs);
            break;
        case kTanh:
            do {
                 _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + tanhf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kSinCos:
            do {
                 _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + a1 * sinf(  _y[n1] ) + a2 * cosf(  _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kCosSin:
            do {
                _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + a1 * cosf(  _y[n1] ) + a2 * sinf(  _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kSinCos2:
            do {
                 _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + sinf( a1 *  _y[n1] ) +  cosf( a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kCosSin2:
            do {
                 _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + sinf( a1 *  _y[n1] ) +cosf(  a2 *  _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kSinTan:
            do {
                _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + a1 * sinf( _y[n1] ) + a2 * tanf( _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        case kSinCosTan:
            do {
                _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + sgain * ( a1 * sinf( _y[n1] ) + a2 * cosf( _y[n2] ) )
                           + tgain * tanf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]);
                _n += 1;
            } while (--vs);
            break;
        default:
            do {
                _n = sc_wrap( _n, 0, M - 1 );
                int n1 = sc_wrap( _n - m1, 0, M - 1 );
                int n2 = sc_wrap( _n - m2, 0, M - 1 );
                float x = *x0++;
                _y[_n] = x + tanf( a1 * _y[n1] + a2 * _y[n2] );
                *out0++ = zapgremlins(_y[_n]/g);
                _n += 1;
            } while (--vs);
            break;
    }
}

} // namespace NLIIR


PluginLoad(NLIIRUGens) {
    ft = inTable;
    registerUnit<NLIIR::NLIIR>(ft, "NLIIR", false);
}
