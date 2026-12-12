# CalibCheck - public demo build for Render (free web service).
# Application code and demo data are pulled at build time from a private Hugging Face dataset repo,
# using the HF_TOKEN environment variable (read-only token, passed by Render as a build argument).
# This repository only holds the build recipe.
FROM python:3.12-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates libglib2.0-0 libgomp1 \
 && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 user
ENV HOME=/home/user \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
WORKDIR /home/user/app

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

ARG HF_TOKEN
ARG BUNDLE_URL=https://huggingface.co/datasets/bao0811/calibcheck-bundle/resolve/main
RUN set -e; test -n "${HF_TOKEN}" || (echo "HF_TOKEN is not set" >&2; exit 1); \
    for f in app.tar datasets.tar demo.db; do \
      curl -fsSL --retry 3 -H "Authorization: Bearer ${HF_TOKEN}" -o "/tmp/$f" "${BUNDLE_URL}/$f"; \
    done; \
    tar -xf /tmp/app.tar -C /home/user/app; \
    mkdir -p /home/user/data; tar -xf /tmp/datasets.tar -C /home/user/data; \
    mv /tmp/demo.db /home/user/data/demo.db; rm -f /tmp/*.tar; \
    chown -R user:user /home/user

USER user
ENV APP_ENV=production \
    COOKIE_SECURE=true \
    RATE_LIMIT_ENABLED=true \
    LANGCHAIN_TRACING_V2=false \
    OPENAI_API_KEY= \
    DATABASE_URL=sqlite:////home/user/data/demo.db \
    DATASETS_ROOT=/home/user/data/datasets \
    DEMO_SEQUENCE_PATH=kitti/2011_09_26/2011_09_26_drive_0005_sync \
    APPROVED_CORE_THRESHOLDS_PATH=/home/user/app/docs/calibcheck-handoff/approved_ground_truth_thresholds.json \
    MVP_FRAME_ORIGIN=https://portal-cohort5.edufun.ai \
    PORT=10000

EXPOSE 10000
CMD ["sh", "-c", "exec python -m uvicorn serve:app --app-dir /home/user/app/mvp --host 0.0.0.0 --port ${PORT} --proxy-headers --forwarded-allow-ips='*'"]
