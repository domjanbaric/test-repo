# syntax=docker/dockerfile:1

# Pin a specific slim base for small, reproducible images.
FROM python:3.12-slim AS base

# Keep Python from writing .pyc files and buffering stdout/stderr,
# so logs surface immediately in the container runtime.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Create an unprivileged user up front so copied files can be owned by it
# and the container never runs as root.
RUN useradd --create-home --uid 10001 appuser

# Install dependencies first so this layer is cached unless requirements change.
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application source, owned by the unprivileged user.
COPY --chown=appuser:appuser . .

USER appuser

CMD ["python", "app.py"]
