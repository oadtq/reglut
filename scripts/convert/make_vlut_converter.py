#!/usr/bin/env python3
"""Write a Vec-LUT variant of the (patched) fork converter for BitNet 2B4T: python3 make_vlut_converter.py <fork>/convert_hf_to_gguf.py out.py
Run it with BITNET_VLUT=1 PYTHONPATH=<fork>/gguf-py: out.py <hf_dir> --outtype f16 --outfile F16_vlut.gguf; then llama-quantize F16_vlut.gguf I2_V_4.gguf I2_V_4."""
import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src).read()
a = s.index("class BitnetModel(Model):")
b = s.index("data_torch = self.weight_quant(data_torch)", a)
ls = s.rfind("\n", 0, b) + 1
ind = s[ls:b]
add = ind + "if os.environ.get('BITNET_VLUT'):  # Vec-LUT input: sign weights plus a per-matrix scale tensor\n" \
    + ind + "    sc = data_torch.float().abs().mean().clamp(min=1e-5)\n" \
    + ind + "    yield (new_name, (data_torch.float() / sc).round().clamp(-1, 1).to(data_torch.dtype))\n" \
    + ind + "    yield (new_name.removesuffix('.weight') + '.scale', sc.reshape(1))\n" \
    + ind + "    return\n"
open(dst, "w").write(s[:ls] + add + s[ls:])
