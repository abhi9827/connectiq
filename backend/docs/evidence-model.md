# Evidence Model and Data Grounding

## Core Verification Paradigm

```
Public Source (URL, domain, content hash)
      ↓
Evidence Excerpt (Direct public citation, captured timestamp)
      ↓
Claim (Normalized statement, status: supported/conflicting)
      ↓
Graph / Profile / Timeline
```

## Anti-Hallucination Safeguards

1. **AI Is An Interpreter, Not An Author**:
   - The LLM receives existing structured public evidence and is asked to extract connections or synthesize explanations.
   - Outputs are strictly validated against input evidence IDs. If an assertion lacks citations, it is discarded.

2. **Conflict Preservation**:
   - If Source A states Person X is at Company 1, while Source B states Person X is at Company 2:
   - The engine DOES NOT guess or pick a winner.
   - Status is marked as `conflicting`. Both sources and evidence items are returned to the Flutter client with `status: "conflicting"` for transparent user evaluation.

3. **Cryptographic Content Hashing**:
   - Every source body is hashed (`compute_sha256`).
   - Re-fetching detects changes and stores a new `SourceVersion` record rather than silently overwriting historical facts.
