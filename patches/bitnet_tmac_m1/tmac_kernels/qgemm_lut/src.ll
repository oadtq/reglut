; ModuleID = 'TVMMod'
source_filename = "TVMMod"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128"
target triple = "arm64-apple-darwin23.1.0"

%0 = type { double }
%1 = type { ptr, %2, i32, %3, ptr, ptr, i64 }
%2 = type { i32, i32 }
%3 = type { i8, i8, i16 }

@__TVMAPISetLastError = linkonce dllexport local_unnamed_addr global ptr null, align 8
@.str = private constant [86 x i8] c"Assert fail: num_args == 6, qgemm_lut_t1_int8_m1024_k8192_n1_b2: num_args should be 6\00", align 1
@.str.1 = private constant [104 x i8] c"Assert fail: not T.isnullptr(args), qgemm_lut_t1_int8_m1024_k8192_n1_b2: TVMValue* arg pointer was NULL\00", align 1
@.str.2 = private constant [106 x i8] c"Assert fail: not T.isnullptr(arg_type_ids), qgemm_lut_t1_int8_m1024_k8192_n1_b2: int* type_codes was NULL\00", align 1
@.str.3 = private constant [137 x i8] c"Assert fail: A_code == 3 or A_code == 13 or A_code == 7 or A_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[0] to be pointer\00", align 1
@.str.4 = private constant [145 x i8] c"Assert fail: LUT_code == 3 or LUT_code == 13 or LUT_code == 7 or LUT_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[1] to be pointer\00", align 1
@.str.5 = private constant [157 x i8] c"Assert fail: Scales_code == 3 or Scales_code == 13 or Scales_code == 7 or Scales_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[2] to be pointer\00", align 1
@.str.6 = private constant [173 x i8] c"Assert fail: LUT_Scales_code == 3 or LUT_Scales_code == 13 or LUT_Scales_code == 7 or LUT_Scales_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[3] to be pointer\00", align 1
@.str.7 = private constant [173 x i8] c"Assert fail: LUT_Biases_code == 3 or LUT_Biases_code == 13 or LUT_Biases_code == 7 or LUT_Biases_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[4] to be pointer\00", align 1
@.str.8 = private constant [137 x i8] c"Assert fail: C_code == 3 or C_code == 13 or C_code == 7 or C_code == 4, qgemm_lut_t1_int8_m1024_k8192_n1_b2: Expect arg[5] to be pointer\00", align 1
@.str.9 = private constant [118 x i8] c"Assert fail: not T.isnullptr(A), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.10 = private constant [120 x i8] c"Assert fail: 3 == T.tvm_struct_get(A, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.ndim is expected to equal 3\00", align 1
@.str.11 = private constant [122 x i8] c"Assert fail: not T.isnullptr(LUT), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.12 = private constant [124 x i8] c"Assert fail: 3 == T.tvm_struct_get(LUT, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.ndim is expected to equal 3\00", align 1
@.str.13 = private constant [128 x i8] c"Assert fail: not T.isnullptr(Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.14 = private constant [130 x i8] c"Assert fail: 3 == T.tvm_struct_get(Scales, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.ndim is expected to equal 3\00", align 1
@.str.15 = private constant [136 x i8] c"Assert fail: not T.isnullptr(LUT_Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.16 = private constant [138 x i8] c"Assert fail: 2 == T.tvm_struct_get(LUT_Scales, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.ndim is expected to equal 2\00", align 1
@.str.17 = private constant [136 x i8] c"Assert fail: not T.isnullptr(LUT_Biases), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.18 = private constant [138 x i8] c"Assert fail: 2 == T.tvm_struct_get(LUT_Biases, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.ndim is expected to equal 2\00", align 1
@.str.19 = private constant [118 x i8] c"Assert fail: not T.isnullptr(C), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C is expected to have non-NULL DLTensor* pointer\00", align 1
@.str.20 = private constant [120 x i8] c"Assert fail: 2 == T.tvm_struct_get(C, 0, 4, \22int32\22), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.ndim is expected to equal 2\00", align 1
@.str.21 = private constant [239 x i8] c"Assert fail: T.tvm_struct_get(A, 0, 5, \22uint8\22) == T.uint8(1) and T.tvm_struct_get(A, 0, 6, \22uint8\22) == T.uint8(8) and T.tvm_struct_get(A, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.dtype is expected to be uint8\00", align 1
@.str.22 = private constant [239 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[0])\00", align 1
@.str.23 = private constant [245 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[1]) == 2048, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[1] has an unsatisfied constraint: 2048 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[1])\00", align 1
@.str.24 = private constant [243 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[2]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape[2] has an unsatisfied constraint: 512 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_shape[2])\00", align 1
@.str.25 = private constant [238 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_strides[2]) and 512 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_A_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides: expected to be compact array\00", align 1
@.str.26 = private constant [206 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(A, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(A, 0, 8, \22uint64\22)\00", align 1
@.str.27 = private constant [186 x i8] c"Assert fail: T.tvm_struct_get(A, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(A, 0, 10, \22int32\22)\00", align 1
@.str.28 = private constant [113 x i8] c"Assert fail: not T.isnullptr(A), qgemm_lut_t1_int8_m1024_k8192_n1_b2.A is expected to have non-NULL data pointer\00", align 1
@.str.29 = private constant [246 x i8] c"Assert fail: T.tvm_struct_get(LUT, 0, 5, \22uint8\22) == T.uint8(0) and T.tvm_struct_get(LUT, 0, 6, \22uint8\22) == T.uint8(8) and T.tvm_struct_get(LUT, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.dtype is expected to be int8\00", align 1
@.str.30 = private constant [245 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[0])\00", align 1
@.str.31 = private constant [251 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[1]) == 2048, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[1] has an unsatisfied constraint: 2048 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[1])\00", align 1
@.str.32 = private constant [247 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[2]) == 16, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape[2] has an unsatisfied constraint: 16 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_shape[2])\00", align 1
@.str.33 = private constant [243 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_strides[2]) and 16 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides: expected to be compact array\00", align 1
@.str.34 = private constant [212 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT, 0, 8, \22uint64\22)\00", align 1
@.str.35 = private constant [192 x i8] c"Assert fail: T.tvm_struct_get(LUT, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT, 0, 10, \22int32\22)\00", align 1
@.str.36 = private constant [198 x i8] c"Assert fail: dev_id == T.tvm_struct_get(LUT, 0, 9, \22int32\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT, 0, 9, \22int32\22)\00", align 1
@.str.37 = private constant [117 x i8] c"Assert fail: not T.isnullptr(LUT), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT is expected to have non-NULL data pointer\00", align 1
@.str.38 = private constant [262 x i8] c"Assert fail: T.tvm_struct_get(Scales, 0, 5, \22uint8\22) == T.uint8(2) and T.tvm_struct_get(Scales, 0, 6, \22uint8\22) == T.uint8(16) and T.tvm_struct_get(Scales, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.dtype is expected to be float16\00", align 1
@.str.39 = private constant [254 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[0])\00", align 1
@.str.40 = private constant [256 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[1]) == 32, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[1] has an unsatisfied constraint: 32 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[1])\00", align 1
@.str.41 = private constant [258 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[2]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape[2] has an unsatisfied constraint: 512 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_shape[2])\00", align 1
@.str.42 = private constant [253 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_strides[2]) and 512 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_Scales_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides: expected to be compact array\00", align 1
@.str.43 = private constant [221 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(Scales, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(Scales, 0, 8, \22uint64\22)\00", align 1
@.str.44 = private constant [201 x i8] c"Assert fail: T.tvm_struct_get(Scales, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(Scales, 0, 10, \22int32\22)\00", align 1
@.str.45 = private constant [207 x i8] c"Assert fail: dev_id == T.tvm_struct_get(Scales, 0, 9, \22int32\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(Scales, 0, 9, \22int32\22)\00", align 1
@.str.46 = private constant [123 x i8] c"Assert fail: not T.isnullptr(Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales is expected to have non-NULL data pointer\00", align 1
@.str.47 = private constant [278 x i8] c"Assert fail: T.tvm_struct_get(LUT_Scales, 0, 5, \22uint8\22) == T.uint8(2) and T.tvm_struct_get(LUT_Scales, 0, 6, \22uint8\22) == T.uint8(16) and T.tvm_struct_get(LUT_Scales, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.dtype is expected to be float16\00", align 1
@.str.48 = private constant [266 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[0])\00", align 1
@.str.49 = private constant [270 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[1]) == 128, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape[1] has an unsatisfied constraint: 128 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_shape[1])\00", align 1
@.str.50 = private constant [179 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Scales_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides: expected to be compact array\00", align 1
@.str.51 = private constant [233 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT_Scales, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT_Scales, 0, 8, \22uint64\22)\00", align 1
@.str.52 = private constant [213 x i8] c"Assert fail: T.tvm_struct_get(LUT_Scales, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT_Scales, 0, 10, \22int32\22)\00", align 1
@.str.53 = private constant [219 x i8] c"Assert fail: dev_id == T.tvm_struct_get(LUT_Scales, 0, 9, \22int32\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT_Scales, 0, 9, \22int32\22)\00", align 1
@.str.54 = private constant [131 x i8] c"Assert fail: not T.isnullptr(LUT_Scales), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales is expected to have non-NULL data pointer\00", align 1
@.str.55 = private constant [278 x i8] c"Assert fail: T.tvm_struct_get(LUT_Biases, 0, 5, \22uint8\22) == T.uint8(2) and T.tvm_struct_get(LUT_Biases, 0, 6, \22uint8\22) == T.uint8(16) and T.tvm_struct_get(LUT_Biases, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.dtype is expected to be float16\00", align 1
@.str.56 = private constant [266 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[0])\00", align 1
@.str.57 = private constant [270 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[1]) == 128, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape[1] has an unsatisfied constraint: 128 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_shape[1])\00", align 1
@.str.58 = private constant [179 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_LUT_Biases_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides: expected to be compact array\00", align 1
@.str.59 = private constant [233 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(LUT_Biases, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(LUT_Biases, 0, 8, \22uint64\22)\00", align 1
@.str.60 = private constant [213 x i8] c"Assert fail: T.tvm_struct_get(LUT_Biases, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(LUT_Biases, 0, 10, \22int32\22)\00", align 1
@.str.61 = private constant [219 x i8] c"Assert fail: dev_id == T.tvm_struct_get(LUT_Biases, 0, 9, \22int32\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(LUT_Biases, 0, 9, \22int32\22)\00", align 1
@.str.62 = private constant [131 x i8] c"Assert fail: not T.isnullptr(LUT_Biases), qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases is expected to have non-NULL data pointer\00", align 1
@.str.63 = private constant [242 x i8] c"Assert fail: T.tvm_struct_get(C, 0, 5, \22uint8\22) == T.uint8(2) and T.tvm_struct_get(C, 0, 6, \22uint8\22) == T.uint8(16) and T.tvm_struct_get(C, 0, 7, \22uint16\22) == T.uint16(1), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.dtype is expected to be float16\00", align 1
@.str.64 = private constant [239 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[0]) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape[0] has an unsatisfied constraint: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[0])\00", align 1
@.str.65 = private constant [243 x i8] c"Assert fail: T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[1]) == 512, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape[1] has an unsatisfied constraint: 512 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_shape[1])\00", align 1
@.str.66 = private constant [161 x i8] c"Assert fail: 1 == T.Cast(\22int32\22, qgemm_lut_t1_int8_m1024_k8192_n1_b2_C_strides[1]), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides: expected to be compact array\00", align 1
@.str.67 = private constant [206 x i8] c"Assert fail: T.uint64(0) == T.tvm_struct_get(C, 0, 8, \22uint64\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.byte_offset has an unsatisfied constraint: T.uint64(0) == T.tvm_struct_get(C, 0, 8, \22uint64\22)\00", align 1
@.str.68 = private constant [186 x i8] c"Assert fail: T.tvm_struct_get(C, 0, 10, \22int32\22) == 1, Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.device_type has an unsatisfied constraint: 1 == T.tvm_struct_get(C, 0, 10, \22int32\22)\00", align 1
@.str.69 = private constant [192 x i8] c"Assert fail: dev_id == T.tvm_struct_get(C, 0, 9, \22int32\22), Argument qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.device_id has an unsatisfied constraint: dev_id == T.tvm_struct_get(C, 0, 9, \22int32\22)\00", align 1
@.str.70 = private constant [113 x i8] c"Assert fail: not T.isnullptr(C), qgemm_lut_t1_int8_m1024_k8192_n1_b2.C is expected to have non-NULL data pointer\00", align 1
@__TVMBackendAllocWorkspace = linkonce dllexport local_unnamed_addr global ptr null, align 8
@__TVMBackendFreeWorkspace = linkonce dllexport local_unnamed_addr global ptr null, align 8
@__tvm_main__ = weak dllexport local_unnamed_addr constant [36 x i8] c"qgemm_lut_t1_int8_m1024_k8192_n1_b2\00", align 1
@llvm.global_ctors = appending global [0 x { i32, ptr, ptr }] zeroinitializer

define dllexport i32 @qgemm_lut_t1_int8_m1024_k8192_n1_b2(ptr noalias readonly %args, ptr noalias readonly %arg_type_ids, i32 %num_args, ptr noalias nocapture readnone %out_ret_value, ptr noalias nocapture readnone %out_ret_tcode, ptr noalias nocapture readnone %resource_handle) local_unnamed_addr #0 !dbg !11 {
entry:
  call void @llvm.dbg.value(metadata ptr %args, metadata !18, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.value(metadata ptr %arg_type_ids, metadata !19, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.value(metadata i32 %num_args, metadata !20, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.value(metadata ptr %out_ret_value, metadata !21, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.value(metadata ptr %out_ret_tcode, metadata !22, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.value(metadata ptr %resource_handle, metadata !23, metadata !DIExpression()), !dbg !24
  %0 = icmp eq i32 %num_args, 6, !dbg !24
  br i1 %0, label %assert_end, label %assert_fail, !dbg !24, !prof !25

common.ret:                                       ; preds = %assert_end162, %assert_fail161, %assert_fail159, %assert_fail157, %assert_fail155, %assert_fail153, %assert_fail149, %assert_fail147, %assert_fail145, %assert_fail143, %assert_fail141, %assert_fail139, %assert_fail137, %assert_fail135, %assert_fail131, %assert_fail129, %assert_fail127, %assert_fail125, %assert_fail123, %assert_fail121, %assert_fail119, %assert_fail117, %assert_fail113, %assert_fail111, %assert_fail109, %assert_fail107, %assert_fail105, %assert_fail103, %assert_fail101, %assert_fail99, %assert_fail95, %assert_fail93, %assert_fail91, %assert_fail89, %assert_fail87, %assert_fail85, %assert_fail83, %assert_fail81, %assert_fail79, %assert_fail75, %assert_fail73, %assert_fail71, %assert_fail69, %assert_fail67, %assert_fail65, %assert_fail63, %assert_fail61, %assert_fail59, %assert_fail57, %assert_fail55, %assert_fail53, %assert_fail49, %assert_fail47, %assert_fail43, %assert_fail41, %assert_fail37, %assert_fail35, %assert_fail31, %assert_fail29, %assert_fail25, %assert_fail23, %assert_fail19, %assert_fail17, %assert_fail15, %assert_fail13, %assert_fail11, %assert_fail9, %assert_fail7, %assert_fail5, %assert_fail3, %assert_fail1, %assert_fail
  %common.ret.op = phi i32 [ -1, %assert_fail ], [ -1, %assert_fail1 ], [ -1, %assert_fail3 ], [ -1, %assert_fail5 ], [ -1, %assert_fail7 ], [ -1, %assert_fail9 ], [ -1, %assert_fail11 ], [ -1, %assert_fail13 ], [ -1, %assert_fail15 ], [ -1, %assert_fail17 ], [ -1, %assert_fail19 ], [ -1, %assert_fail23 ], [ -1, %assert_fail25 ], [ -1, %assert_fail29 ], [ -1, %assert_fail31 ], [ -1, %assert_fail35 ], [ -1, %assert_fail37 ], [ -1, %assert_fail41 ], [ -1, %assert_fail43 ], [ -1, %assert_fail47 ], [ -1, %assert_fail49 ], [ -1, %assert_fail53 ], [ -1, %assert_fail55 ], [ -1, %assert_fail57 ], [ -1, %assert_fail59 ], [ -1, %assert_fail61 ], [ -1, %assert_fail63 ], [ -1, %assert_fail65 ], [ -1, %assert_fail67 ], [ -1, %assert_fail69 ], [ -1, %assert_fail71 ], [ -1, %assert_fail73 ], [ -1, %assert_fail75 ], [ -1, %assert_fail79 ], [ -1, %assert_fail81 ], [ -1, %assert_fail83 ], [ -1, %assert_fail85 ], [ -1, %assert_fail87 ], [ -1, %assert_fail89 ], [ -1, %assert_fail91 ], [ -1, %assert_fail93 ], [ -1, %assert_fail95 ], [ -1, %assert_fail99 ], [ -1, %assert_fail101 ], [ -1, %assert_fail103 ], [ -1, %assert_fail105 ], [ -1, %assert_fail107 ], [ -1, %assert_fail109 ], [ -1, %assert_fail111 ], [ -1, %assert_fail113 ], [ -1, %assert_fail117 ], [ -1, %assert_fail119 ], [ -1, %assert_fail121 ], [ -1, %assert_fail123 ], [ -1, %assert_fail125 ], [ -1, %assert_fail127 ], [ -1, %assert_fail129 ], [ -1, %assert_fail131 ], [ -1, %assert_fail135 ], [ -1, %assert_fail137 ], [ -1, %assert_fail139 ], [ -1, %assert_fail141 ], [ -1, %assert_fail143 ], [ -1, %assert_fail145 ], [ -1, %assert_fail147 ], [ -1, %assert_fail149 ], [ -1, %assert_fail153 ], [ -1, %assert_fail155 ], [ -1, %assert_fail157 ], [ -1, %assert_fail159 ], [ -1, %assert_fail161 ], [ %323, %assert_end162 ]
  ret i32 %common.ret.op, !dbg !24

assert_fail:                                      ; preds = %entry
  %1 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %1(ptr nonnull @.str), !dbg !24
  br label %common.ret

assert_end:                                       ; preds = %entry
  %.not = icmp eq ptr %args, null, !dbg !24
  br i1 %.not, label %assert_fail1, label %assert_end2, !dbg !24, !prof !29

assert_fail1:                                     ; preds = %assert_end
  %2 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %2(ptr nonnull @.str.1), !dbg !24
  br label %common.ret

assert_end2:                                      ; preds = %assert_end
  %.not169 = icmp eq ptr %arg_type_ids, null, !dbg !24
  br i1 %.not169, label %assert_fail3, label %assert_end4, !dbg !24, !prof !29

assert_fail3:                                     ; preds = %assert_end2
  %3 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %3(ptr nonnull @.str.2), !dbg !24
  br label %common.ret

assert_end4:                                      ; preds = %assert_end2
  %A.code = load i32, ptr %arg_type_ids, align 4, !dbg !24, !tbaa !30
  call void @llvm.dbg.declare(metadata i32 %A.code, metadata !41, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %A.code, metadata !41, metadata !DIExpression()), !dbg !24
  switch i32 %A.code, label %assert_fail5 [
    i32 13, label %assert_end6
    i32 7, label %assert_end6
    i32 4, label %assert_end6
    i32 3, label %assert_end6
  ], !dbg !24

assert_fail5:                                     ; preds = %assert_end4
  %4 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %4(ptr nonnull @.str.3), !dbg !24
  br label %common.ret

assert_end6:                                      ; preds = %assert_end4, %assert_end4, %assert_end4, %assert_end4
  %5 = getelementptr inbounds i32, ptr %arg_type_ids, i64 1, !dbg !24
  %LUT.code = load i32, ptr %5, align 4, !dbg !24, !tbaa !42
  call void @llvm.dbg.declare(metadata i32 %LUT.code, metadata !44, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %LUT.code, metadata !44, metadata !DIExpression()), !dbg !24
  switch i32 %LUT.code, label %assert_fail7 [
    i32 13, label %assert_end8
    i32 7, label %assert_end8
    i32 4, label %assert_end8
    i32 3, label %assert_end8
  ], !dbg !24

assert_fail7:                                     ; preds = %assert_end6
  %6 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %6(ptr nonnull @.str.4), !dbg !24
  br label %common.ret

assert_end8:                                      ; preds = %assert_end6, %assert_end6, %assert_end6, %assert_end6
  %7 = getelementptr inbounds i32, ptr %arg_type_ids, i64 2, !dbg !24
  %Scales.code = load i32, ptr %7, align 4, !dbg !24, !tbaa !45
  call void @llvm.dbg.declare(metadata i32 %Scales.code, metadata !48, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %Scales.code, metadata !48, metadata !DIExpression()), !dbg !24
  switch i32 %Scales.code, label %assert_fail9 [
    i32 13, label %assert_end10
    i32 7, label %assert_end10
    i32 4, label %assert_end10
    i32 3, label %assert_end10
  ], !dbg !24

assert_fail9:                                     ; preds = %assert_end8
  %8 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %8(ptr nonnull @.str.5), !dbg !24
  br label %common.ret

assert_end10:                                     ; preds = %assert_end8, %assert_end8, %assert_end8, %assert_end8
  %9 = getelementptr inbounds i32, ptr %arg_type_ids, i64 3, !dbg !24
  %LUT_Scales.code = load i32, ptr %9, align 4, !dbg !24, !tbaa !49
  call void @llvm.dbg.declare(metadata i32 %LUT_Scales.code, metadata !51, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %LUT_Scales.code, metadata !51, metadata !DIExpression()), !dbg !24
  switch i32 %LUT_Scales.code, label %assert_fail11 [
    i32 13, label %assert_end12
    i32 7, label %assert_end12
    i32 4, label %assert_end12
    i32 3, label %assert_end12
  ], !dbg !24

assert_fail11:                                    ; preds = %assert_end10
  %10 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %10(ptr nonnull @.str.6), !dbg !24
  br label %common.ret

assert_end12:                                     ; preds = %assert_end10, %assert_end10, %assert_end10, %assert_end10
  %11 = getelementptr inbounds i32, ptr %arg_type_ids, i64 4, !dbg !24
  %LUT_Biases.code = load i32, ptr %11, align 4, !dbg !24, !tbaa !52
  call void @llvm.dbg.declare(metadata i32 %LUT_Biases.code, metadata !56, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %LUT_Biases.code, metadata !56, metadata !DIExpression()), !dbg !24
  switch i32 %LUT_Biases.code, label %assert_fail13 [
    i32 13, label %assert_end14
    i32 7, label %assert_end14
    i32 4, label %assert_end14
    i32 3, label %assert_end14
  ], !dbg !24

assert_fail13:                                    ; preds = %assert_end12
  %12 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %12(ptr nonnull @.str.7), !dbg !24
  br label %common.ret

assert_end14:                                     ; preds = %assert_end12, %assert_end12, %assert_end12, %assert_end12
  %13 = getelementptr inbounds i32, ptr %arg_type_ids, i64 5, !dbg !24
  %C.code = load i32, ptr %13, align 4, !dbg !24, !tbaa !57
  call void @llvm.dbg.declare(metadata i32 %C.code, metadata !59, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %C.code, metadata !59, metadata !DIExpression()), !dbg !24
  switch i32 %C.code, label %assert_fail15 [
    i32 13, label %assert_end16
    i32 7, label %assert_end16
    i32 4, label %assert_end16
    i32 3, label %assert_end16
  ], !dbg !24

assert_fail15:                                    ; preds = %assert_end14
  %14 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %14(ptr nonnull @.str.8), !dbg !24
  br label %common.ret

assert_end16:                                     ; preds = %assert_end14, %assert_end14, %assert_end14, %assert_end14
  %A = load ptr, ptr %args, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %A, metadata !60, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %A, metadata !60, metadata !DIExpression()), !dbg !24
  %15 = getelementptr inbounds %0, ptr %args, i64 1, !dbg !24
  %LUT = load ptr, ptr %15, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT, metadata !61, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT, metadata !61, metadata !DIExpression()), !dbg !24
  %16 = getelementptr inbounds %0, ptr %args, i64 2, !dbg !24
  %Scales = load ptr, ptr %16, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %Scales, metadata !62, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %Scales, metadata !62, metadata !DIExpression()), !dbg !24
  %17 = getelementptr inbounds %0, ptr %args, i64 3, !dbg !24
  %LUT_Scales = load ptr, ptr %17, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Scales, metadata !63, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Scales, metadata !63, metadata !DIExpression()), !dbg !24
  %18 = getelementptr inbounds %0, ptr %args, i64 4, !dbg !24
  %LUT_Biases = load ptr, ptr %18, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Biases, metadata !64, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Biases, metadata !64, metadata !DIExpression()), !dbg !24
  %19 = getelementptr inbounds %0, ptr %args, i64 5, !dbg !24
  %C = load ptr, ptr %19, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %C, metadata !65, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %C, metadata !65, metadata !DIExpression()), !dbg !24
  %.not170 = icmp eq ptr %A, null, !dbg !24
  br i1 %.not170, label %assert_fail17, label %assert_end18, !dbg !24, !prof !29

assert_fail17:                                    ; preds = %assert_end16
  %20 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %20(ptr nonnull @.str.9), !dbg !24
  br label %common.ret

assert_end18:                                     ; preds = %assert_end16
  %21 = getelementptr inbounds %1, ptr %A, i64 0, i32 2, !dbg !24
  %22 = load i32, ptr %21, align 4, !dbg !24
  %23 = icmp eq i32 %22, 3, !dbg !24
  br i1 %23, label %assert_end20, label %assert_fail19, !dbg !24, !prof !25

assert_fail19:                                    ; preds = %assert_end18
  %24 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %24(ptr nonnull @.str.10), !dbg !24
  br label %common.ret

assert_end20:                                     ; preds = %assert_end18
  %25 = getelementptr inbounds %1, ptr %A, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape = load ptr, ptr %25, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape, metadata !66, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape, metadata !66, metadata !DIExpression()), !dbg !24
  %26 = getelementptr inbounds %1, ptr %A, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides = load ptr, ptr %26, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides, metadata !69, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides, metadata !69, metadata !DIExpression()), !dbg !24
  %27 = getelementptr inbounds %1, ptr %A, i64 0, i32 1, i32 1, !dbg !24
  %dev_id = load i32, ptr %27, align 4, !dbg !24
  call void @llvm.dbg.declare(metadata i32 %dev_id, metadata !70, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata i32 %dev_id, metadata !70, metadata !DIExpression()), !dbg !24
  %A164 = load ptr, ptr %A, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %A164, metadata !71, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %A164, metadata !71, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %A164, i64 64) ], !dbg !24
  %.not171 = icmp eq ptr %LUT, null, !dbg !24
  br i1 %.not171, label %assert_fail23, label %assert_end24, !dbg !24, !prof !29

assert_fail23:                                    ; preds = %assert_end20
  %28 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %28(ptr nonnull @.str.11), !dbg !24
  br label %common.ret

assert_end24:                                     ; preds = %assert_end20
  %29 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 2, !dbg !24
  %30 = load i32, ptr %29, align 4, !dbg !24
  %31 = icmp eq i32 %30, 3, !dbg !24
  br i1 %31, label %assert_end26, label %assert_fail25, !dbg !24, !prof !25

assert_fail25:                                    ; preds = %assert_end24
  %32 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %32(ptr nonnull @.str.12), !dbg !24
  br label %common.ret

assert_end26:                                     ; preds = %assert_end24
  %33 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape = load ptr, ptr %33, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape, metadata !74, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape, metadata !74, metadata !DIExpression()), !dbg !24
  %34 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides = load ptr, ptr %34, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides, metadata !75, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides, metadata !75, metadata !DIExpression()), !dbg !24
  %LUT163 = load ptr, ptr %LUT, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT163, metadata !76, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT163, metadata !76, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %LUT163, i64 64) ], !dbg !24
  %.not172 = icmp eq ptr %Scales, null, !dbg !24
  br i1 %.not172, label %assert_fail29, label %assert_end30, !dbg !24, !prof !29

