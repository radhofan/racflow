---
name: benchmark-checklist
description: Vet performance numbers, latency claims, and ML evaluation metrics before reporting them — enforcing baseline comparisons, sample size, distribution/spread, warmups, and confound checks (Explain the Number). Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# benchmark-checklist

Never report a bare speedup ("2x faster") or a bare ML accuracy/latency number without explaining the number. Use this checklist for any performance optimization (`perf-issue`), ML model evaluation (`WISH-AI`), or build/runtime benchmark.

## Mandatory Vetting Checklist (Explain the Number)

Before claiming an improvement or publishing a metric, verify and report all six items:

1. **Exact Command & Environment:** exact CLI command, git commit SHA / dirty status, hardware (CPU/GPU/RAM), runtime/framework versions, and input dataset or fixture size.
2. **Apples-to-Apples Baseline:** before vs. after measured on the **same machine**, **same input**, and **same build mode** (e.g., release/prod build, not dev/debug mode; same ONNX/PyTorch precision and batch size).
3. **Warmup & Sample Size ($N$):** discard cold-start warmup runs (or report cold-start separately), run multiple iterations ($N \ge 10$ for microbenchmarks, or fixed holdout/CV split for ML), and never trust a single timing run.
4. **Distribution, Not Just Mean:** report median (`p50`), tail (`p95`/`p99`), and spread (`min`/`max` or std dev). For ML models, report per-class metrics / confusion matrix / slice metrics alongside aggregate F1/accuracy.
5. **Correctness & Equivalence Proof:** prove the faster version still produces the **exact same output** (or within explicitly stated numerical tolerance) via automated tests or differential checks.
6. **Confound Audit:** check caching effects, background load, data leakage between train/val splits, skipped work, or altered error handling that could fake a speedup.

## Performance Optimization Ladder (Cheapest First)

When optimizing latency or throughput, try changes in this order:
1. **Don't do it** (eliminate redundant work, duplicate queries, or unnecessary renders).
2. **Do it less** (batching, caching with clear invalidation, pagination, smaller payloads/images).
3. **Do it later** (lazy loading, async queues, streaming, deferring non-critical work).
4. **Do it faster** (better algorithm/data structure, SQL index, vectorized ops, ONNX quantization).

If any checklist item could not be measured directly, list it explicitly under `Could not verify`.
