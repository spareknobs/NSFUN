
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// NLIIR
// "Bended" IIR Oscillators
// riccardo marogna 2026
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

#pragma once

#include "SC_PlugIn.hpp"

namespace NLIIR {

static const int  M = 2048;

enum function {
        kSine=0,
        kCos,
        kTan,
        kTanh,
        kSinCos,
        kCosSin,
        kSinCos2,
        kCosSin2,
        kSinTan,
        kSinCosTan,
        knfunctions
    };

class NLIIR : public SCUnit {
public:
    NLIIR();

private:
    void next(int nSamples);
    float _y[M];
    int _n{0};
    function _funct{kSine};
    RGen& _rgen;
};

} // namespace NLIIR