assert_fail29:                                    ; preds = %assert_end26
  %35 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %35(ptr nonnull @.str.13), !dbg !24
  br label %common.ret

assert_end30:                                     ; preds = %assert_end26
  %36 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 2, !dbg !24
  %37 = load i32, ptr %36, align 4, !dbg !24
  %38 = icmp eq i32 %37, 3, !dbg !24
  br i1 %38, label %assert_end32, label %assert_fail31, !dbg !24, !prof !25

assert_fail31:                                    ; preds = %assert_end30
  %39 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %39(ptr nonnull @.str.14), !dbg !24
  br label %common.ret

assert_end32:                                     ; preds = %assert_end30
  %40 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape = load ptr, ptr %40, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape, metadata !79, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape, metadata !79, metadata !DIExpression()), !dbg !24
  %41 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides = load ptr, ptr %41, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides, metadata !80, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides, metadata !80, metadata !DIExpression()), !dbg !24
  %Scales165 = load ptr, ptr %Scales, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %Scales165, metadata !81, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %Scales165, metadata !81, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %Scales165, i64 64) ], !dbg !24
  %.not173 = icmp eq ptr %LUT_Scales, null, !dbg !24
  br i1 %.not173, label %assert_fail35, label %assert_end36, !dbg !24, !prof !29

assert_fail35:                                    ; preds = %assert_end32
  %42 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %42(ptr nonnull @.str.15), !dbg !24
  br label %common.ret

assert_end36:                                     ; preds = %assert_end32
  %43 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 2, !dbg !24
  %44 = load i32, ptr %43, align 4, !dbg !24
  %45 = icmp eq i32 %44, 2, !dbg !24
  br i1 %45, label %assert_end38, label %assert_fail37, !dbg !24, !prof !25

assert_fail37:                                    ; preds = %assert_end36
  %46 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %46(ptr nonnull @.str.16), !dbg !24
  br label %common.ret

assert_end38:                                     ; preds = %assert_end36
  %47 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape = load ptr, ptr %47, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape, metadata !84, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape, metadata !84, metadata !DIExpression()), !dbg !24
  %48 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides = load ptr, ptr %48, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides, metadata !85, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides, metadata !85, metadata !DIExpression()), !dbg !24
  %LUT_Scales166 = load ptr, ptr %LUT_Scales, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Scales166, metadata !86, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Scales166, metadata !86, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %LUT_Scales166, i64 64) ], !dbg !24
  %.not174 = icmp eq ptr %LUT_Biases, null, !dbg !24
  br i1 %.not174, label %assert_fail41, label %assert_end42, !dbg !24, !prof !29

assert_fail41:                                    ; preds = %assert_end38
  %49 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %49(ptr nonnull @.str.17), !dbg !24
  br label %common.ret

assert_end42:                                     ; preds = %assert_end38
  %50 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 2, !dbg !24
  %51 = load i32, ptr %50, align 4, !dbg !24
  %52 = icmp eq i32 %51, 2, !dbg !24
  br i1 %52, label %assert_end44, label %assert_fail43, !dbg !24, !prof !25

assert_fail43:                                    ; preds = %assert_end42
  %53 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %53(ptr nonnull @.str.18), !dbg !24
  br label %common.ret

assert_end44:                                     ; preds = %assert_end42
  %54 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape = load ptr, ptr %54, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape, metadata !87, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape, metadata !87, metadata !DIExpression()), !dbg !24
  %55 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides = load ptr, ptr %55, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides, metadata !88, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides, metadata !88, metadata !DIExpression()), !dbg !24
  %LUT_Biases167 = load ptr, ptr %LUT_Biases, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Biases167, metadata !89, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %LUT_Biases167, metadata !89, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %LUT_Biases167, i64 64) ], !dbg !24
  %.not175 = icmp eq ptr %C, null, !dbg !24
  br i1 %.not175, label %assert_fail47, label %assert_end48, !dbg !24, !prof !29

assert_fail47:                                    ; preds = %assert_end44
  %56 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %56(ptr nonnull @.str.19), !dbg !24
  br label %common.ret

assert_end48:                                     ; preds = %assert_end44
  %57 = getelementptr inbounds %1, ptr %C, i64 0, i32 2, !dbg !24
  %58 = load i32, ptr %57, align 4, !dbg !24
  %59 = icmp eq i32 %58, 2, !dbg !24
  br i1 %59, label %assert_end50, label %assert_fail49, !dbg !24, !prof !25

assert_fail49:                                    ; preds = %assert_end48
  %60 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %60(ptr nonnull @.str.20), !dbg !24
  br label %common.ret

assert_end50:                                     ; preds = %assert_end48
  %61 = getelementptr inbounds %1, ptr %C, i64 0, i32 4, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape = load ptr, ptr %61, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape, metadata !90, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape, metadata !90, metadata !DIExpression()), !dbg !24
  %62 = getelementptr inbounds %1, ptr %C, i64 0, i32 5, !dbg !24
  %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides = load ptr, ptr %62, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides, metadata !91, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides, metadata !91, metadata !DIExpression()), !dbg !24
  %C168 = load ptr, ptr %C, align 8, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %C168, metadata !92, metadata !DIExpression()), !dbg !24
  call void @llvm.dbg.declare(metadata ptr %C168, metadata !92, metadata !DIExpression()), !dbg !24
  call void @llvm.assume(i1 true) [ "align"(ptr %C168, i64 64) ], !dbg !24
  %63 = getelementptr inbounds %1, ptr %A, i64 0, i32 3, i32 0, !dbg !24
  %64 = load i8, ptr %63, align 1, !dbg !24
  %65 = icmp eq i8 %64, 1, !dbg !24
  %66 = getelementptr inbounds %1, ptr %A, i64 0, i32 3, i32 1, !dbg !24
  %67 = load i8, ptr %66, align 1, !dbg !24
  %68 = icmp eq i8 %67, 8, !dbg !24
  %69 = and i1 %65, %68, !dbg !24
  %70 = getelementptr inbounds %1, ptr %A, i64 0, i32 3, i32 2, !dbg !24
  %71 = load i16, ptr %70, align 2, !dbg !24
  %72 = icmp eq i16 %71, 1, !dbg !24
  %73 = and i1 %69, %72, !dbg !24
  br i1 %73, label %assert_end54, label %assert_fail53, !dbg !24, !prof !25

