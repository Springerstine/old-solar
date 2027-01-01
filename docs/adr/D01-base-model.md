# D1. Base model

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Qwen3-8B-Base (Apache-2.0)

Meaning: 36 layers, 8 KV heads, head size 128, vocab 151,936 (from its config).

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.

Check on 25 Nov 2026: the current main config.json has num_hidden_layers 36, num_key_value_heads 8, head_dim 128, and vocab_size 151936.
That file is not a pinned commit: https://huggingface.co/Qwen/Qwen3-8B-Base/raw/main/config.json
