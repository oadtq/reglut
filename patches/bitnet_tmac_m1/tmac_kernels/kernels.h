#include "stdint.h"
#ifdef __cplusplus
extern "C"
#endif
 int32_t qgemm_lut_t1_int8_m512_k2048_n1_b2(void* A, void* LUT, void* Scales, void* LUT_Scales, void* LUT_Biases, void* C);
#ifdef __cplusplus
extern "C"
#endif
 int32_t preprocessor_t1_int8_m4096_k2048_n1_b2(void* B, void* LUT_Scales, void* LUT_Biases, void* QLUT);
#ifdef __cplusplus
extern "C"
#endif
 int32_t qgemm_lut_t1_int8_m128_k2048_n1_b2(void* A, void* LUT, void* Scales, void* LUT_Scales, void* LUT_Biases, void* C);
#ifdef __cplusplus
extern "C"
#endif
 int32_t preprocessor_t1_int8_m2048_k2048_n1_b2(void* B, void* LUT_Scales, void* LUT_Biases, void* QLUT);
#ifdef __cplusplus
extern "C"
#endif
 int32_t qgemm_lut_t1_int8_m256_k2048_n1_b2(void* A, void* LUT, void* Scales, void* LUT_Scales, void* LUT_Biases, void* C);
#ifdef __cplusplus
extern "C"
#endif
 int32_t preprocessor_t1_int8_m16384_k2048_n1_b2(void* B, void* LUT_Scales, void* LUT_Biases, void* QLUT);
#ifdef __cplusplus
extern "C"
#endif
 int32_t qgemm_lut_t1_int8_m1024_k8192_n1_b2(void* A, void* LUT, void* Scales, void* LUT_Scales, void* LUT_Biases, void* C);
#ifdef __cplusplus
extern "C"
#endif
 int32_t preprocessor_t1_int8_m4096_k8192_n1_b2(void* B, void* LUT_Scales, void* LUT_Biases, void* QLUT);inline int qgemm_lut_int8(int m, int k, int n, int b, void* A, void* LUT, void* Scales, void* LUT_Scales, void* LUT_Biases, void* C) {

    if (m == 512 && k == 2048 && n == 1 && b == 2) return qgemm_lut_t1_int8_m512_k2048_n1_b2(A, LUT, Scales, LUT_Scales, LUT_Biases, C);

    if (m == 128 && k == 2048 && n == 1 && b == 2) return qgemm_lut_t1_int8_m128_k2048_n1_b2(A, LUT, Scales, LUT_Scales, LUT_Biases, C);

    if (m == 256 && k == 2048 && n == 1 && b == 2) return qgemm_lut_t1_int8_m256_k2048_n1_b2(A, LUT, Scales, LUT_Scales, LUT_Biases, C);

    if (m == 1024 && k == 8192 && n == 1 && b == 2) return qgemm_lut_t1_int8_m1024_k8192_n1_b2(A, LUT, Scales, LUT_Scales, LUT_Biases, C);

    return -1;
}
inline int preprocessor_int8(int m, int k, int n, int b, void* B, void* LUT_Scales, void* LUT_Biases, void* QLUT) {

    if (m == 4096 && k == 2048 && n == 1 && b == 2) return preprocessor_t1_int8_m4096_k2048_n1_b2(B, LUT_Scales, LUT_Biases, QLUT);

    if (m == 2048 && k == 2048 && n == 1 && b == 2) return preprocessor_t1_int8_m2048_k2048_n1_b2(B, LUT_Scales, LUT_Biases, QLUT);

    if (m == 16384 && k == 2048 && n == 1 && b == 2) return preprocessor_t1_int8_m16384_k2048_n1_b2(B, LUT_Scales, LUT_Biases, QLUT);

    if (m == 4096 && k == 8192 && n == 1 && b == 2) return preprocessor_t1_int8_m4096_k8192_n1_b2(B, LUT_Scales, LUT_Biases, QLUT);

    return -1;
}