assert_fail53:                                    ; preds = %assert_end50
  %74 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %74(ptr nonnull @.str.21), !dbg !24
  br label %common.ret

assert_end54:                                     ; preds = %assert_end50
  %75 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape, align 8, !dbg !24, !tbaa !93
  %76 = and i64 %75, 4294967295, !dbg !24
  %77 = icmp eq i64 %76, 1, !dbg !24
  br i1 %77, label %assert_end56, label %assert_fail55, !dbg !24, !prof !25

assert_fail55:                                    ; preds = %assert_end54
  %78 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %78(ptr nonnull @.str.22), !dbg !24
  br label %common.ret

assert_end56:                                     ; preds = %assert_end54
  %79 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape, i64 1, !dbg !24
  %80 = load i64, ptr %79, align 8, !dbg !24, !tbaa !103
  %81 = and i64 %80, 4294967295, !dbg !24
  %82 = icmp eq i64 %81, 2048, !dbg !24
  br i1 %82, label %assert_end58, label %assert_fail57, !dbg !24, !prof !25

assert_fail57:                                    ; preds = %assert_end56
  %83 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %83(ptr nonnull @.str.23), !dbg !24
  br label %common.ret

assert_end58:                                     ; preds = %assert_end56
  %84 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape, i64 2, !dbg !24
  %85 = load i64, ptr %84, align 8, !dbg !24, !tbaa !105
  %86 = and i64 %85, 4294967295, !dbg !24
  %87 = icmp eq i64 %86, 512, !dbg !24
  br i1 %87, label %assert_end60, label %assert_fail59, !dbg !24, !prof !25

assert_fail59:                                    ; preds = %assert_end58
  %88 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %88(ptr nonnull @.str.24), !dbg !24
  br label %common.ret

assert_end60:                                     ; preds = %assert_end58
  %.not176 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides, null, !dbg !24
  br i1 %.not176, label %if_end, label %if_then, !dbg !24, !prof !29

if_then:                                          ; preds = %assert_end60
  %89 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides, i64 2, !dbg !24
  %90 = load i64, ptr %89, align 8, !dbg !24, !tbaa !108
  %91 = and i64 %90, 4294967295, !dbg !24
  %92 = icmp eq i64 %91, 1, !dbg !24
  %93 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides, i64 1, !dbg !24
  %94 = load i64, ptr %93, align 8, !dbg !24, !tbaa !118
  %95 = and i64 %94, 4294967295, !dbg !24
  %96 = icmp eq i64 %95, 512, !dbg !24
  %97 = and i1 %92, %96, !dbg !24
  br i1 %97, label %if_end, label %assert_fail61, !dbg !24, !prof !25

if_end:                                           ; preds = %if_then, %assert_end60
  %98 = getelementptr inbounds %1, ptr %A, i64 0, i32 6, !dbg !24
  %99 = load i64, ptr %98, align 8, !dbg !24
  %100 = icmp eq i64 %99, 0, !dbg !24
  br i1 %100, label %assert_end64, label %assert_fail63, !dbg !24, !prof !25

assert_fail61:                                    ; preds = %if_then
  %101 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %101(ptr nonnull @.str.25), !dbg !24
  br label %common.ret

assert_fail63:                                    ; preds = %if_end
  %102 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %102(ptr nonnull @.str.26), !dbg !24
  br label %common.ret

assert_end64:                                     ; preds = %if_end
  %103 = getelementptr inbounds %1, ptr %A, i64 0, i32 1, i32 0, !dbg !24
  %104 = load i32, ptr %103, align 4, !dbg !24
  %105 = icmp eq i32 %104, 1, !dbg !24
  br i1 %105, label %assert_end66, label %assert_fail65, !dbg !24, !prof !25

assert_fail65:                                    ; preds = %assert_end64
  %106 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %106(ptr nonnull @.str.27), !dbg !24
  br label %common.ret

assert_end66:                                     ; preds = %assert_end64
  %.not177 = icmp eq ptr %A164, null, !dbg !24
  br i1 %.not177, label %assert_fail67, label %assert_end68, !dbg !24, !prof !29

assert_fail67:                                    ; preds = %assert_end66
  %107 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %107(ptr nonnull @.str.28), !dbg !24
  br label %common.ret

assert_end68:                                     ; preds = %assert_end66
  %108 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 3, i32 0, !dbg !24
  %109 = load i8, ptr %108, align 1, !dbg !24
  %110 = icmp eq i8 %109, 0, !dbg !24
  %111 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 3, i32 1, !dbg !24
  %112 = load i8, ptr %111, align 1, !dbg !24
  %113 = icmp eq i8 %112, 8, !dbg !24
  %114 = and i1 %110, %113, !dbg !24
  %115 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 3, i32 2, !dbg !24
  %116 = load i16, ptr %115, align 2, !dbg !24
  %117 = icmp eq i16 %116, 1, !dbg !24
  %118 = and i1 %114, %117, !dbg !24
  br i1 %118, label %assert_end70, label %assert_fail69, !dbg !24, !prof !25

assert_fail69:                                    ; preds = %assert_end68
  %119 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %119(ptr nonnull @.str.29), !dbg !24
  br label %common.ret

assert_end70:                                     ; preds = %assert_end68
  %120 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape, align 8, !dbg !24, !tbaa !121
  %121 = and i64 %120, 4294967295, !dbg !24
  %122 = icmp eq i64 %121, 1, !dbg !24
  br i1 %122, label %assert_end72, label %assert_fail71, !dbg !24, !prof !25

assert_fail71:                                    ; preds = %assert_end70
  %123 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %123(ptr nonnull @.str.30), !dbg !24
  br label %common.ret

assert_end72:                                     ; preds = %assert_end70
  %124 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape, i64 1, !dbg !24
  %125 = load i64, ptr %124, align 8, !dbg !24, !tbaa !131
  %126 = and i64 %125, 4294967295, !dbg !24
  %127 = icmp eq i64 %126, 2048, !dbg !24
  br i1 %127, label %assert_end74, label %assert_fail73, !dbg !24, !prof !25

assert_fail73:                                    ; preds = %assert_end72
  %128 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %128(ptr nonnull @.str.31), !dbg !24
  br label %common.ret

assert_end74:                                     ; preds = %assert_end72
  %129 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape, i64 2, !dbg !24
  %130 = load i64, ptr %129, align 8, !dbg !24, !tbaa !133
  %131 = and i64 %130, 4294967295, !dbg !24
  %132 = icmp eq i64 %131, 16, !dbg !24
  br i1 %132, label %assert_end76, label %assert_fail75, !dbg !24, !prof !25

assert_fail75:                                    ; preds = %assert_end74
  %133 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %133(ptr nonnull @.str.32), !dbg !24
  br label %common.ret

assert_end76:                                     ; preds = %assert_end74
  %.not178 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides, null, !dbg !24
  br i1 %.not178, label %if_end78, label %if_then77, !dbg !24, !prof !29

if_then77:                                        ; preds = %assert_end76
  %134 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides, i64 2, !dbg !24
  %135 = load i64, ptr %134, align 8, !dbg !24, !tbaa !136
  %136 = and i64 %135, 4294967295, !dbg !24
  %137 = icmp eq i64 %136, 1, !dbg !24
  %138 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides, i64 1, !dbg !24
  %139 = load i64, ptr %138, align 8, !dbg !24, !tbaa !146
  %140 = and i64 %139, 4294967295, !dbg !24
  %141 = icmp eq i64 %140, 16, !dbg !24
  %142 = and i1 %137, %141, !dbg !24
  br i1 %142, label %if_end78, label %assert_fail79, !dbg !24, !prof !25

if_end78:                                         ; preds = %if_then77, %assert_end76
  %143 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 6, !dbg !24
  %144 = load i64, ptr %143, align 8, !dbg !24
  %145 = icmp eq i64 %144, 0, !dbg !24
  br i1 %145, label %assert_end82, label %assert_fail81, !dbg !24, !prof !25

assert_fail79:                                    ; preds = %if_then77
  %146 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %146(ptr nonnull @.str.33), !dbg !24
  br label %common.ret

assert_fail81:                                    ; preds = %if_end78
  %147 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %147(ptr nonnull @.str.34), !dbg !24
  br label %common.ret

assert_end82:                                     ; preds = %if_end78
  %148 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 1, i32 0, !dbg !24
  %149 = load i32, ptr %148, align 4, !dbg !24
  %150 = icmp eq i32 %149, 1, !dbg !24
  br i1 %150, label %assert_end84, label %assert_fail83, !dbg !24, !prof !25

assert_fail83:                                    ; preds = %assert_end82
  %151 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %151(ptr nonnull @.str.35), !dbg !24
  br label %common.ret

assert_end84:                                     ; preds = %assert_end82
  %152 = getelementptr inbounds %1, ptr %LUT, i64 0, i32 1, i32 1, !dbg !24
  %153 = load i32, ptr %152, align 4, !dbg !24
  %154 = icmp eq i32 %dev_id, %153, !dbg !24
  br i1 %154, label %assert_end86, label %assert_fail85, !dbg !24, !prof !25

assert_fail85:                                    ; preds = %assert_end84
  %155 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %155(ptr nonnull @.str.36), !dbg !24
  br label %common.ret

assert_end86:                                     ; preds = %assert_end84
  %.not179 = icmp eq ptr %LUT163, null, !dbg !24
  br i1 %.not179, label %assert_fail87, label %assert_end88, !dbg !24, !prof !29

assert_fail87:                                    ; preds = %assert_end86
  %156 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %156(ptr nonnull @.str.37), !dbg !24
  br label %common.ret

assert_end88:                                     ; preds = %assert_end86
  %157 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 3, i32 0, !dbg !24
  %158 = load i8, ptr %157, align 1, !dbg !24
  %159 = icmp eq i8 %158, 2, !dbg !24
  %160 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 3, i32 1, !dbg !24
  %161 = load i8, ptr %160, align 1, !dbg !24
  %162 = icmp eq i8 %161, 16, !dbg !24
  %163 = and i1 %159, %162, !dbg !24
  %164 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 3, i32 2, !dbg !24
  %165 = load i16, ptr %164, align 2, !dbg !24
  %166 = icmp eq i16 %165, 1, !dbg !24
  %167 = and i1 %163, %166, !dbg !24
  br i1 %167, label %assert_end90, label %assert_fail89, !dbg !24, !prof !25

assert_fail89:                                    ; preds = %assert_end88
  %168 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %168(ptr nonnull @.str.38), !dbg !24
  br label %common.ret

assert_end90:                                     ; preds = %assert_end88
  %169 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape, align 8, !dbg !24, !tbaa !149
  %170 = and i64 %169, 4294967295, !dbg !24
  %171 = icmp eq i64 %170, 1, !dbg !24
  br i1 %171, label %assert_end92, label %assert_fail91, !dbg !24, !prof !25

assert_fail91:                                    ; preds = %assert_end90
  %172 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %172(ptr nonnull @.str.39), !dbg !24
  br label %common.ret

assert_end92:                                     ; preds = %assert_end90
  %173 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape, i64 1, !dbg !24
  %174 = load i64, ptr %173, align 8, !dbg !24, !tbaa !159
  %175 = and i64 %174, 4294967295, !dbg !24
  %176 = icmp eq i64 %175, 32, !dbg !24
  br i1 %176, label %assert_end94, label %assert_fail93, !dbg !24, !prof !25

assert_fail93:                                    ; preds = %assert_end92
  %177 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %177(ptr nonnull @.str.40), !dbg !24
  br label %common.ret

assert_end94:                                     ; preds = %assert_end92
  %178 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape, i64 2, !dbg !24
  %179 = load i64, ptr %178, align 8, !dbg !24, !tbaa !161
  %180 = and i64 %179, 4294967295, !dbg !24
  %181 = icmp eq i64 %180, 512, !dbg !24
  br i1 %181, label %assert_end96, label %assert_fail95, !dbg !24, !prof !25

assert_fail95:                                    ; preds = %assert_end94
  %182 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %182(ptr nonnull @.str.41), !dbg !24
  br label %common.ret

assert_end96:                                     ; preds = %assert_end94
  %.not180 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides, null, !dbg !24
  br i1 %.not180, label %if_end98, label %if_then97, !dbg !24, !prof !29

if_then97:                                        ; preds = %assert_end96
  %183 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides, i64 2, !dbg !24
  %184 = load i64, ptr %183, align 8, !dbg !24, !tbaa !164
  %185 = and i64 %184, 4294967295, !dbg !24
  %186 = icmp eq i64 %185, 1, !dbg !24
  %187 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides, i64 1, !dbg !24
  %188 = load i64, ptr %187, align 8, !dbg !24, !tbaa !174
  %189 = and i64 %188, 4294967295, !dbg !24
  %190 = icmp eq i64 %189, 512, !dbg !24
  %191 = and i1 %186, %190, !dbg !24
  br i1 %191, label %if_end98, label %assert_fail99, !dbg !24, !prof !25

if_end98:                                         ; preds = %if_then97, %assert_end96
  %192 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 6, !dbg !24
  %193 = load i64, ptr %192, align 8, !dbg !24
  %194 = icmp eq i64 %193, 0, !dbg !24
  br i1 %194, label %assert_end102, label %assert_fail101, !dbg !24, !prof !25

assert_fail99:                                    ; preds = %if_then97
  %195 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %195(ptr nonnull @.str.42), !dbg !24
  br label %common.ret

assert_fail101:                                   ; preds = %if_end98
  %196 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %196(ptr nonnull @.str.43), !dbg !24
  br label %common.ret

assert_end102:                                    ; preds = %if_end98
  %197 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 1, i32 0, !dbg !24
  %198 = load i32, ptr %197, align 4, !dbg !24
  %199 = icmp eq i32 %198, 1, !dbg !24
  br i1 %199, label %assert_end104, label %assert_fail103, !dbg !24, !prof !25

assert_fail103:                                   ; preds = %assert_end102
  %200 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %200(ptr nonnull @.str.44), !dbg !24
  br label %common.ret

assert_end104:                                    ; preds = %assert_end102
  %201 = getelementptr inbounds %1, ptr %Scales, i64 0, i32 1, i32 1, !dbg !24
  %202 = load i32, ptr %201, align 4, !dbg !24
  %203 = icmp eq i32 %dev_id, %202, !dbg !24
  br i1 %203, label %assert_end106, label %assert_fail105, !dbg !24, !prof !25

assert_fail105:                                   ; preds = %assert_end104
  %204 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %204(ptr nonnull @.str.45), !dbg !24
  br label %common.ret

assert_end106:                                    ; preds = %assert_end104
  %.not181 = icmp eq ptr %Scales165, null, !dbg !24
  br i1 %.not181, label %assert_fail107, label %assert_end108, !dbg !24, !prof !29

assert_fail107:                                   ; preds = %assert_end106
  %205 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %205(ptr nonnull @.str.46), !dbg !24
  br label %common.ret

assert_end108:                                    ; preds = %assert_end106
  %206 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 3, i32 0, !dbg !24
  %207 = load i8, ptr %206, align 1, !dbg !24
  %208 = icmp eq i8 %207, 2, !dbg !24
  %209 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 3, i32 1, !dbg !24
  %210 = load i8, ptr %209, align 1, !dbg !24
  %211 = icmp eq i8 %210, 16, !dbg !24
  %212 = and i1 %208, %211, !dbg !24
  %213 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 3, i32 2, !dbg !24
  %214 = load i16, ptr %213, align 2, !dbg !24
  %215 = icmp eq i16 %214, 1, !dbg !24
  %216 = and i1 %212, %215, !dbg !24
  br i1 %216, label %assert_end110, label %assert_fail109, !dbg !24, !prof !25

assert_fail109:                                   ; preds = %assert_end108
  %217 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %217(ptr nonnull @.str.47), !dbg !24
  br label %common.ret

assert_end110:                                    ; preds = %assert_end108
  %218 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape, align 8, !dbg !24, !tbaa !177
  %219 = and i64 %218, 4294967295, !dbg !24
  %220 = icmp eq i64 %219, 1, !dbg !24
  br i1 %220, label %assert_end112, label %assert_fail111, !dbg !24, !prof !25

assert_fail111:                                   ; preds = %assert_end110
  %221 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %221(ptr nonnull @.str.48), !dbg !24
  br label %common.ret

