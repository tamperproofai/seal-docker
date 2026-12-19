# Tamper Proof AI — Public `.seal` Docker Demo (`seal-demo`)

Zero-secret containerized demo of a compiled **`.seal`** AI model running inside a tamper-resistant Linux `x86_64` runtime (`seal_cli` + public `seal_runtime.py` SDK + `tinyllm_demo.seal`).

Contains **zero** compiler source code, **zero** private keys, and **zero** plaintext model checkpoints.

## Quickstart (`ghcr.io/tamperproofai/seal-demo`)

```bash
# Run default clinical triage prompt inside compiled .seal binary
docker run --rm ghcr.io/tamperproofai/seal-demo:latest

# Or pass a custom prompt
docker run --rm ghcr.io/tamperproofai/seal-demo:latest \
  run /opt/seal/tinyllm_demo.seal --prompt "Verify patient consent record" --steps 8 --accel cpu
```

## Native Linux `x86_64` Tarball (No Docker Required)

```bash
curl -fsSL https://tamperproof.io/downloads/tamperproof-seal-demo-linux-x86_64.tar.gz | tar -xz
cd seal_demo_linux_x86_64
./seal_cli --seal-file ./tinyllm_demo.seal --prompt "Summarize clinical triage note" --steps 6 --accel cpu
```

- Website: https://tamperproof.io
- Contact: sales@tamperproof.io
