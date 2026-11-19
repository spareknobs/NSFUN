
#pragma once

#include "SC_PlugIn.hpp"

const int Mmax = 48000 * 10;

namespace RSGen {

class RSGen : public SCUnit {
public:
    RSGen();
private:
    void next(int nSamples);

    float _y[Mmax];
    int   _M{0};
    int   _Mnew{0};
    float _ival{0.f};
    bool  _gate{false};
    int   _n{3};      // sample counter, starts at 3 (need 3 previous samples)
    int   _filled{0}; // watermark: indices < _filled have been written; rest returns _ival
    int   _n1{0};
    int   _nn1{0};
    int   _n2{0};
    int   _nn2{0};
    int   _dir{1};
    int   _ena_tcut{0};
    int   _init{0};
    RGen& _rgen;
};

} // namespace RSGen
