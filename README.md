# Tamper Proof AI — Public `.seal` Docker Demo (`seal-demo`)

Zero-secret containerized demo of a compiled **`.seal`** AI model running inside the hardened Linux `x86_64` Seal v13 runtime (`seal_cli` + `libseal.so` + public `seal_runtime.py` SDK + `tinyllm_demo.seal`, including `SEAL-RT-01..27` defenses).

Contains **zero** compiler source code, **zero** private keys, and **zero** plaintext model checkpoints.

## Quickstart (`ghcr.io/tamperproofai/seal-demo`)

```bash
# Run default clinical triage prompt inside compiled .seal binary
docker run --rm ghcr.io/tamperproofai/seal-demo:latest

# Pass a custom prompt (seal_cli path)
docker run --rm ghcr.io/tamperproofai/seal-demo:latest \
  run /opt/seal/tinyllm_demo.seal --prompt "Verify patient consent record" --steps 8 --accel cpu

# Or call libseal.so directly via the zero-secret ctypes SealModel SDK
docker run --rm --entrypoint python3 ghcr.io/tamperproofai/seal-demo:latest -c \
  'from seal_runtime import SealModel, ACCEL_CPU; m = SealModel("/opt/seal/tinyllm_demo.seal", accel=ACCEL_CPU); print(m.generate([1,5,9,13], steps=6)); m.close()'
```

## Build & Verify Locally (Including Zero-Leak Audit)

```bash
bash verify_zero_leaks.sh
```

To rebuild `tamperproof-seal-demo-linux-x86_64.tar.gz` from a local [`tamperproofai/seal`](https://github.com/tamperproofai/seal) checkout and verify zero leaked strings/files:

```bash
bash verify_zero_leaks.sh --from-seal /path/to/seal
```

## Native Linux `x86_64` Tarball (No Docker Required)

```bash
curl -fsSL https://tamperproof.io/downloads/tamperproof-seal-demo-linux-x86_64.tar.gz | tar -xz
cd seal_demo_linux_x86_64
sha256sum -c SHA256SUMS
./seal_cli --seal-file ./tinyllm_demo.seal --prompt "Summarize clinical triage note" --steps 6 --accel cpu
```

- Repository: https://github.com/tamperproofai/seal
- Website: https://tamperproof.io
- Contact: sales@tamperproof.io