assert_end112:                                    ; preds = %assert_end110
  %222 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape, i64 1, !dbg !24
  %223 = load i64, ptr %222, align 8, !dbg !24, !tbaa !187
  %224 = and i64 %223, 4294967295, !dbg !24
  %225 = icmp eq i64 %224, 128, !dbg !24
  br i1 %225, label %assert_end114, label %assert_fail113, !dbg !24, !prof !25

assert_fail113:                                   ; preds = %assert_end112
  %226 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %226(ptr nonnull @.str.49), !dbg !24
  br label %common.ret

assert_end114:                                    ; preds = %assert_end112
  %.not182 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides, null, !dbg !24
  br i1 %.not182, label %if_end116, label %if_then115, !dbg !24, !prof !29

if_then115:                                       ; preds = %assert_end114
  %227 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides, i64 1, !dbg !24
  %228 = load i64, ptr %227, align 8, !dbg !24, !tbaa !189
  %229 = and i64 %228, 4294967295, !dbg !24
  %230 = icmp eq i64 %229, 1, !dbg !24
  br i1 %230, label %if_end116, label %assert_fail117, !dbg !24, !prof !25

if_end116:                                        ; preds = %if_then115, %assert_end114
  %231 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 6, !dbg !24
  %232 = load i64, ptr %231, align 8, !dbg !24
  %233 = icmp eq i64 %232, 0, !dbg !24
  br i1 %233, label %assert_end120, label %assert_fail119, !dbg !24, !prof !25

assert_fail117:                                   ; preds = %if_then115
  %234 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %234(ptr nonnull @.str.50), !dbg !24
  br label %common.ret

assert_fail119:                                   ; preds = %if_end116
  %235 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %235(ptr nonnull @.str.51), !dbg !24
  br label %common.ret

assert_end120:                                    ; preds = %if_end116
  %236 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 1, i32 0, !dbg !24
  %237 = load i32, ptr %236, align 4, !dbg !24
  %238 = icmp eq i32 %237, 1, !dbg !24
  br i1 %238, label %assert_end122, label %assert_fail121, !dbg !24, !prof !25

assert_fail121:                                   ; preds = %assert_end120
  %239 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %239(ptr nonnull @.str.52), !dbg !24
  br label %common.ret

assert_end122:                                    ; preds = %assert_end120
  %240 = getelementptr inbounds %1, ptr %LUT_Scales, i64 0, i32 1, i32 1, !dbg !24
  %241 = load i32, ptr %240, align 4, !dbg !24
  %242 = icmp eq i32 %dev_id, %241, !dbg !24
  br i1 %242, label %assert_end124, label %assert_fail123, !dbg !24, !prof !25

assert_fail123:                                   ; preds = %assert_end122
  %243 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %243(ptr nonnull @.str.53), !dbg !24
  br label %common.ret

assert_end124:                                    ; preds = %assert_end122
  %.not183 = icmp eq ptr %LUT_Scales166, null, !dbg !24
  br i1 %.not183, label %assert_fail125, label %assert_end126, !dbg !24, !prof !29

assert_fail125:                                   ; preds = %assert_end124
  %244 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %244(ptr nonnull @.str.54), !dbg !24
  br label %common.ret

assert_end126:                                    ; preds = %assert_end124
  %245 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 3, i32 0, !dbg !24
  %246 = load i8, ptr %245, align 1, !dbg !24
  %247 = icmp eq i8 %246, 2, !dbg !24
  %248 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 3, i32 1, !dbg !24
  %249 = load i8, ptr %248, align 1, !dbg !24
  %250 = icmp eq i8 %249, 16, !dbg !24
  %251 = and i1 %247, %250, !dbg !24
  %252 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 3, i32 2, !dbg !24
  %253 = load i16, ptr %252, align 2, !dbg !24
  %254 = icmp eq i16 %253, 1, !dbg !24
  %255 = and i1 %251, %254, !dbg !24
  br i1 %255, label %assert_end128, label %assert_fail127, !dbg !24, !prof !25

assert_fail127:                                   ; preds = %assert_end126
  %256 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %256(ptr nonnull @.str.55), !dbg !24
  br label %common.ret

assert_end128:                                    ; preds = %assert_end126
  %257 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape, align 8, !dbg !24, !tbaa !199
  %258 = and i64 %257, 4294967295, !dbg !24
  %259 = icmp eq i64 %258, 1, !dbg !24
  br i1 %259, label %assert_end130, label %assert_fail129, !dbg !24, !prof !25

assert_fail129:                                   ; preds = %assert_end128
  %260 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %260(ptr nonnull @.str.56), !dbg !24
  br label %common.ret

assert_end130:                                    ; preds = %assert_end128
  %261 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape, i64 1, !dbg !24
  %262 = load i64, ptr %261, align 8, !dbg !24, !tbaa !209
  %263 = and i64 %262, 4294967295, !dbg !24
  %264 = icmp eq i64 %263, 128, !dbg !24
  br i1 %264, label %assert_end132, label %assert_fail131, !dbg !24, !prof !25

assert_fail131:                                   ; preds = %assert_end130
  %265 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %265(ptr nonnull @.str.57), !dbg !24
  br label %common.ret

assert_end132:                                    ; preds = %assert_end130
  %.not184 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides, null, !dbg !24
  br i1 %.not184, label %if_end134, label %if_then133, !dbg !24, !prof !29

if_then133:                                       ; preds = %assert_end132
  %266 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides, i64 1, !dbg !24
  %267 = load i64, ptr %266, align 8, !dbg !24, !tbaa !211
  %268 = and i64 %267, 4294967295, !dbg !24
  %269 = icmp eq i64 %268, 1, !dbg !24
  br i1 %269, label %if_end134, label %assert_fail135, !dbg !24, !prof !25

if_end134:                                        ; preds = %if_then133, %assert_end132
  %270 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 6, !dbg !24
  %271 = load i64, ptr %270, align 8, !dbg !24
  %272 = icmp eq i64 %271, 0, !dbg !24
  br i1 %272, label %assert_end138, label %assert_fail137, !dbg !24, !prof !25

assert_fail135:                                   ; preds = %if_then133
  %273 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %273(ptr nonnull @.str.58), !dbg !24
  br label %common.ret

assert_fail137:                                   ; preds = %if_end134
  %274 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %274(ptr nonnull @.str.59), !dbg !24
  br label %common.ret

assert_end138:                                    ; preds = %if_end134
  %275 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 1, i32 0, !dbg !24
  %276 = load i32, ptr %275, align 4, !dbg !24
  %277 = icmp eq i32 %276, 1, !dbg !24
  br i1 %277, label %assert_end140, label %assert_fail139, !dbg !24, !prof !25

assert_fail139:                                   ; preds = %assert_end138
  %278 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %278(ptr nonnull @.str.60), !dbg !24
  br label %common.ret

assert_end140:                                    ; preds = %assert_end138
  %279 = getelementptr inbounds %1, ptr %LUT_Biases, i64 0, i32 1, i32 1, !dbg !24
  %280 = load i32, ptr %279, align 4, !dbg !24
  %281 = icmp eq i32 %dev_id, %280, !dbg !24
  br i1 %281, label %assert_end142, label %assert_fail141, !dbg !24, !prof !25

assert_fail141:                                   ; preds = %assert_end140
  %282 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %282(ptr nonnull @.str.61), !dbg !24
  br label %common.ret

assert_end142:                                    ; preds = %assert_end140
  %.not185 = icmp eq ptr %LUT_Biases167, null, !dbg !24
  br i1 %.not185, label %assert_fail143, label %assert_end144, !dbg !24, !prof !29

assert_fail143:                                   ; preds = %assert_end142
  %283 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %283(ptr nonnull @.str.62), !dbg !24
  br label %common.ret

assert_end144:                                    ; preds = %assert_end142
  %284 = getelementptr inbounds %1, ptr %C, i64 0, i32 3, i32 0, !dbg !24
  %285 = load i8, ptr %284, align 1, !dbg !24
  %286 = icmp eq i8 %285, 2, !dbg !24
  %287 = getelementptr inbounds %1, ptr %C, i64 0, i32 3, i32 1, !dbg !24
  %288 = load i8, ptr %287, align 1, !dbg !24
  %289 = icmp eq i8 %288, 16, !dbg !24
  %290 = and i1 %286, %289, !dbg !24
  %291 = getelementptr inbounds %1, ptr %C, i64 0, i32 3, i32 2, !dbg !24
  %292 = load i16, ptr %291, align 2, !dbg !24
  %293 = icmp eq i16 %292, 1, !dbg !24
  %294 = and i1 %290, %293, !dbg !24
  br i1 %294, label %assert_end146, label %assert_fail145, !dbg !24, !prof !25

assert_fail145:                                   ; preds = %assert_end144
  %295 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %295(ptr nonnull @.str.63), !dbg !24
  br label %common.ret

assert_end146:                                    ; preds = %assert_end144
  %296 = load i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape, align 8, !dbg !24, !tbaa !221
  %297 = and i64 %296, 4294967295, !dbg !24
  %298 = icmp eq i64 %297, 1, !dbg !24
  br i1 %298, label %assert_end148, label %assert_fail147, !dbg !24, !prof !25

assert_fail147:                                   ; preds = %assert_end146
  %299 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %299(ptr nonnull @.str.64), !dbg !24
  br label %common.ret

assert_end148:                                    ; preds = %assert_end146
  %300 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape, i64 1, !dbg !24
  %301 = load i64, ptr %300, align 8, !dbg !24, !tbaa !231
  %302 = and i64 %301, 4294967295, !dbg !24
  %303 = icmp eq i64 %302, 512, !dbg !24
  br i1 %303, label %assert_end150, label %assert_fail149, !dbg !24, !prof !25

assert_fail149:                                   ; preds = %assert_end148
  %304 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %304(ptr nonnull @.str.65), !dbg !24
  br label %common.ret

assert_end150:                                    ; preds = %assert_end148
  %.not186 = icmp eq ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides, null, !dbg !24
  br i1 %.not186, label %if_end152, label %if_then151, !dbg !24, !prof !29

if_then151:                                       ; preds = %assert_end150
  %305 = getelementptr inbounds i64, ptr %qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides, i64 1, !dbg !24
  %306 = load i64, ptr %305, align 8, !dbg !24, !tbaa !233
  %307 = and i64 %306, 4294967295, !dbg !24
  %308 = icmp eq i64 %307, 1, !dbg !24
  br i1 %308, label %if_end152, label %assert_fail153, !dbg !24, !prof !25

if_end152:                                        ; preds = %if_then151, %assert_end150
  %309 = getelementptr inbounds %1, ptr %C, i64 0, i32 6, !dbg !24
  %310 = load i64, ptr %309, align 8, !dbg !24
  %311 = icmp eq i64 %310, 0, !dbg !24
  br i1 %311, label %assert_end156, label %assert_fail155, !dbg !24, !prof !25

assert_fail153:                                   ; preds = %if_then151
  %312 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %312(ptr nonnull @.str.66), !dbg !24
  br label %common.ret

assert_fail155:                                   ; preds = %if_end152
  %313 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %313(ptr nonnull @.str.67), !dbg !24
  br label %common.ret

assert_end156:                                    ; preds = %if_end152
  %314 = getelementptr inbounds %1, ptr %C, i64 0, i32 1, i32 0, !dbg !24
  %315 = load i32, ptr %314, align 4, !dbg !24
  %316 = icmp eq i32 %315, 1, !dbg !24
  br i1 %316, label %assert_end158, label %assert_fail157, !dbg !24, !prof !25

assert_fail157:                                   ; preds = %assert_end156
  %317 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %317(ptr nonnull @.str.68), !dbg !24
  br label %common.ret

assert_end158:                                    ; preds = %assert_end156
  %318 = getelementptr inbounds %1, ptr %C, i64 0, i32 1, i32 1, !dbg !24
  %319 = load i32, ptr %318, align 4, !dbg !24
  %320 = icmp eq i32 %dev_id, %319, !dbg !24
  br i1 %320, label %assert_end160, label %assert_fail159, !dbg !24, !prof !25

assert_fail159:                                   ; preds = %assert_end158
  %321 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %321(ptr nonnull @.str.69), !dbg !24
  br label %common.ret

assert_end160:                                    ; preds = %assert_end158
  %.not187 = icmp eq ptr %C168, null, !dbg !24
  br i1 %.not187, label %assert_fail161, label %assert_end162, !dbg !24, !prof !29

assert_fail161:                                   ; preds = %assert_end160
  %322 = load ptr, ptr @__TVMAPISetLastError, align 8, !dbg !24, !tbaa !26
  tail call void %322(ptr nonnull @.str.70), !dbg !24
  br label %common.ret

assert_end162:                                    ; preds = %assert_end160
  %323 = tail call fastcc i32 @qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_(i32 %dev_id, ptr nonnull %LUT163, ptr nonnull %A164, ptr nonnull %Scales165, ptr nonnull %LUT_Scales166, ptr nonnull %LUT_Biases167, ptr nonnull %C168), !dbg !24, !range !243
  br label %common.ret
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.assume(i1 noundef) #2

; Function Attrs: noinline
define internal fastcc i32 @qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_(i32 %dev_id, ptr noalias nocapture readonly align 64 %LUT, ptr noalias nocapture readonly align 64 %A, ptr noalias nocapture readonly align 64 %Scales, ptr noalias nocapture readonly align 64 %LUT_Scales, ptr noalias nocapture readonly align 64 %LUT_Biases, ptr noalias nocapture writeonly align 64 %C) unnamed_addr #3 !dbg !244 {
entry:
  call void @llvm.dbg.value(metadata i32 %dev_id, metadata !248, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %LUT, metadata !249, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %A, metadata !250, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %Scales, metadata !251, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %LUT_Scales, metadata !252, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %LUT_Biases, metadata !253, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.value(metadata ptr %C, metadata !254, metadata !DIExpression()), !dbg !255
  %0 = load ptr, ptr @__TVMBackendAllocWorkspace, align 8, !dbg !255, !tbaa !26
  %CBits = tail call ptr %0(i32 1, i32 %dev_id, i64 2048, i32 2, i32 16), !dbg !255
  call void @llvm.dbg.declare(metadata ptr %CBits, metadata !256, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata ptr %CBits, metadata !256, metadata !DIExpression()), !dbg !255
  call void @llvm.assume(i1 true) [ "align"(ptr %CBits, i64 64) ], !dbg !255
  %1 = icmp eq ptr %CBits, null, !dbg !255
  br i1 %1, label %common.ret, label %if_end, !dbg !255, !prof !25

common.ret:                                       ; preds = %if_end5, %for_end_m.inner.outer, %if_end, %entry
  %common.ret.op = phi i32 [ -1, %entry ], [ -1, %if_end ], [ -1, %for_end_m.inner.outer ], [ %., %if_end5 ]
  ret i32 %common.ret.op, !dbg !255

if_end:                                           ; preds = %entry
  %2 = load ptr, ptr @__TVMBackendAllocWorkspace, align 8, !dbg !255, !tbaa !26
  %C.global = tail call ptr %2(i32 1, i32 %dev_id, i64 1024, i32 2, i32 16), !dbg !255
  call void @llvm.dbg.declare(metadata ptr %C.global, metadata !257, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata ptr %C.global, metadata !257, metadata !DIExpression()), !dbg !255
  call void @llvm.assume(i1 true) [ "align"(ptr %C.global, i64 64) ], !dbg !255
  %3 = icmp eq ptr %C.global, null, !dbg !255
  br i1 %3, label %common.ret, label %if_end2, !dbg !255, !prof !25

if_end2:                                          ; preds = %if_end
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 64 dereferenceable(2048) %CBits, i8 0, i64 2048, i1 false), !dbg !255
  call void @llvm.dbg.declare(metadata i32 0, metadata !258, metadata !DIExpression()), !dbg !255
  br label %for_body_k.outer, !dbg !255

