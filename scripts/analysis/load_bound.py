"""Products-per-load bound for L1-table LUT kernels (calculated).
Inputs: probe rates in results/{m1,orin}/arm_model.json (measured) and
per-iteration load counts of the two inner loops (counted from clang -O3
-mcpu=apple-m1 assembly of src/reglut_neon.cpp rows16 and Vec-LUT's
ADD_TABLE_ENTRIES_BLOCK4). Writes results/load_bound.json."""
import json, pathlib
R = pathlib.Path(__file__).resolve().parents[2] / "results"
LANES = 8            # int16 lanes per 128-bit load (exactness needs int16)
G_MAX = 5            # largest group a one-byte code allows (3^5 = 243 <= 256)
D = 16               # SDOT products per instruction
ceiling = G_MAX * LANES
# RegLUT rows16: per group, 16 table loads (the 16 index bytes come in one more load, not counted), 16 rows x 8 tokens x 5 weights;
# per G_T groups, flush: 2 loads per row (int32 partials) -> 32 loads per tile.
def reglut(GT): return GT * 16 * LANES * G_MAX / (GT * 16 + 32)
# Vec-LUT block4: 16 table loads + 4 accumulator loads (+4 stores) for 4 tables x 4 weights x 32 tokens.
vlut = 4 * 4 * 32 / (16 + 4)
out = {"label": "calculated", "ceiling_products_per_load": ceiling,
       "vlut_products_per_load": vlut, "vlut_fraction_of_ceiling": vlut / ceiling,
       "reglut_steady_products_per_load": ceiling, "devices": {}}
for dev, GT in [("m1", 24), ("orin", 16)]:
    i = json.load(open(R / dev / "arm_model.json"))["inputs"]
    lut = ceiling * i["rate_idx_per_cycle"]; dot = D * i["sdot_peak_per_cycle"]
    out["devices"][dev] = {"G_T": GT, "reglut_with_flush": reglut(GT),
        "lut_ceiling_products_per_cycle": lut, "sdot_peak_products_per_cycle": dot,
        "ceiling_ratio_lut_over_sdot": lut / dot}
json.dump(out, open(R / "load_bound.json", "w"), indent=1)
print(json.dumps(out, indent=1))
