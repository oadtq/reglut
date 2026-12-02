"""Make a T-MAC-loadable copy of TQ2_0.gguf: the T-MAC fork has no per-tensor '<name>.scale' tensors, so fold
each scalar into the fp16 block scale d (d = 1.0 in the source blocks) and drop the .scale tensors.
usage: fold_scale.py SRC.gguf DST.gguf"""
import sys, numpy as np, gguf
src, dst = sys.argv[1:3]
rs = gguf.GGUFReader(src)
T = {t.name: t for t in rs.tensors}
w = gguf.GGUFWriter(dst, rs.fields['general.architecture'].contents())
for k, f in rs.fields.items():
    if k.startswith('GGUF.') or k == 'general.architecture':
        continue
    vt = f.types[0]
    if vt == gguf.GGUFValueType.ARRAY: w.add_array(k, f.contents())
    else: w.add_key_value(k, f.contents(), vt)
for t in rs.tensors:
    if t.name.endswith('.scale'): continue
    data = np.array(t.data, copy=True)
    if t.tensor_type == gguf.GGMLQuantizationType.TQ2_0:
        sc = np.float16(T[t.name[:-len('.weight')] + '.scale'].data[0])
        b = data.reshape(-1, 66)
        assert (b[:, 64:].view(np.float16) == 1).all()
        b[:, 64:] = np.full(len(b), sc, dtype=np.float16).view(np.uint8).reshape(-1, 2)
        data = b.reshape(data.shape)
    w.add_tensor(t.name, data, raw_dtype=t.tensor_type)  # gguf-py >= 0.10 derives the shape from the byte shape
w.write_header_to_file(); w.write_kv_data_to_file(); w.write_tensors_to_file(); w.close()
