// Per-weight-matrix time inside a real prefill, for any llama.cpp-based tree (Vec-LUT fork, upstream main, bitnet.cpp).
// Uses the stock scheduler eval callback, asking for every node, so each node runs as its own graph and its wall time is
// the gap between consecutive "computed" callbacks. No kernel is patched; every tree pays the same per-node split overhead.
// Output: one JSON line per rep: {"total_ms", "plain_ms", "w": {"attn_q": ms, ...}, "other_ms"}; weights are grouped by their
// gguf name with the "blk.N." prefix removed. plain_ms is the same prefill without the callback (instrumentation overhead check).
// Usage: nodetime MODEL N THREADS REPS
#include "llama.h"
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>
#include <vector>

using clk = std::chrono::steady_clock;
struct St { clk::time_point last; std::map<std::string, double> w; double other = 0; bool on = false; };

static std::string wname(const ggml_tensor * t) {
    std::string s = t->name;
    if (s.rfind("blk.", 0) == 0) { size_t p = s.find('.', 4); s = s.substr(p + 1); }
    size_t q = s.rfind(".weight"); if (q != std::string::npos) s = s.substr(0, q);
    return s;
}

static bool cb(ggml_tensor * t, bool ask, void * ud) {
    St * st = (St *) ud;
    if (ask) return st->on;
    auto now = clk::now();
    double ms = std::chrono::duration<double, std::milli>(now - st->last).count();
    st->last = now;
    const ggml_tensor * w = t->op == GGML_OP_MUL_MAT ? t->src[0] : nullptr;
    if (w && strstr(w->name, ".weight")) st->w[wname(w)] += ms; else st->other += ms;
    return true;
}

static double run(llama_model * m, int n, int th, St * st) {
    auto cp = llama_context_default_params();
    cp.n_ctx = n + 16; cp.n_batch = n; cp.n_ubatch = n; cp.n_threads = th; cp.n_threads_batch = th;
    cp.cb_eval = cb; cp.cb_eval_user_data = st;
    llama_context * c = llama_init_from_model(m, cp);
    int nv = llama_vocab_n_tokens(llama_model_get_vocab(m));
    std::vector<llama_token> tok(n);
    for (int i = 0; i < n; i++) tok[i] = (i * 7919 + 13) % nv;
    llama_batch b = llama_batch_get_one(tok.data(), n);
    auto t0 = clk::now(); st->last = t0;
    if (llama_decode(c, b)) { fprintf(stderr, "decode failed\n"); exit(1); }
    double ms = std::chrono::duration<double, std::milli>(clk::now() - t0).count();
    llama_free(c);
    return ms;
}

int main(int argc, char ** argv) {
    if (argc < 5) { fprintf(stderr, "usage: nodetime MODEL N THREADS REPS\n"); return 1; }
    int n = atoi(argv[2]), th = atoi(argv[3]), reps = atoi(argv[4]);
    llama_backend_init();
    auto mp = llama_model_default_params(); mp.n_gpu_layers = 0;
    llama_model * m = llama_model_load_from_file(argv[1], mp);
    if (!m) return 1;
    St warm; run(m, n, th, &warm);                       // warmup (repack, page-in) without timing
    for (int r = 0; r < reps; r++) {
        St plain; double pms = run(m, n, th, &plain);    // callback present but asks for nothing: one graph
        St st; st.on = true; double tms = run(m, n, th, &st);
        printf("{\"rep\": %d, \"n\": %d, \"threads\": %d, \"total_ms\": %.3f, \"plain_ms\": %.3f, \"other_ms\": %.3f, \"w\": {", r, n, th, tms, pms, st.other);
        bool f = true;
        for (auto & kv : st.w) { printf("%s\"%s\": %.3f", f ? "" : ", ", kv.first.c_str(), kv.second); f = false; }
        printf("}}\n"); fflush(stdout);
    }
    llama_model_free(m);
    return 0;
}
