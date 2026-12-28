/************************************************************ 
Functional Iteration Synthesis
After Agostino Di Scipio's functional iteration synthesis 
(see Di Scipio, "The Synthesis of Environmental Sound Textures 
by Iterated Nonlinear Functions, and its Ecological Relevance 
to Perceptual Modeling", Journal of New Music Research, 2002).
*************************************************************/

#pragma once

#include "SC_PlugIn.hpp"

namespace FISGen {

    enum function {
        kSine=0,
        kParabolic,
        kTanh,
        kLogistic,
        knfunctions
    };

class FISGen : public SCUnit {
public:
    FISGen();
    // ~FISGen();

private:
    // Calc function
    void next(int nSamples);

    float _x0{0.f};
    float _r{0.f};
    function _funct{kSine};
    RGen& _rgen;
};

} // namespace FISGen
