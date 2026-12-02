// Minimal stand-in for ggml.h / ggml-impl.h / ggml-common.h, just enough to compile src/reglut_*.cpp standalone.
#pragma once
#include <stdint.h>
#include <string.h>
#include <math.h>
typedef uint16_t ggml_half;
static inline float ggml_stub_half_to_float(uint16_t h) {
    const uint32_t s = (h >> 15) & 1, e = (h >> 10) & 31, m = h & 1023;
    float v;
    if (e == 0) v = ldexpf((float)m, -24);
    else if (e == 31) v = m ? NAN : INFINITY;
    else v = ldexpf((float)(m + 1024), (int)e - 25);
    return s ? -v : v;
}
#define GGML_FP16_TO_FP32(x) ggml_stub_half_to_float(x)
