# syntax=docker/dockerfile:1

# ---- builder: resolve dependencies into an isolated virtual environment ----
# Pin a specific slim base for small, reproducible images.
FROM python:3.12-slim AS builder

# Keep Python from writing .pyc files and buffering stdout/stderr, and stop pip
# from caching wheels or phoning home during the build.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Install into a self-contained venv so the runtime stage can copy it wholesale
# without dragging along pip, build caches, or any compiler toolchain.
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# ---- runtime: minimal image carrying only the venv and application source ----
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

# Create an unprivileged user up front so copied files can be owned by it
# and the container never runs as root.
RUN useradd --create-home --uid 10001 appuser

# Bring over the prebuilt virtual environment, owned by the unprivileged user.
COPY --from=builder --chown=appuser:appuser /opt/venv /opt/venv

# Copy the application source, owned by the unprivileged user.
COPY --chown=appuser:appuser . .

USER appuser

CMD ["python", "app.py"]
