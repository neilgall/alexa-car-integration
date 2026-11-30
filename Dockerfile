FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Dependencies first, so this layer is cached until the lock changes.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev

COPY car_iot car_iot
COPY thing.crt .
COPY *.key ./
COPY AmazonRootCA1.pem .

ENV PATH="/app/.venv/bin:$PATH"
ENTRYPOINT ["python", "-m", "car_iot"]
