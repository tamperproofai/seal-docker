#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARBALL="$ROOT_DIR/tamperproof-seal-demo-linux-x86_64.tar.gz"
IMAGE_TAG="seal-demo:verify"
SEAL_SRC=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --from-seal) SEAL_SRC="$2"; shift 2 ;;
        --image) IMAGE_TAG="$2"; shift 2 ;;
        *) echo "Unknown arg: $1" >&2; exit 2 ;;
    esac
done

if [[ -n "$SEAL_SRC" ]]; then
    SEAL_ABS="$(cd "$SEAL_SRC" && pwd)"
    echo "[seal-docker] Rebuilding Linux x86_64 demo tarball from $SEAL_ABS ..."
    docker run --rm --platform linux/amd64 \
        -v "$SEAL_ABS:/src:ro" \
        -v "$ROOT_DIR:/out" \
        ubuntu:24.04 bash -lc \
        'export DEBIAN_FRONTEND=noninteractive && apt-get update -qq && apt-get install -y -qq g++ binutils python3 python3-pip >/dev/null && python3 -m pip install --break-system-packages --no-cache-dir -q numpy safetensors && python3 -B /src/v13/public_sdk/build_public_demo.py --platform linux --out /out/tamperproof-seal-demo-linux-x86_64.tar.gz'
fi

echo "[seal-docker] 1. Auditing tarball contents & zero-secret layout..."
TMP_CHK="$(mktemp -d)"
trap 'rm -rf "$TMP_CHK"' EXIT
tar -xzf "$TARBALL" -C "$TMP_CHK"
BDIR="$TMP_CHK/seal_demo_linux_x86_64"

for req in seal_cli libseal.so seal_runtime.py tinyllm_demo.seal vocab.json SHA256SUMS README.md; do
    test -e "$BDIR/$req" || { echo "MISSING: $req in $TARBALL" >&2; exit 1; }
done

LEAKED_FILES="$(find "$BDIR" \( -name '*keys*' -o -name '*.hpp' -o -name '*shieldc*' -o -name '*ward*' -o -name '*modelshield*' \) -print)"
if [[ -n "$LEAKED_FILES" ]]; then
    echo "FAIL: secret/compiler/legacy files found: $LEAKED_FILES" >&2
    exit 1
fi

FORBID_RE='SHIELD_SKIP_PT_DENY|SEAL_SKIP_PT_DENY|SHIELD_STRICT_ABORT|SEAL_STRICT_ABORT|MSV13-|v13_gemv_bgpu|v13_sd_wht_gl|V13_SIG0|V13_TEXTANCHOR|sm64_dm|--ticket|--telemetry'
for bin in "$BDIR/seal_cli" "$BDIR/libseal.so"; do
    if strings -n 6 "$bin" | grep -qiE "$FORBID_RE"; then
        echo "FAIL: forbidden plaintext string in $(basename "$bin")" >&2
        exit 1
    fi
done

echo "[seal-docker] 2. Building linux/amd64 container image ($IMAGE_TAG)..."
docker build --platform linux/amd64 -t "$IMAGE_TAG" "$ROOT_DIR"

echo "[seal-docker] 3. Verifying container execution (seal_cli + libseal.so SDK + SHA256SUMS)..."
CLI_OUT="$(docker run --rm --platform linux/amd64 "$IMAGE_TAG")"
echo "$CLI_OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert len(d["generated"])==6; print("CLI_OK", d["generated"])'

SDK_OUT="$(docker run --rm --platform linux/amd64 --entrypoint python3 "$IMAGE_TAG" -c \
    'import json; from seal_runtime import SealModel, ACCEL_CPU, _encode_prompt; from pathlib import Path; toks=_encode_prompt("Summarize clinical triage note", Path("/opt/seal/vocab.json")); m=SealModel("/opt/seal/tinyllm_demo.seal", accel=ACCEL_CPU); out=m.generate(toks, steps=6); tel=m.telemetry(); m.close(); assert tel["tamper_flags"]==0 and not tel["distill_tripped"]; print(json.dumps({"generated": out["generated"], "telemetry": tel}))')"
echo "$SDK_OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert len(d["generated"])==6; print("LIBSEAL_SO_OK", d["generated"])'

docker run --rm --platform linux/amd64 --entrypoint /bin/sh "$IMAGE_TAG" -c \
    'cd /opt/seal && sha256sum -c SHA256SUMS && ! find /opt/seal \( -name "*keys*" -o -name "*.hpp" -o -name "*shieldc*" \) | grep -q .'
echo "[seal-docker] ALL ZERO-LEAK & RUNTIME CHECKS PASSED"
