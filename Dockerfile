FROM ubuntu:24.04

LABEL org.opencontainers.image.source="https://github.com/tamperproofai/seal-docker"
LABEL org.opencontainers.image.description="Tamper Proof AI zero-secret compiled .seal runtime demo (TinyLLM + Public SDK)"
LABEL org.opencontainers.image.licenses="NOASSERTION"

RUN apt-get update && apt-get install -y --no-install-recommends python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/seal
ADD tamperproof-seal-demo-linux-x86_64.tar.gz /opt/seal/
RUN mv /opt/seal/seal_demo_linux_x86_64/* /opt/seal/ && rm -rf /opt/seal/seal_demo_linux_x86_64

ENTRYPOINT ["python3", "/opt/seal/seal_runtime.py"]
CMD ["run", "/opt/seal/tinyllm_demo.seal", "--prompt", "Summarize clinical triage note", "--steps", "6", "--accel", "cpu"]
