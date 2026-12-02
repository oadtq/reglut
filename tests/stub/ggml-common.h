#pragma once
#include "ggml.h"
#define QK_K 256
typedef struct { uint8_t qs[QK_K / 4]; ggml_half d; } block_tq2_0;  // same layout as ggml-common.h
static_assert(sizeof(block_tq2_0) == sizeof(ggml_half) + QK_K / 4, "block_tq2_0 size");
