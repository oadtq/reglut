"""Copy a GGUF, replacing output.weight and token_embd.weight with the tensors of a donor GGUF
(our TQ2_0.gguf: output q6_K, token_embd q4_K), so every format shares identical non-ternary tensors.
usage: swap_head.py SRC.gguf DONOR.gguf DST.gguf"""
import sys, numpy as np, gguf
src, donor, dst = sys.argv[1:4]
rs, rd = gguf.GGUFReader(src), gguf.GGUFReader(donor)
dt = {t.name: t for t in rd.tensors}
arch = rs.fields['general.architecture'].contents()
w = gguf.GGUFWriter(dst, arch)
for k, f in rs.fields.items():
    if k.startswith('GGUF.') or k == 'general.architecture':
        continue
    vt = f.types[0]
    if vt == gguf.GGUFValueType.ARRAY:
        w.add_array(k, f.contents())
    else:
        w.add_key_value(k, f.contents(), vt)
for t in rs.tensors:
    s = dt[t.name] if t.name in ('output.weight', 'token_embd.weight') else t
    shape = [int(x) for x in reversed(s.shape)]
    print(t.name, t.tensor_type.name, '->', s.tensor_type.name, shape)
    # raw bytes; shape in elements for plain types, bytes for quantized
    w.add_tensor(t.name, np.asarray(s.data), raw_shape=shape, raw_dtype=s.tensor_type)
w.write_header_to_file(); w.write_kv_data_to_file(); w.write_tensors_to_file(); w.close()
