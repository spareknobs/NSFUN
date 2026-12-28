/************************************************************ 
Functional Iteration Synthesis
After Agostino Di Scipio's functional iteration synthesis 
(see Di Scipio, "The Synthesis of Environmental Sound Textures 
by Iterated Nonlinear Functions, and its Ecological Relevance 
to Perceptual Modeling", Journal of New Music Research, 2002).
*************************************************************/

#include "FISGen.hpp"

static InterfaceTable* ft;

namespace FISGen {

FISGen::FISGen() : _rgen(*mParent->mRGen) {
    mCalcFunc = make_calc_function<FISGen, &FISGen::next>();
    next(1);
    //printf("loading: FISGen v 0.1 \n");
}

void FISGen::next(int nSamples) {
    
    const float* x0 = in(0);
    const float* r0 = in(1);
    float* output0 = out(0);
    int niters = sc_clip( in0(2), 0, 1000 );
    float gain = sc_clip( in0(3), 0.f, 100.f );
    function fun = (function)sc_clip( in0(4), 0, knfunctions );
    int vs = nSamples;
    //printf("FISGen niters=%d, gain=%f, fun=%d\n", niters, gain, fun);
    
    do {
        float x = *x0++;
        float r = *r0++;
        float vout = 0; 
    
        switch (fun){
            case kSine:
                for ( int n=0; n < niters; ++n ) {
                    x = sin(r*x);
                }
            break;
            case kParabolic:
                for ( int n=0; n < niters; ++n ) {
                    x = r * x * x;
                }
            break;
            case kTanh:
                for ( int n=0; n < niters; ++n ) {
                    x = tanh( r * x );
                }
            break;
            case kLogistic:
                for ( int n=0; n < niters; ++n ) {
                    x = r * x * (1.0 - x );
                }
            break;
            default:
                for ( int n=0; n < niters; ++n ) {
                    x = sin(r*x);
                }
            break;
        }

        *output0++ = zapgremlins(x) * gain;

    } while (--vs);
}

} // namespace FISGen


PluginLoad(FISGenUGens) {
    ft = inTable;
    registerUnit<FISGen::FISGen>(ft, "FISGen", false);
}