for_body_k.outer:                                 ; preds = %if_end2, %tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit
  %indvars.iv = phi i64 [ 0, %if_end2 ], [ %indvars.iv.next, %tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit ]
  call void @llvm.dbg.declare(metadata i64 %indvars.iv, metadata !258, metadata !DIExpression()), !dbg !255
  %4 = shl nuw nsw i64 %indvars.iv, 8, !dbg !255
  %5 = getelementptr inbounds i8, ptr %LUT, i64 %4, !dbg !255
  %6 = shl nuw nsw i64 %indvars.iv, 13, !dbg !255
  %7 = getelementptr inbounds i8, ptr %A, i64 %6, !dbg !255
  %8 = shl i64 %indvars.iv, 7, !dbg !255
  %9 = and i64 %8, 2147483136, !dbg !255
  %10 = getelementptr inbounds half, ptr %Scales, i64 %9, !dbg !255
  %11 = getelementptr inbounds half, ptr %LUT_Scales, i64 %indvars.iv, !dbg !255
  %12 = getelementptr inbounds half, ptr %LUT_Biases, i64 %indvars.iv, !dbg !255
  %13 = load <16 x i8>, ptr %5, align 64, !dbg !255
  %14 = getelementptr inbounds i8, ptr %5, i64 16, !dbg !255
  %15 = load <16 x i8>, ptr %14, align 16, !dbg !255
  %16 = getelementptr inbounds i8, ptr %5, i64 32, !dbg !255
  %17 = load <16 x i8>, ptr %16, align 32, !dbg !255
  %18 = getelementptr inbounds i8, ptr %5, i64 48, !dbg !255
  %19 = load <16 x i8>, ptr %18, align 16, !dbg !255
  %20 = getelementptr inbounds i8, ptr %5, i64 64, !dbg !255
  %21 = load <16 x i8>, ptr %20, align 64, !dbg !255
  %22 = getelementptr inbounds i8, ptr %5, i64 80, !dbg !255
  %23 = load <16 x i8>, ptr %22, align 16, !dbg !255
  %24 = getelementptr inbounds i8, ptr %5, i64 96, !dbg !255
  %25 = load <16 x i8>, ptr %24, align 32, !dbg !255
  %26 = getelementptr inbounds i8, ptr %5, i64 112, !dbg !255
  %27 = load <16 x i8>, ptr %26, align 16, !dbg !255
  %28 = getelementptr inbounds i8, ptr %5, i64 128, !dbg !255
  %29 = load <16 x i8>, ptr %28, align 64, !dbg !255
  %30 = getelementptr inbounds i8, ptr %5, i64 144, !dbg !255
  %31 = load <16 x i8>, ptr %30, align 16, !dbg !255
  %32 = getelementptr inbounds i8, ptr %5, i64 160, !dbg !255
  %33 = load <16 x i8>, ptr %32, align 32, !dbg !255
  %34 = getelementptr inbounds i8, ptr %5, i64 176, !dbg !255
  %35 = load <16 x i8>, ptr %34, align 16, !dbg !255
  %36 = getelementptr inbounds i8, ptr %5, i64 192, !dbg !255
  %37 = load <16 x i8>, ptr %36, align 64, !dbg !255
  %38 = getelementptr inbounds i8, ptr %5, i64 208, !dbg !255
  %39 = load <16 x i8>, ptr %38, align 16, !dbg !255
  %40 = getelementptr inbounds i8, ptr %5, i64 224, !dbg !255
  %41 = load <16 x i8>, ptr %40, align 32, !dbg !255
  %42 = getelementptr inbounds i8, ptr %5, i64 240, !dbg !255
  %43 = load <16 x i8>, ptr %42, align 16, !dbg !255
  %44 = load half, ptr %11, align 2, !tbaa !259
  %45 = load half, ptr %12, align 2, !tbaa !259
  %46 = insertelement <8 x half> poison, half %44, i64 0
  %47 = insertelement <8 x half> poison, half %45, i64 0
  %48 = shufflevector <8 x half> %46, <8 x half> poison, <8 x i32> zeroinitializer
  %49 = shufflevector <8 x half> %47, <8 x half> poison, <8 x i32> zeroinitializer
  br label %50, !dbg !255

50:                                               ; preds = %50, %for_body_k.outer
  %51 = phi i64 [ 0, %for_body_k.outer ], [ %363, %50 ], !dbg !255
  %52 = shl nuw nsw i64 %51, 4, !dbg !255
  %53 = getelementptr inbounds i8, ptr %7, i64 %52, !dbg !255
  %54 = load <16 x i8>, ptr %53, align 64, !dbg !255
  %55 = lshr <16 x i8> %54, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %56 = and <16 x i8> %54, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %57 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %13, <16 x i8> %56), !dbg !255
  %58 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %13, <16 x i8> %55), !dbg !255
  %59 = getelementptr inbounds i8, ptr %53, i64 16, !dbg !255
  %60 = load <16 x i8>, ptr %59, align 16, !dbg !255
  %61 = lshr <16 x i8> %60, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %62 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %15, <16 x i8> %61), !dbg !255
  %63 = and <16 x i8> %60, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %64 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %15, <16 x i8> %63), !dbg !255
  %65 = shufflevector <16 x i8> %57, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %66 = shufflevector <16 x i8> %64, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %67 = sext <8 x i8> %65 to <8 x i16>, !dbg !255
  %68 = sext <8 x i8> %66 to <8 x i16>, !dbg !255
  %69 = shufflevector <16 x i8> %57, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %70 = sext <8 x i8> %69 to <8 x i16>, !dbg !255
  %71 = shufflevector <16 x i8> %64, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %72 = sext <8 x i8> %71 to <8 x i16>, !dbg !255
  %73 = add nsw <8 x i16> %68, %67, !dbg !255
  %74 = add nsw <8 x i16> %72, %70, !dbg !255
  %75 = shufflevector <16 x i8> %58, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %76 = shufflevector <16 x i8> %62, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %77 = sext <8 x i8> %75 to <8 x i16>, !dbg !255
  %78 = sext <8 x i8> %76 to <8 x i16>, !dbg !255
  %79 = shufflevector <16 x i8> %58, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %80 = sext <8 x i8> %79 to <8 x i16>, !dbg !255
  %81 = shufflevector <16 x i8> %62, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %82 = sext <8 x i8> %81 to <8 x i16>, !dbg !255
  %83 = getelementptr inbounds i8, ptr %53, i64 32, !dbg !255
  %84 = load <16 x i8>, ptr %83, align 32, !dbg !255
  %85 = lshr <16 x i8> %84, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %86 = and <16 x i8> %84, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %87 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %17, <16 x i8> %86), !dbg !255
  %88 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %17, <16 x i8> %85), !dbg !255
  %89 = getelementptr inbounds i8, ptr %53, i64 48, !dbg !255
  %90 = load <16 x i8>, ptr %89, align 16, !dbg !255
  %91 = and <16 x i8> %90, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %92 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %19, <16 x i8> %91), !dbg !255
  %93 = shufflevector <16 x i8> %87, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %94 = shufflevector <16 x i8> %92, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %95 = sext <8 x i8> %93 to <8 x i16>, !dbg !255
  %96 = sext <8 x i8> %94 to <8 x i16>, !dbg !255
  %97 = shufflevector <16 x i8> %87, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %98 = sext <8 x i8> %97 to <8 x i16>, !dbg !255
  %99 = shufflevector <16 x i8> %92, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %100 = sext <8 x i8> %99 to <8 x i16>, !dbg !255
  %101 = add nsw <8 x i16> %73, %95, !dbg !255
  %102 = add nsw <8 x i16> %101, %96, !dbg !255
  %103 = add nsw <8 x i16> %74, %98, !dbg !255
  %104 = add nsw <8 x i16> %103, %100, !dbg !255
  %105 = lshr <16 x i8> %90, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %106 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %19, <16 x i8> %105), !dbg !255
  %107 = shufflevector <16 x i8> %106, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %108 = sext <8 x i8> %107 to <8 x i16>, !dbg !255
  %109 = shufflevector <16 x i8> %88, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %110 = sext <8 x i8> %109 to <8 x i16>, !dbg !255
  %111 = shufflevector <16 x i8> %106, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %112 = sext <8 x i8> %111 to <8 x i16>, !dbg !255
  %113 = shufflevector <16 x i8> %88, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %114 = sext <8 x i8> %113 to <8 x i16>, !dbg !255
  %115 = getelementptr inbounds i8, ptr %53, i64 64, !dbg !255
  %116 = load <16 x i8>, ptr %115, align 64, !dbg !255
  %117 = lshr <16 x i8> %116, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %118 = and <16 x i8> %116, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %119 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %21, <16 x i8> %118), !dbg !255
  %120 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %21, <16 x i8> %117), !dbg !255
  %121 = getelementptr inbounds i8, ptr %53, i64 80, !dbg !255
  %122 = load <16 x i8>, ptr %121, align 16, !dbg !255
  %123 = and <16 x i8> %122, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %124 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %23, <16 x i8> %123), !dbg !255
  %125 = shufflevector <16 x i8> %119, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %126 = shufflevector <16 x i8> %124, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %127 = sext <8 x i8> %125 to <8 x i16>, !dbg !255
  %128 = sext <8 x i8> %126 to <8 x i16>, !dbg !255
  %129 = shufflevector <16 x i8> %119, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %130 = sext <8 x i8> %129 to <8 x i16>, !dbg !255
  %131 = shufflevector <16 x i8> %124, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %132 = sext <8 x i8> %131 to <8 x i16>, !dbg !255
  %133 = add nsw <8 x i16> %102, %127, !dbg !255
  %134 = add nsw <8 x i16> %133, %128, !dbg !255
  %135 = add nsw <8 x i16> %104, %130, !dbg !255
  %136 = add nsw <8 x i16> %135, %132, !dbg !255
  %137 = lshr <16 x i8> %122, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %138 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %23, <16 x i8> %137), !dbg !255
  %139 = shufflevector <16 x i8> %138, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %140 = sext <8 x i8> %139 to <8 x i16>, !dbg !255
  %141 = shufflevector <16 x i8> %120, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %142 = sext <8 x i8> %141 to <8 x i16>, !dbg !255
  %143 = shufflevector <16 x i8> %138, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %144 = sext <8 x i8> %143 to <8 x i16>, !dbg !255
  %145 = shufflevector <16 x i8> %120, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %146 = sext <8 x i8> %145 to <8 x i16>, !dbg !255
  %147 = getelementptr inbounds i8, ptr %53, i64 96, !dbg !255
  %148 = load <16 x i8>, ptr %147, align 32, !dbg !255
  %149 = lshr <16 x i8> %148, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %150 = and <16 x i8> %148, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %151 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %25, <16 x i8> %150), !dbg !255
  %152 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %25, <16 x i8> %149), !dbg !255
  %153 = getelementptr inbounds i8, ptr %53, i64 112, !dbg !255
  %154 = load <16 x i8>, ptr %153, align 16, !dbg !255
  %155 = and <16 x i8> %154, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %156 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %27, <16 x i8> %155), !dbg !255
  %157 = shufflevector <16 x i8> %151, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %158 = shufflevector <16 x i8> %156, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %159 = sext <8 x i8> %157 to <8 x i16>, !dbg !255
  %160 = sext <8 x i8> %158 to <8 x i16>, !dbg !255
  %161 = shufflevector <16 x i8> %151, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %162 = sext <8 x i8> %161 to <8 x i16>, !dbg !255
  %163 = shufflevector <16 x i8> %156, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %164 = sext <8 x i8> %163 to <8 x i16>, !dbg !255
  %165 = add nsw <8 x i16> %134, %159, !dbg !255
  %166 = add <8 x i16> %165, %160, !dbg !255
  %167 = add nsw <8 x i16> %136, %162, !dbg !255
  %168 = add <8 x i16> %167, %164, !dbg !255
  %169 = lshr <16 x i8> %154, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %170 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %27, <16 x i8> %169), !dbg !255
  %171 = shufflevector <16 x i8> %170, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %172 = sext <8 x i8> %171 to <8 x i16>, !dbg !255
  %173 = shufflevector <16 x i8> %152, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %174 = sext <8 x i8> %173 to <8 x i16>, !dbg !255
  %175 = shufflevector <16 x i8> %170, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %176 = sext <8 x i8> %175 to <8 x i16>, !dbg !255
  %177 = shufflevector <16 x i8> %152, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %178 = sext <8 x i8> %177 to <8 x i16>, !dbg !255
  %179 = getelementptr inbounds i8, ptr %53, i64 128, !dbg !255
  %180 = load <16 x i8>, ptr %179, align 64, !dbg !255
  %181 = lshr <16 x i8> %180, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %182 = and <16 x i8> %180, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %183 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %29, <16 x i8> %182), !dbg !255
  %184 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %29, <16 x i8> %181), !dbg !255
  %185 = getelementptr inbounds i8, ptr %53, i64 144, !dbg !255
  %186 = load <16 x i8>, ptr %185, align 16, !dbg !255
  %187 = and <16 x i8> %186, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %188 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %31, <16 x i8> %187), !dbg !255
  %189 = shufflevector <16 x i8> %183, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %190 = shufflevector <16 x i8> %188, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %191 = sext <8 x i8> %189 to <8 x i16>, !dbg !255
  %192 = sext <8 x i8> %190 to <8 x i16>, !dbg !255
  %193 = shufflevector <16 x i8> %183, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %194 = sext <8 x i8> %193 to <8 x i16>, !dbg !255
  %195 = shufflevector <16 x i8> %188, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %196 = sext <8 x i8> %195 to <8 x i16>, !dbg !255
  %197 = add <8 x i16> %166, %191, !dbg !255
  %198 = add <8 x i16> %197, %192, !dbg !255
  %199 = add <8 x i16> %168, %194, !dbg !255
  %200 = add <8 x i16> %199, %196, !dbg !255
  %201 = lshr <16 x i8> %186, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %202 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %31, <16 x i8> %201), !dbg !255
  %203 = shufflevector <16 x i8> %202, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %204 = sext <8 x i8> %203 to <8 x i16>, !dbg !255
  %205 = shufflevector <16 x i8> %184, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %206 = sext <8 x i8> %205 to <8 x i16>, !dbg !255
  %207 = shufflevector <16 x i8> %202, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %208 = sext <8 x i8> %207 to <8 x i16>, !dbg !255
  %209 = shufflevector <16 x i8> %184, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %210 = sext <8 x i8> %209 to <8 x i16>, !dbg !255
  %211 = getelementptr inbounds i8, ptr %53, i64 160, !dbg !255
  %212 = load <16 x i8>, ptr %211, align 32, !dbg !255
  %213 = lshr <16 x i8> %212, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %214 = and <16 x i8> %212, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %215 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %33, <16 x i8> %214), !dbg !255
  %216 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %33, <16 x i8> %213), !dbg !255
  %217 = getelementptr inbounds i8, ptr %53, i64 176, !dbg !255
  %218 = load <16 x i8>, ptr %217, align 16, !dbg !255
  %219 = and <16 x i8> %218, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %220 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %35, <16 x i8> %219), !dbg !255
  %221 = shufflevector <16 x i8> %215, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %222 = shufflevector <16 x i8> %220, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %223 = sext <8 x i8> %221 to <8 x i16>, !dbg !255
  %224 = sext <8 x i8> %222 to <8 x i16>, !dbg !255
  %225 = shufflevector <16 x i8> %215, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %226 = sext <8 x i8> %225 to <8 x i16>, !dbg !255
  %227 = shufflevector <16 x i8> %220, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %228 = sext <8 x i8> %227 to <8 x i16>, !dbg !255
  %229 = add <8 x i16> %198, %223, !dbg !255
  %230 = add <8 x i16> %229, %224, !dbg !255
  %231 = add <8 x i16> %200, %226, !dbg !255
  %232 = add <8 x i16> %231, %228, !dbg !255
  %233 = lshr <16 x i8> %218, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %234 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %35, <16 x i8> %233), !dbg !255
  %235 = shufflevector <16 x i8> %234, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %236 = sext <8 x i8> %235 to <8 x i16>, !dbg !255
  %237 = shufflevector <16 x i8> %216, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %238 = sext <8 x i8> %237 to <8 x i16>, !dbg !255
  %239 = shufflevector <16 x i8> %234, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %240 = sext <8 x i8> %239 to <8 x i16>, !dbg !255
  %241 = shufflevector <16 x i8> %216, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %242 = sext <8 x i8> %241 to <8 x i16>, !dbg !255
  %243 = getelementptr inbounds i8, ptr %53, i64 192, !dbg !255
  %244 = load <16 x i8>, ptr %243, align 64, !dbg !255
  %245 = lshr <16 x i8> %244, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %246 = and <16 x i8> %244, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %247 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %37, <16 x i8> %246), !dbg !255
  %248 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %37, <16 x i8> %245), !dbg !255
  %249 = getelementptr inbounds i8, ptr %53, i64 208, !dbg !255
  %250 = load <16 x i8>, ptr %249, align 16, !dbg !255
  %251 = and <16 x i8> %250, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %252 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %39, <16 x i8> %251), !dbg !255
  %253 = shufflevector <16 x i8> %247, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %254 = shufflevector <16 x i8> %252, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %255 = sext <8 x i8> %253 to <8 x i16>, !dbg !255
  %256 = sext <8 x i8> %254 to <8 x i16>, !dbg !255
  %257 = shufflevector <16 x i8> %247, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %258 = sext <8 x i8> %257 to <8 x i16>, !dbg !255
  %259 = shufflevector <16 x i8> %252, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %260 = sext <8 x i8> %259 to <8 x i16>, !dbg !255
  %261 = add <8 x i16> %230, %255, !dbg !255
  %262 = add <8 x i16> %261, %256, !dbg !255
  %263 = add <8 x i16> %232, %258, !dbg !255
  %264 = add <8 x i16> %263, %260, !dbg !255
  %265 = lshr <16 x i8> %250, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %266 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %39, <16 x i8> %265), !dbg !255
  %267 = shufflevector <16 x i8> %266, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %268 = sext <8 x i8> %267 to <8 x i16>, !dbg !255
  %269 = shufflevector <16 x i8> %248, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %270 = sext <8 x i8> %269 to <8 x i16>, !dbg !255
  %271 = shufflevector <16 x i8> %266, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %272 = sext <8 x i8> %271 to <8 x i16>, !dbg !255
  %273 = shufflevector <16 x i8> %248, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %274 = sext <8 x i8> %273 to <8 x i16>, !dbg !255
  %275 = getelementptr inbounds i8, ptr %53, i64 224, !dbg !255
  %276 = load <16 x i8>, ptr %275, align 32, !dbg !255
  %277 = lshr <16 x i8> %276, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %278 = and <16 x i8> %276, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %279 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %41, <16 x i8> %278), !dbg !255
  %280 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %41, <16 x i8> %277), !dbg !255
  %281 = getelementptr inbounds i8, ptr %53, i64 240, !dbg !255
  %282 = load <16 x i8>, ptr %281, align 16, !dbg !255
  %283 = and <16 x i8> %282, <i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15, i8 15>, !dbg !255
  %284 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %43, <16 x i8> %283), !dbg !255
  %285 = shufflevector <16 x i8> %279, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %286 = shufflevector <16 x i8> %284, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %287 = sext <8 x i8> %285 to <8 x i16>, !dbg !255
  %288 = sext <8 x i8> %286 to <8 x i16>, !dbg !255
  %289 = shufflevector <16 x i8> %279, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %290 = sext <8 x i8> %289 to <8 x i16>, !dbg !255
  %291 = shufflevector <16 x i8> %284, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %292 = sext <8 x i8> %291 to <8 x i16>, !dbg !255
  %293 = add <8 x i16> %262, %287, !dbg !255
  %294 = add <8 x i16> %293, %288, !dbg !255
  %295 = add <8 x i16> %264, %290, !dbg !255
  %296 = add <8 x i16> %295, %292, !dbg !255
  %297 = lshr <16 x i8> %282, <i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4, i8 4>, !dbg !255
  %298 = tail call <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8> %43, <16 x i8> %297), !dbg !255
  %299 = shufflevector <16 x i8> %298, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %300 = sext <8 x i8> %299 to <8 x i16>, !dbg !255
  %301 = shufflevector <16 x i8> %280, <16 x i8> poison, <8 x i32> <i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>, !dbg !255
  %302 = sext <8 x i8> %301 to <8 x i16>, !dbg !255
  %303 = add nsw <8 x i16> %82, %80, !dbg !255
  %304 = add nsw <8 x i16> %303, %110, !dbg !255
  %305 = add nsw <8 x i16> %304, %108, !dbg !255
  %306 = add nsw <8 x i16> %305, %142, !dbg !255
  %307 = add nsw <8 x i16> %306, %140, !dbg !255
  %308 = add nsw <8 x i16> %307, %174, !dbg !255
  %309 = add <8 x i16> %308, %172, !dbg !255
  %310 = add <8 x i16> %309, %206, !dbg !255
  %311 = add <8 x i16> %310, %204, !dbg !255
  %312 = add <8 x i16> %311, %238, !dbg !255
  %313 = add <8 x i16> %312, %236, !dbg !255
  %314 = add <8 x i16> %313, %270, !dbg !255
  %315 = add <8 x i16> %314, %268, !dbg !255
  %316 = add <8 x i16> %315, %302, !dbg !255
  %317 = add <8 x i16> %316, %300, !dbg !255
  %318 = shufflevector <16 x i8> %298, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %319 = sext <8 x i8> %318 to <8 x i16>, !dbg !255
  %320 = shufflevector <16 x i8> %280, <16 x i8> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>, !dbg !255
  %321 = sext <8 x i8> %320 to <8 x i16>, !dbg !255
  %322 = add nsw <8 x i16> %78, %77, !dbg !255
  %323 = add nsw <8 x i16> %322, %114, !dbg !255
  %324 = add nsw <8 x i16> %323, %112, !dbg !255
  %325 = add nsw <8 x i16> %324, %146, !dbg !255
  %326 = add nsw <8 x i16> %325, %144, !dbg !255
  %327 = add nsw <8 x i16> %326, %178, !dbg !255
  %328 = add <8 x i16> %327, %176, !dbg !255
  %329 = add <8 x i16> %328, %210, !dbg !255
  %330 = add <8 x i16> %329, %208, !dbg !255
  %331 = add <8 x i16> %330, %242, !dbg !255
  %332 = add <8 x i16> %331, %240, !dbg !255
  %333 = add <8 x i16> %332, %274, !dbg !255
  %334 = add <8 x i16> %333, %272, !dbg !255
  %335 = add <8 x i16> %334, %321, !dbg !255
  %336 = add <8 x i16> %335, %319, !dbg !255
  %337 = sitofp <8 x i16> %294 to <8 x half>, !dbg !255
  %338 = sitofp <8 x i16> %296 to <8 x half>, !dbg !255
  %339 = sitofp <8 x i16> %336 to <8 x half>, !dbg !255
  %340 = sitofp <8 x i16> %317 to <8 x half>, !dbg !255
  %341 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %337, <8 x half> %48, <8 x half> %49), !dbg !255
  %342 = fmul <8 x half> %48, %338, !dbg !255
  %343 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %339, <8 x half> %48, <8 x half> %49), !dbg !255
  %344 = fmul <8 x half> %48, %340, !dbg !255
  %345 = getelementptr inbounds half, ptr %10, i64 %51, !dbg !255
  %346 = load <8 x half>, ptr %345, align 32, !dbg !255
  %347 = or i64 %51, 8, !dbg !255
  %348 = getelementptr inbounds half, ptr %10, i64 %347, !dbg !255
  %349 = load <8 x half>, ptr %348, align 16, !dbg !255
  %350 = shl nuw nsw i64 %51, 1, !dbg !255
  %351 = getelementptr inbounds half, ptr %CBits, i64 %350, !dbg !255
  %352 = load <8 x half>, ptr %351, align 64, !dbg !255
  %353 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %341, <8 x half> %346, <8 x half> %352), !dbg !255
  store <8 x half> %353, ptr %351, align 64, !dbg !255
  %354 = getelementptr inbounds half, ptr %351, i64 8, !dbg !255
  %355 = load <8 x half>, ptr %354, align 16, !dbg !255
  %356 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %342, <8 x half> %346, <8 x half> %355), !dbg !255
  store <8 x half> %356, ptr %354, align 16, !dbg !255
  %357 = getelementptr inbounds half, ptr %351, i64 16, !dbg !255
  %358 = load <8 x half>, ptr %357, align 32, !dbg !255
  %359 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %343, <8 x half> %349, <8 x half> %358), !dbg !255
  store <8 x half> %359, ptr %357, align 32, !dbg !255
  %360 = getelementptr inbounds half, ptr %351, i64 24, !dbg !255
  %361 = load <8 x half>, ptr %360, align 16, !dbg !255
  %362 = tail call <8 x half> @llvm.fmuladd.v8f16(<8 x half> %344, <8 x half> %349, <8 x half> %361), !dbg !255
  store <8 x half> %362, ptr %360, align 16, !dbg !255
  %363 = add nuw nsw i64 %51, 16, !dbg !255
  %364 = icmp ult i64 %51, 496, !dbg !255
  br i1 %364, label %50, label %tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit, !dbg !255, !llvm.loop !263

tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit: ; preds = %50
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %indvars.iv.next, metadata !258, metadata !DIExpression()), !dbg !255
  %exitcond.not = icmp eq i64 %indvars.iv.next, 128, !dbg !255
  br i1 %exitcond.not, label %for_body_m.c.outer, label %for_body_k.outer, !dbg !255, !prof !29

for_body_m.c.outer:                               ; preds = %tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit, %for_body_m.c.outer
  %indvars.iv15 = phi i64 [ %indvars.iv.next16, %for_body_m.c.outer ], [ 0, %tbl_g4_int8_float_update_strue_k16_b2_ak16_fafalse_zfalse_osfalse.exit ]
  call void @llvm.dbg.declare(metadata i64 %indvars.iv15, metadata !265, metadata !DIExpression()), !dbg !255
  %365 = shl nuw nsw i64 %indvars.iv15, 6, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %365, metadata !266, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %365, metadata !266, metadata !DIExpression()), !dbg !255
  %366 = shl nuw nsw i64 %indvars.iv15, 5, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %366, metadata !267, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %366, metadata !267, metadata !DIExpression()), !dbg !255
  %367 = getelementptr inbounds half, ptr %CBits, i64 %365, !dbg !255
  %368 = or i64 %365, 8, !dbg !255
  %369 = getelementptr inbounds half, ptr %CBits, i64 %368, !dbg !255
  %370 = getelementptr inbounds half, ptr %C.global, i64 %366, !dbg !255
  %371 = load <8 x half>, ptr %367, align 64, !dbg !255, !tbaa !268
  %372 = fpext <8 x half> %371 to <8 x float>, !dbg !255
  %373 = load <8 x half>, ptr %369, align 16, !dbg !255, !tbaa !268
  %374 = fpext <8 x half> %373 to <8 x float>, !dbg !255
  %375 = tail call <8 x float> @llvm.fmuladd.v8f32(<8 x float> %372, <8 x float> <float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01>, <8 x float> %374), !dbg !255
  %376 = fptrunc <8 x float> %375 to <8 x half>, !dbg !255
  store <8 x half> %376, ptr %370, align 64, !dbg !255, !tbaa !270
  %377 = or i64 %365, 16, !dbg !255
  %378 = getelementptr inbounds half, ptr %CBits, i64 %377, !dbg !255
  %379 = or i64 %365, 24, !dbg !255
  %380 = getelementptr inbounds half, ptr %CBits, i64 %379, !dbg !255
  %381 = or i64 %366, 8, !dbg !255
  %382 = getelementptr inbounds half, ptr %C.global, i64 %381, !dbg !255
  %383 = load <8 x half>, ptr %378, align 32, !dbg !255, !tbaa !268
  %384 = fpext <8 x half> %383 to <8 x float>, !dbg !255
  %385 = load <8 x half>, ptr %380, align 16, !dbg !255, !tbaa !268
  %386 = fpext <8 x half> %385 to <8 x float>, !dbg !255
  %387 = tail call <8 x float> @llvm.fmuladd.v8f32(<8 x float> %384, <8 x float> <float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01>, <8 x float> %386), !dbg !255
  %388 = fptrunc <8 x float> %387 to <8 x half>, !dbg !255
  store <8 x half> %388, ptr %382, align 16, !dbg !255, !tbaa !270
  %389 = or i64 %365, 32, !dbg !255
  %390 = getelementptr inbounds half, ptr %CBits, i64 %389, !dbg !255
  %391 = or i64 %365, 40, !dbg !255
  %392 = getelementptr inbounds half, ptr %CBits, i64 %391, !dbg !255
  %393 = or i64 %366, 16, !dbg !255
  %394 = getelementptr inbounds half, ptr %C.global, i64 %393, !dbg !255
  %395 = load <8 x half>, ptr %390, align 64, !dbg !255, !tbaa !268
  %396 = fpext <8 x half> %395 to <8 x float>, !dbg !255
  %397 = load <8 x half>, ptr %392, align 16, !dbg !255, !tbaa !268
  %398 = fpext <8 x half> %397 to <8 x float>, !dbg !255
  %399 = tail call <8 x float> @llvm.fmuladd.v8f32(<8 x float> %396, <8 x float> <float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01>, <8 x float> %398), !dbg !255
  %400 = fptrunc <8 x float> %399 to <8 x half>, !dbg !255
  store <8 x half> %400, ptr %394, align 32, !dbg !255, !tbaa !270
  %401 = or i64 %365, 48, !dbg !255
  %402 = getelementptr inbounds half, ptr %CBits, i64 %401, !dbg !255
  %403 = or i64 %365, 56, !dbg !255
  %404 = getelementptr inbounds half, ptr %CBits, i64 %403, !dbg !255
  %405 = or i64 %366, 24, !dbg !255
  %406 = getelementptr inbounds half, ptr %C.global, i64 %405, !dbg !255
  %407 = load <8 x half>, ptr %402, align 32, !dbg !255, !tbaa !268
  %408 = fpext <8 x half> %407 to <8 x float>, !dbg !255
  %409 = load <8 x half>, ptr %404, align 16, !dbg !255, !tbaa !268
  %410 = fpext <8 x half> %409 to <8 x float>, !dbg !255
  %411 = tail call <8 x float> @llvm.fmuladd.v8f32(<8 x float> %408, <8 x float> <float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01, float 5.000000e-01>, <8 x float> %410), !dbg !255
  %412 = fptrunc <8 x float> %411 to <8 x half>, !dbg !255
  store <8 x half> %412, ptr %406, align 16, !dbg !255, !tbaa !270
  %indvars.iv.next16 = add nuw nsw i64 %indvars.iv15, 1, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %indvars.iv.next16, metadata !265, metadata !DIExpression()), !dbg !255
  %exitcond20.not = icmp eq i64 %indvars.iv.next16, 16, !dbg !255
  br i1 %exitcond20.not, label %for_body_m.inner.outer, label %for_body_m.c.outer, !dbg !255, !prof !29

for_body_m.inner.outer:                           ; preds = %for_body_m.c.outer, %for_body_m.inner.outer
  %indvars.iv21 = phi i64 [ %indvars.iv.next22, %for_body_m.inner.outer ], [ 0, %for_body_m.c.outer ]
  call void @llvm.dbg.declare(metadata i64 %indvars.iv21, metadata !272, metadata !DIExpression()), !dbg !255
  %413 = shl nuw nsw i64 %indvars.iv21, 5, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !273, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !273, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !274, metadata !DIExpression(DW_OP_constu, 9, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !274, metadata !DIExpression(DW_OP_constu, 9, DW_OP_or)), !dbg !255
  %414 = or i64 %413, 8, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %414, metadata !275, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %414, metadata !275, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !276, metadata !DIExpression(DW_OP_constu, 7, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !276, metadata !DIExpression(DW_OP_constu, 7, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !277, metadata !DIExpression(DW_OP_constu, 6, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !277, metadata !DIExpression(DW_OP_constu, 6, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !278, metadata !DIExpression(DW_OP_constu, 5, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !278, metadata !DIExpression(DW_OP_constu, 5, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !279, metadata !DIExpression(DW_OP_constu, 4, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !279, metadata !DIExpression(DW_OP_constu, 4, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !280, metadata !DIExpression(DW_OP_constu, 31, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !280, metadata !DIExpression(DW_OP_constu, 31, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !281, metadata !DIExpression(DW_OP_constu, 30, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !281, metadata !DIExpression(DW_OP_constu, 30, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !282, metadata !DIExpression(DW_OP_constu, 3, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !282, metadata !DIExpression(DW_OP_constu, 3, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !283, metadata !DIExpression(DW_OP_constu, 29, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !283, metadata !DIExpression(DW_OP_constu, 29, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !284, metadata !DIExpression(DW_OP_constu, 28, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !284, metadata !DIExpression(DW_OP_constu, 28, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !285, metadata !DIExpression(DW_OP_constu, 27, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !285, metadata !DIExpression(DW_OP_constu, 27, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !286, metadata !DIExpression(DW_OP_constu, 26, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !286, metadata !DIExpression(DW_OP_constu, 26, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !287, metadata !DIExpression(DW_OP_constu, 25, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !287, metadata !DIExpression(DW_OP_constu, 25, DW_OP_or)), !dbg !255
  %415 = or i64 %413, 24, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %415, metadata !288, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %415, metadata !288, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !289, metadata !DIExpression(DW_OP_constu, 23, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !289, metadata !DIExpression(DW_OP_constu, 23, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !290, metadata !DIExpression(DW_OP_constu, 22, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !290, metadata !DIExpression(DW_OP_constu, 22, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !291, metadata !DIExpression(DW_OP_constu, 21, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !291, metadata !DIExpression(DW_OP_constu, 21, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !292, metadata !DIExpression(DW_OP_constu, 20, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !292, metadata !DIExpression(DW_OP_constu, 20, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !293, metadata !DIExpression(DW_OP_constu, 2, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !293, metadata !DIExpression(DW_OP_constu, 2, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !294, metadata !DIExpression(DW_OP_constu, 19, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !294, metadata !DIExpression(DW_OP_constu, 19, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !295, metadata !DIExpression(DW_OP_constu, 18, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !295, metadata !DIExpression(DW_OP_constu, 18, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !296, metadata !DIExpression(DW_OP_constu, 17, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !296, metadata !DIExpression(DW_OP_constu, 17, DW_OP_or)), !dbg !255
  %416 = or i64 %413, 16, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %416, metadata !297, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %416, metadata !297, metadata !DIExpression()), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !298, metadata !DIExpression(DW_OP_constu, 15, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !298, metadata !DIExpression(DW_OP_constu, 15, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !299, metadata !DIExpression(DW_OP_constu, 14, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !299, metadata !DIExpression(DW_OP_constu, 14, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !300, metadata !DIExpression(DW_OP_constu, 13, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !300, metadata !DIExpression(DW_OP_constu, 13, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !301, metadata !DIExpression(DW_OP_constu, 12, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !301, metadata !DIExpression(DW_OP_constu, 12, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !302, metadata !DIExpression(DW_OP_constu, 11, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !302, metadata !DIExpression(DW_OP_constu, 11, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !303, metadata !DIExpression(DW_OP_constu, 10, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !303, metadata !DIExpression(DW_OP_constu, 10, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !304, metadata !DIExpression(DW_OP_constu, 1, DW_OP_or)), !dbg !255
  call void @llvm.dbg.declare(metadata i64 %413, metadata !304, metadata !DIExpression(DW_OP_constu, 1, DW_OP_or)), !dbg !255
  %417 = getelementptr inbounds half, ptr %C.global, i64 %413, !dbg !255
  %418 = getelementptr inbounds half, ptr %C, i64 %413, !dbg !255
  %419 = load <8 x half>, ptr %417, align 64, !dbg !255, !tbaa !270
  store <8 x half> %419, ptr %418, align 64, !dbg !255, !tbaa !305
  %420 = getelementptr inbounds half, ptr %C.global, i64 %414, !dbg !255
  %421 = getelementptr inbounds half, ptr %C, i64 %414, !dbg !255
  %422 = load <8 x half>, ptr %420, align 16, !dbg !255, !tbaa !270
  store <8 x half> %422, ptr %421, align 16, !dbg !255, !tbaa !305
  %423 = getelementptr inbounds half, ptr %C.global, i64 %416, !dbg !255
  %424 = getelementptr inbounds half, ptr %C, i64 %416, !dbg !255
  %425 = load <8 x half>, ptr %423, align 32, !dbg !255, !tbaa !270
  store <8 x half> %425, ptr %424, align 32, !dbg !255, !tbaa !305
  %426 = getelementptr inbounds half, ptr %C.global, i64 %415, !dbg !255
  %427 = getelementptr inbounds half, ptr %C, i64 %415, !dbg !255
  %428 = load <8 x half>, ptr %426, align 16, !dbg !255, !tbaa !270
  store <8 x half> %428, ptr %427, align 16, !dbg !255, !tbaa !305
  %indvars.iv.next22 = add nuw nsw i64 %indvars.iv21, 1, !dbg !255
  call void @llvm.dbg.declare(metadata i64 %indvars.iv.next22, metadata !272, metadata !DIExpression()), !dbg !255
  %exitcond56.not = icmp eq i64 %indvars.iv.next22, 16, !dbg !255
  br i1 %exitcond56.not, label %for_end_m.inner.outer, label %for_body_m.inner.outer, !dbg !255, !prof !29

for_end_m.inner.outer:                            ; preds = %for_body_m.inner.outer
  %429 = load ptr, ptr @__TVMBackendFreeWorkspace, align 8, !dbg !255, !tbaa !26
  %430 = tail call i32 %429(i32 1, i32 %dev_id, ptr nonnull %C.global), !dbg !255
  %.not = icmp eq i32 %430, 0, !dbg !255
  br i1 %.not, label %if_end5, label %common.ret, !dbg !255, !prof !29

if_end5:                                          ; preds = %for_end_m.inner.outer
  %431 = load ptr, ptr @__TVMBackendFreeWorkspace, align 8, !dbg !255, !tbaa !26
  %432 = tail call i32 %431(i32 1, i32 %dev_id, ptr nonnull %CBits), !dbg !255
  %.not10 = icmp ne i32 %432, 0, !dbg !255
  %. = sext i1 %.not10 to i32
  br label %common.ret
}

; Function Attrs: nofree nosync nounwind memory(none)
define weak dso_local i16 @__truncsfhf2(float %a0) local_unnamed_addr #4 {
b0:
  %v0 = bitcast float %a0 to i32
  %v1 = and i32 %v0, 2147483647
  %v2 = add nsw i32 %v1, -947912704
  %v3 = add nsw i32 %v1, -1199570944
  %v4 = icmp ult i32 %v2, %v3
  br i1 %v4, label %b1, label %b5

b1:                                               ; preds = %b0
  %v5 = lshr i32 %v0, 13
  %v6 = and i32 %v5, 65535
  %v7 = add nuw nsw i32 %v6, -114688
  %v8 = and i32 %v0, 8191
  %v9 = icmp ugt i32 %v8, 4096
  br i1 %v9, label %b2, label %b3

b2:                                               ; preds = %b1
  %v10 = add nuw nsw i32 %v6, -114687
  br label %b13

b3:                                               ; preds = %b1
  %v11 = icmp eq i32 %v8, 4096
  br i1 %v11, label %b4, label %b13

b4:                                               ; preds = %b3
  %v12 = and i32 %v7, 65535
  %v13 = and i32 %v5, 1
  %v14 = add nuw nsw i32 %v12, %v13
  br label %b13

b5:                                               ; preds = %b0
  %v15 = icmp ugt i32 %v1, 2139095040
  br i1 %v15, label %b6, label %b7

b6:                                               ; preds = %b5
  %v16 = lshr i32 %v0, 13
  %v17 = and i32 %v16, 511
  %v18 = or i32 %v17, 32256
  br label %b13

b7:                                               ; preds = %b5
  %v19 = icmp ugt i32 %v1, 1199570943
  br i1 %v19, label %b13, label %b8

b8:                                               ; preds = %b7
  %v20 = icmp ult i32 %v1, 754974720
  br i1 %v20, label %b13, label %b9

b9:                                               ; preds = %b8
  %v21 = lshr i32 %v1, 23
  %v22 = sub nsw i32 113, %v21
  %v23 = and i32 %v0, 8388607
  %v24 = or i32 %v23, 8388608
  %v25 = add nsw i32 %v21, -81
  %v26 = shl i32 %v24, %v25
  %v27 = icmp ne i32 %v26, 0
  %v28 = lshr i32 %v24, %v22
  %v29 = zext i1 %v27 to i32
  %v30 = lshr i32 %v28, 13
  %v31 = and i32 %v28, 8191
  %v32 = or i32 %v31, %v29
  %v33 = icmp ugt i32 %v32, 4096
  br i1 %v33, label %b10, label %b11

b10:                                              ; preds = %b9
  %v34 = add nuw nsw i32 %v30, 1
  br label %b13

b11:                                              ; preds = %b9
  %v35 = icmp eq i32 %v32, 4096
  br i1 %v35, label %b12, label %b13

b12:                                              ; preds = %b11
  %v36 = and i32 %v30, 1
  %v37 = add nuw nsw i32 %v36, %v30
  br label %b13

b13:                                              ; preds = %b12, %b11, %b10, %b8, %b7, %b6, %b4, %b3, %b2
  %v38 = phi i32 [ %v18, %b6 ], [ %v10, %b2 ], [ %v14, %b4 ], [ %v7, %b3 ], [ 31744, %b7 ], [ 0, %b8 ], [ %v34, %b10 ], [ %v37, %b12 ], [ %v30, %b11 ]
  %v39 = lshr i32 %v0, 16
  %v40 = and i32 %v39, 32768
  %v41 = or i32 %v38, %v40
  %vlast = trunc i32 %v41 to i16
  ret i16 %vlast
}

; Function Attrs: nofree nosync nounwind memory(none)
define weak dso_local float @__extendhfsf2(i16 %a0) local_unnamed_addr #4 {
b0:
  %v1 = and i16 %a0, 32767
  %v2 = zext i16 %v1 to i32
  %v3 = add nsw i16 %v1, -1024
  %v4 = icmp ult i16 %v3, 30720
  br i1 %v4, label %b1, label %b2

b1:                                               ; preds = %b0
  %v5 = shl nuw nsw i32 %v2, 13
  %v6 = add nuw nsw i32 %v5, 939524096
  br label %b6

b2:                                               ; preds = %b0
  %v7 = icmp ugt i16 %v1, 31743
  br i1 %v7, label %b3, label %b4

b3:                                               ; preds = %b2
  %v8 = shl nuw nsw i32 %v2, 13
  %v9 = or i32 %v8, 2139095040
  br label %b6

b4:                                               ; preds = %b2
  %v10 = icmp eq i16 %v1, 0
  br i1 %v10, label %b6, label %b5

b5:                                               ; preds = %b4
  %v11 = icmp ult i16 %v1, 256
  %v12 = lshr i32 %v2, 8
  %v13 = select i1 %v11, i32 %v2, i32 %v12
  %v14 = select i1 %v11, i32 32, i32 24
  %v15 = icmp ult i32 %v13, 16
  %v16 = lshr i32 %v13, 4
  %v17 = add nsw i32 %v14, -4
  %v18 = select i1 %v15, i32 %v13, i32 %v16
  %v19 = select i1 %v15, i32 %v14, i32 %v17
  %v20 = icmp ult i32 %v18, 4
  %v21 = lshr i32 %v18, 2
  %v22 = add nsw i32 %v19, -2
  %v23 = select i1 %v20, i32 %v18, i32 %v21
  %v24 = select i1 %v20, i32 %v19, i32 %v22
  %v25 = icmp ult i32 %v23, 2
  %v26 = sub nsw i32 0, %v23
  %v27 = select i1 %v25, i32 %v26, i32 -2
  %v28 = add nsw i32 %v27, %v24
  %v29 = add nsw i32 %v28, -8
  %v30 = shl i32 %v2, %v29
  %v31 = xor i32 %v30, 8388608
  %v32 = shl i32 %v28, 23
  %v33 = sub i32 1124073472, %v32
  %v34 = or i32 %v31, %v33
  br label %b6

b6:                                               ; preds = %b5, %b4, %b3, %b1
  %v35 = phi i32 [ %v6, %b1 ], [ %v9, %b3 ], [ %v34, %b5 ], [ 0, %b4 ]
  %v36 = and i16 %a0, -32768
  %v37 = zext i16 %v36 to i32
  %v38 = shl nuw i32 %v37, 16
  %v39 = or i32 %v35, %v38
  %v40 = bitcast i32 %v39 to float
  ret float %v40
}

; Function Attrs: alwaysinline mustprogress nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #5

; Function Attrs: alwaysinline mustprogress nocallback nofree nosync nounwind willreturn memory(none)
declare <16 x i8> @llvm.aarch64.neon.tbl1.v16i8(<16 x i8>, <16 x i8>) #6

; Function Attrs: alwaysinline mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x half> @llvm.fmuladd.v8f16(<8 x half>, <8 x half>, <8 x half>) #7

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.value(metadata, metadata, metadata) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare <8 x float> @llvm.fmuladd.v8f32(<8 x float>, <8 x float>, <8 x float>) #8

attributes #0 = { "target-cpu"="apple-m2" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #3 = { noinline "target-cpu"="apple-m2" }
attributes #4 = { nofree nosync nounwind memory(none) "target-cpu"="apple-m2" "target-features" }
attributes #5 = { alwaysinline mustprogress nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #6 = { alwaysinline mustprogress nocallback nofree nosync nounwind willreturn memory(none) }
attributes #7 = { alwaysinline mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.ident = !{!2}
!llvm.module.flags = !{!3, !4, !5, !6, !7, !8, !9, !10}

!0 = distinct !DICompileUnit(language: DW_LANG_C, file: !1, producer: "TVM", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "IRModule.CodeGenLLVM", directory: ".")
!2 = !{!"Homebrew clang version 17.0.6"}
!3 = !{i32 2, !"SDK Version", [2 x i32] [i32 27, i32 0]}
!4 = !{i32 1, !"wchar_size", i32 4}
!5 = !{i32 8, !"PIC Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 1}
!7 = !{i32 7, !"frame-pointer", i32 1}
!8 = !{i32 2, !"tvm_target", !"llvm -mtriple=arm64-apple-darwin23.1.0 -mcpu=apple-m2"}
!9 = !{i32 4, !"Debug Info Version", i32 3}
!10 = !{i32 4, !"Dwarf Version", i32 2}
!11 = distinct !DISubprogram(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2", scope: !1, file: !1, type: !12, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17)
!12 = !DISubroutineType(types: !13)
!13 = !{!14, !15, !16, !14, !15, !16, !15}
!14 = !DIBasicType(name: "int32", size: 32, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null)
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14)
!17 = !{!18, !19, !20, !21, !22, !23}
!18 = !DILocalVariable(name: "args", arg: 1, scope: !11, file: !1, type: !15)
!19 = !DILocalVariable(name: "arg_type_ids", arg: 2, scope: !11, file: !1, type: !16)
!20 = !DILocalVariable(name: "num_args", arg: 3, scope: !11, file: !1, type: !14)
!21 = !DILocalVariable(name: "out_ret_value", arg: 4, scope: !11, file: !1, type: !15)
!22 = !DILocalVariable(name: "out_ret_tcode", arg: 5, scope: !11, file: !1, type: !16)
!23 = !DILocalVariable(name: "resource_handle", arg: 6, scope: !11, file: !1, type: !15)
!24 = !DILocation(line: 0, scope: !11)
!25 = !{!"branch_weights", i32 1048576, i32 1}
!26 = !{!27, !27, i64 0}
!27 = !{!"ctx_ptr", !28, i64 0}
!28 = !{!"tvm-tbaa"}
!29 = !{!"branch_weights", i32 1, i32 1048576}
!30 = !{!31, !31, i64 0}
!31 = !{!"0x79b1364b40.w4.b0", !32, i64 0}
!32 = !{!"0x79b1364b40.w8.b0", !33, i64 0}
!33 = !{!"0x79b1364b40.w16.b0", !34, i64 0}
!34 = !{!"0x79b1364b40.w32.b0", !35, i64 0}
!35 = !{!"0x79b1364b40.w64.b0", !36, i64 0}
!36 = !{!"0x79b1364b40.w128.b0", !37, i64 0}
!37 = !{!"0x79b1364b40.w256.b0", !38, i64 0}
!38 = !{!"0x79b1364b40.w512.b0", !39, i64 0}
!39 = !{!"0x79b1364b40.w1024.b0", !40, i64 0}
!40 = !{!"0x79b1364b40", !28, i64 0}
!41 = !DILocalVariable(name: "A.code", scope: !11, file: !1, type: !14)
!42 = !{!43, !43, i64 0}
!43 = !{!"0x79b1364b40.w4.b4", !32, i64 0}
!44 = !DILocalVariable(name: "LUT.code", scope: !11, file: !1, type: !14)
!45 = !{!46, !46, i64 0}
!46 = !{!"0x79b1364b40.w4.b8", !47, i64 0}
!47 = !{!"0x79b1364b40.w8.b8", !33, i64 0}
!48 = !DILocalVariable(name: "Scales.code", scope: !11, file: !1, type: !14)
!49 = !{!50, !50, i64 0}
!50 = !{!"0x79b1364b40.w4.b12", !47, i64 0}
!51 = !DILocalVariable(name: "LUT_Scales.code", scope: !11, file: !1, type: !14)
!52 = !{!53, !53, i64 0}
!53 = !{!"0x79b1364b40.w4.b16", !54, i64 0}
!54 = !{!"0x79b1364b40.w8.b16", !55, i64 0}
!55 = !{!"0x79b1364b40.w16.b16", !34, i64 0}
!56 = !DILocalVariable(name: "LUT_Biases.code", scope: !11, file: !1, type: !14)
!57 = !{!58, !58, i64 0}
!58 = !{!"0x79b1364b40.w4.b20", !54, i64 0}
!59 = !DILocalVariable(name: "C.code", scope: !11, file: !1, type: !14)
!60 = !DILocalVariable(name: "A", scope: !11, file: !1, type: !15)
!61 = !DILocalVariable(name: "LUT", scope: !11, file: !1, type: !15)
!62 = !DILocalVariable(name: "Scales", scope: !11, file: !1, type: !15)
!63 = !DILocalVariable(name: "LUT_Scales", scope: !11, file: !1, type: !15)
!64 = !DILocalVariable(name: "LUT_Biases", scope: !11, file: !1, type: !15)
!65 = !DILocalVariable(name: "C", scope: !11, file: !1, type: !15)
!66 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.shape", scope: !11, file: !1, type: !67)
!67 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !68)
!68 = !DIBasicType(name: "int64", size: 64, encoding: DW_ATE_signed)
!69 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.A.strides", scope: !11, file: !1, type: !67)
!70 = !DILocalVariable(name: "dev_id", scope: !11, file: !1, type: !14)
!71 = !DILocalVariable(name: "A", scope: !11, file: !1, type: !72)
!72 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !73)
!73 = !DIBasicType(name: "uint8", size: 8, encoding: DW_ATE_unsigned)
!74 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.shape", scope: !11, file: !1, type: !67)
!75 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT.strides", scope: !11, file: !1, type: !67)
!76 = !DILocalVariable(name: "LUT", scope: !11, file: !1, type: !77)
!77 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !78)
!78 = !DIBasicType(name: "int8", size: 8, encoding: DW_ATE_signed)
!79 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.shape", scope: !11, file: !1, type: !67)
!80 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.Scales.strides", scope: !11, file: !1, type: !67)
!81 = !DILocalVariable(name: "Scales", scope: !11, file: !1, type: !82)
!82 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !83)
!83 = !DIBasicType(name: "float16", size: 16, encoding: DW_ATE_float)
!84 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.shape", scope: !11, file: !1, type: !67)
!85 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Scales.strides", scope: !11, file: !1, type: !67)
!86 = !DILocalVariable(name: "LUT_Scales", scope: !11, file: !1, type: !82)
!87 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.shape", scope: !11, file: !1, type: !67)
!88 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.LUT_Biases.strides", scope: !11, file: !1, type: !67)
!89 = !DILocalVariable(name: "LUT_Biases", scope: !11, file: !1, type: !82)
!90 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.shape", scope: !11, file: !1, type: !67)
!91 = !DILocalVariable(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2.C.strides", scope: !11, file: !1, type: !67)
!92 = !DILocalVariable(name: "C", scope: !11, file: !1, type: !82)
!93 = !{!94, !94, i64 0}
!94 = !{!"0x79b1364c60.w8.b0", !95, i64 0}
!95 = !{!"0x79b1364c60.w16.b0", !96, i64 0}
!96 = !{!"0x79b1364c60.w32.b0", !97, i64 0}
!97 = !{!"0x79b1364c60.w64.b0", !98, i64 0}
!98 = !{!"0x79b1364c60.w128.b0", !99, i64 0}
!99 = !{!"0x79b1364c60.w256.b0", !100, i64 0}
!100 = !{!"0x79b1364c60.w512.b0", !101, i64 0}
!101 = !{!"0x79b1364c60.w1024.b0", !102, i64 0}
!102 = !{!"0x79b1364c60", !28, i64 0}
!103 = !{!104, !104, i64 0}
!104 = !{!"0x79b1364c60.w8.b8", !95, i64 0}
!105 = !{!106, !106, i64 0}
!106 = !{!"0x79b1364c60.w8.b16", !107, i64 0}
!107 = !{!"0x79b1364c60.w16.b16", !96, i64 0}
!108 = !{!109, !109, i64 0}
!109 = !{!"0x79b1365380.w8.b16", !110, i64 0}
!110 = !{!"0x79b1365380.w16.b16", !111, i64 0}
!111 = !{!"0x79b1365380.w32.b0", !112, i64 0}
!112 = !{!"0x79b1365380.w64.b0", !113, i64 0}
!113 = !{!"0x79b1365380.w128.b0", !114, i64 0}
!114 = !{!"0x79b1365380.w256.b0", !115, i64 0}
!115 = !{!"0x79b1365380.w512.b0", !116, i64 0}
!116 = !{!"0x79b1365380.w1024.b0", !117, i64 0}
!117 = !{!"0x79b1365380", !28, i64 0}
!118 = !{!119, !119, i64 0}
!119 = !{!"0x79b1365380.w8.b8", !120, i64 0}
!120 = !{!"0x79b1365380.w16.b0", !111, i64 0}
!121 = !{!122, !122, i64 0}
!122 = !{!"0x79b1364d20.w8.b0", !123, i64 0}
!123 = !{!"0x79b1364d20.w16.b0", !124, i64 0}
!124 = !{!"0x79b1364d20.w32.b0", !125, i64 0}
!125 = !{!"0x79b1364d20.w64.b0", !126, i64 0}
!126 = !{!"0x79b1364d20.w128.b0", !127, i64 0}
!127 = !{!"0x79b1364d20.w256.b0", !128, i64 0}
!128 = !{!"0x79b1364d20.w512.b0", !129, i64 0}
!129 = !{!"0x79b1364d20.w1024.b0", !130, i64 0}
!130 = !{!"0x79b1364d20", !28, i64 0}
!131 = !{!132, !132, i64 0}
!132 = !{!"0x79b1364d20.w8.b8", !123, i64 0}
!133 = !{!134, !134, i64 0}
!134 = !{!"0x79b1364d20.w8.b16", !135, i64 0}
!135 = !{!"0x79b1364d20.w16.b16", !124, i64 0}
!136 = !{!137, !137, i64 0}
!137 = !{!"0x79b1365200.w8.b16", !138, i64 0}
!138 = !{!"0x79b1365200.w16.b16", !139, i64 0}
!139 = !{!"0x79b1365200.w32.b0", !140, i64 0}
!140 = !{!"0x79b1365200.w64.b0", !141, i64 0}
!141 = !{!"0x79b1365200.w128.b0", !142, i64 0}
!142 = !{!"0x79b1365200.w256.b0", !143, i64 0}
!143 = !{!"0x79b1365200.w512.b0", !144, i64 0}
!144 = !{!"0x79b1365200.w1024.b0", !145, i64 0}
!145 = !{!"0x79b1365200", !28, i64 0}
!146 = !{!147, !147, i64 0}
!147 = !{!"0x79b1365200.w8.b8", !148, i64 0}
!148 = !{!"0x79b1365200.w16.b0", !139, i64 0}
!149 = !{!150, !150, i64 0}
!150 = !{!"0x79b13647e0.w8.b0", !151, i64 0}
!151 = !{!"0x79b13647e0.w16.b0", !152, i64 0}
!152 = !{!"0x79b13647e0.w32.b0", !153, i64 0}
!153 = !{!"0x79b13647e0.w64.b0", !154, i64 0}
!154 = !{!"0x79b13647e0.w128.b0", !155, i64 0}
!155 = !{!"0x79b13647e0.w256.b0", !156, i64 0}
!156 = !{!"0x79b13647e0.w512.b0", !157, i64 0}
!157 = !{!"0x79b13647e0.w1024.b0", !158, i64 0}
!158 = !{!"0x79b13647e0", !28, i64 0}
!159 = !{!160, !160, i64 0}
!160 = !{!"0x79b13647e0.w8.b8", !151, i64 0}
!161 = !{!162, !162, i64 0}
!162 = !{!"0x79b13647e0.w8.b16", !163, i64 0}
!163 = !{!"0x79b13647e0.w16.b16", !152, i64 0}
!164 = !{!165, !165, i64 0}
!165 = !{!"0x79b1365110.w8.b16", !166, i64 0}
!166 = !{!"0x79b1365110.w16.b16", !167, i64 0}
!167 = !{!"0x79b1365110.w32.b0", !168, i64 0}
!168 = !{!"0x79b1365110.w64.b0", !169, i64 0}
!169 = !{!"0x79b1365110.w128.b0", !170, i64 0}
!170 = !{!"0x79b1365110.w256.b0", !171, i64 0}
!171 = !{!"0x79b1365110.w512.b0", !172, i64 0}
!172 = !{!"0x79b1365110.w1024.b0", !173, i64 0}
!173 = !{!"0x79b1365110", !28, i64 0}
!174 = !{!175, !175, i64 0}
!175 = !{!"0x79b1365110.w8.b8", !176, i64 0}
!176 = !{!"0x79b1365110.w16.b0", !167, i64 0}
!177 = !{!178, !178, i64 0}
!178 = !{!"0x79b1365950.w8.b0", !179, i64 0}
!179 = !{!"0x79b1365950.w16.b0", !180, i64 0}
!180 = !{!"0x79b1365950.w32.b0", !181, i64 0}
!181 = !{!"0x79b1365950.w64.b0", !182, i64 0}
!182 = !{!"0x79b1365950.w128.b0", !183, i64 0}
!183 = !{!"0x79b1365950.w256.b0", !184, i64 0}
!184 = !{!"0x79b1365950.w512.b0", !185, i64 0}
!185 = !{!"0x79b1365950.w1024.b0", !186, i64 0}
!186 = !{!"0x79b1365950", !28, i64 0}
!187 = !{!188, !188, i64 0}
!188 = !{!"0x79b1365950.w8.b8", !179, i64 0}
!189 = !{!190, !190, i64 0}
!190 = !{!"0x79b1365080.w8.b8", !191, i64 0}
!191 = !{!"0x79b1365080.w16.b0", !192, i64 0}
!192 = !{!"0x79b1365080.w32.b0", !193, i64 0}
!193 = !{!"0x79b1365080.w64.b0", !194, i64 0}
!194 = !{!"0x79b1365080.w128.b0", !195, i64 0}
!195 = !{!"0x79b1365080.w256.b0", !196, i64 0}
!196 = !{!"0x79b1365080.w512.b0", !197, i64 0}
!197 = !{!"0x79b1365080.w1024.b0", !198, i64 0}
!198 = !{!"0x79b1365080", !28, i64 0}
!199 = !{!200, !200, i64 0}
!200 = !{!"0x79b13656e0.w8.b0", !201, i64 0}
!201 = !{!"0x79b13656e0.w16.b0", !202, i64 0}
!202 = !{!"0x79b13656e0.w32.b0", !203, i64 0}
!203 = !{!"0x79b13656e0.w64.b0", !204, i64 0}
!204 = !{!"0x79b13656e0.w128.b0", !205, i64 0}
!205 = !{!"0x79b13656e0.w256.b0", !206, i64 0}
!206 = !{!"0x79b13656e0.w512.b0", !207, i64 0}
!207 = !{!"0x79b13656e0.w1024.b0", !208, i64 0}
!208 = !{!"0x79b13656e0", !28, i64 0}
!209 = !{!210, !210, i64 0}
!210 = !{!"0x79b13656e0.w8.b8", !201, i64 0}
!211 = !{!212, !212, i64 0}
!212 = !{!"0x79b1364f90.w8.b8", !213, i64 0}
!213 = !{!"0x79b1364f90.w16.b0", !214, i64 0}
!214 = !{!"0x79b1364f90.w32.b0", !215, i64 0}
!215 = !{!"0x79b1364f90.w64.b0", !216, i64 0}
!216 = !{!"0x79b1364f90.w128.b0", !217, i64 0}
!217 = !{!"0x79b1364f90.w256.b0", !218, i64 0}
!218 = !{!"0x79b1364f90.w512.b0", !219, i64 0}
!219 = !{!"0x79b1364f90.w1024.b0", !220, i64 0}
!220 = !{!"0x79b1364f90", !28, i64 0}
!221 = !{!222, !222, i64 0}
!222 = !{!"0x79b1365710.w8.b0", !223, i64 0}
!223 = !{!"0x79b1365710.w16.b0", !224, i64 0}
!224 = !{!"0x79b1365710.w32.b0", !225, i64 0}
!225 = !{!"0x79b1365710.w64.b0", !226, i64 0}
!226 = !{!"0x79b1365710.w128.b0", !227, i64 0}
!227 = !{!"0x79b1365710.w256.b0", !228, i64 0}
!228 = !{!"0x79b1365710.w512.b0", !229, i64 0}
!229 = !{!"0x79b1365710.w1024.b0", !230, i64 0}
!230 = !{!"0x79b1365710", !28, i64 0}
!231 = !{!232, !232, i64 0}
!232 = !{!"0x79b1365710.w8.b8", !223, i64 0}
!233 = !{!234, !234, i64 0}
!234 = !{!"0x79b1364a80.w8.b8", !235, i64 0}
!235 = !{!"0x79b1364a80.w16.b0", !236, i64 0}
!236 = !{!"0x79b1364a80.w32.b0", !237, i64 0}
!237 = !{!"0x79b1364a80.w64.b0", !238, i64 0}
!238 = !{!"0x79b1364a80.w128.b0", !239, i64 0}
!239 = !{!"0x79b1364a80.w256.b0", !240, i64 0}
!240 = !{!"0x79b1364a80.w512.b0", !241, i64 0}
!241 = !{!"0x79b1364a80.w1024.b0", !242, i64 0}
!242 = !{!"0x79b1364a80", !28, i64 0}
!243 = !{i32 -1, i32 1}
!244 = distinct !DISubprogram(name: "qgemm_lut_t1_int8_m1024_k8192_n1_b2_compute_", scope: !1, file: !1, type: !245, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !247)
!245 = !DISubroutineType(types: !246)
!246 = !{!14, !14, !77, !72, !82, !82, !82, !82}
!247 = !{!248, !249, !250, !251, !252, !253, !254}
!248 = !DILocalVariable(name: "dev_id", arg: 1, scope: !244, file: !1, type: !14)
!249 = !DILocalVariable(name: "LUT", arg: 2, scope: !244, file: !1, type: !77)
!250 = !DILocalVariable(name: "A", arg: 3, scope: !244, file: !1, type: !72)
!251 = !DILocalVariable(name: "Scales", arg: 4, scope: !244, file: !1, type: !82)
!252 = !DILocalVariable(name: "LUT_Scales", arg: 5, scope: !244, file: !1, type: !82)
!253 = !DILocalVariable(name: "LUT_Biases", arg: 6, scope: !244, file: !1, type: !82)
!254 = !DILocalVariable(name: "C", arg: 7, scope: !244, file: !1, type: !82)
!255 = !DILocation(line: 0, scope: !244)
!256 = !DILocalVariable(name: "CBits", scope: !244, file: !1, type: !82)
!257 = !DILocalVariable(name: "C.global", scope: !244, file: !1, type: !82)
!258 = !DILocalVariable(name: "k.outer", scope: !244, file: !1, type: !14)
!259 = !{!260, !260, i64 0}
!260 = !{!"__fp16", !261, i64 0}
!261 = !{!"omnipotent char", !262, i64 0}
!262 = !{!"Simple C++ TBAA"}
!263 = distinct !{!263, !264}
!264 = !{!"llvm.loop.mustprogress"}
!265 = !DILocalVariable(name: "m.c.outer", scope: !244, file: !1, type: !14)
!266 = !DILocalVariable(name: "cse_var_2", scope: !244, file: !1, type: !14)
!267 = !DILocalVariable(name: "cse_var_1", scope: !244, file: !1, type: !14)
!268 = !{!269, !269, i64 0}
!269 = !{!"0x79b1364630", !28, i64 0}
!270 = !{!271, !271, i64 0}
!271 = !{!"0x79b1364600", !28, i64 0}
!272 = !DILocalVariable(name: "m.inner.outer", scope: !244, file: !1, type: !14)
!273 = !DILocalVariable(name: "cse_var_34", scope: !244, file: !1, type: !14)
!274 = !DILocalVariable(name: "cse_var_33", scope: !244, file: !1, type: !14)
!275 = !DILocalVariable(name: "cse_var_32", scope: !244, file: !1, type: !14)
!276 = !DILocalVariable(name: "cse_var_31", scope: !244, file: !1, type: !14)
!277 = !DILocalVariable(name: "cse_var_30", scope: !244, file: !1, type: !14)
!278 = !DILocalVariable(name: "cse_var_29", scope: !244, file: !1, type: !14)
!279 = !DILocalVariable(name: "cse_var_28", scope: !244, file: !1, type: !14)
!280 = !DILocalVariable(name: "cse_var_27", scope: !244, file: !1, type: !14)
!281 = !DILocalVariable(name: "cse_var_26", scope: !244, file: !1, type: !14)
!282 = !DILocalVariable(name: "cse_var_25", scope: !244, file: !1, type: !14)
!283 = !DILocalVariable(name: "cse_var_24", scope: !244, file: !1, type: !14)
!284 = !DILocalVariable(name: "cse_var_23", scope: !244, file: !1, type: !14)
!285 = !DILocalVariable(name: "cse_var_22", scope: !244, file: !1, type: !14)
!286 = !DILocalVariable(name: "cse_var_21", scope: !244, file: !1, type: !14)
!287 = !DILocalVariable(name: "cse_var_20", scope: !244, file: !1, type: !14)
!288 = !DILocalVariable(name: "cse_var_19", scope: !244, file: !1, type: !14)
!289 = !DILocalVariable(name: "cse_var_18", scope: !244, file: !1, type: !14)
!290 = !DILocalVariable(name: "cse_var_17", scope: !244, file: !1, type: !14)
!291 = !DILocalVariable(name: "cse_var_16", scope: !244, file: !1, type: !14)
!292 = !DILocalVariable(name: "cse_var_15", scope: !244, file: !1, type: !14)
!293 = !DILocalVariable(name: "cse_var_14", scope: !244, file: !1, type: !14)
!294 = !DILocalVariable(name: "cse_var_13", scope: !244, file: !1, type: !14)
!295 = !DILocalVariable(name: "cse_var_12", scope: !244, file: !1, type: !14)
!296 = !DILocalVariable(name: "cse_var_11", scope: !244, file: !1, type: !14)
!297 = !DILocalVariable(name: "cse_var_10", scope: !244, file: !1, type: !14)
!298 = !DILocalVariable(name: "cse_var_9", scope: !244, file: !1, type: !14)
!299 = !DILocalVariable(name: "cse_var_8", scope: !244, file: !1, type: !14)
!300 = !DILocalVariable(name: "cse_var_7", scope: !244, file: !1, type: !14)
!301 = !DILocalVariable(name: "cse_var_6", scope: !244, file: !1, type: !14)
!302 = !DILocalVariable(name: "cse_var_5", scope: !244, file: !1, type: !14)
!303 = !DILocalVariable(name: "cse_var_4", scope: !244, file: !1, type: !14)
!304 = !DILocalVariable(name: "cse_var_3", scope: !244, file: !1, type: !14)
!305 = !{!306, !306, i64 0}
!306 = !{!"0x79b13654d0", !28, i64 0}
