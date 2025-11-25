# Base image can be overridden via --build-arg
ARG BASE_IMAGE=python:3.9-slim
FROM ${BASE_IMAGE}

# Metadata as defined in OCI image spec
LABEL org.opencontainers.image.title="${APP_NAME:-Python Application}" \
      org.opencontainers.image.description="${APP_DESCRIPTION:-A Python application}" \
      org.opencontainers.image.vendor="${VENDOR:-Your Company}" \
      org.opencontainers.image.version="${VERSION:-1.0.0}"

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONHASHSEED=random \
    PIP_NO_CACHE_DIR=off \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    PIP_DEFAULT_TIMEOUT=100 \
    POETRY_VERSION=1.1.13 \
    POETRY_HOME="/opt/poetry" \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_NO_INTERACTION=1 \
    POETRY_CACHE_DIR='/var/cache/pypoetry' \
    PATH="$POETRY_HOME/bin:$PATH"

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install Poetry
RUN curl -sSL https://install.python-poetry.org | python3 - 

# Set working directory
WORKDIR /app

# Copy dependency files
COPY pyproject.toml poetry.lock* ./

# Install dependencies
RUN poetry install --no-dev --no-root --no-interaction --no-ansi

# Copy application code
COPY . .

# Install the project
RUN poetry install --no-dev --no-interaction --no-ansi

# Expose the application port
EXPOSE ${APP_PORT:-8000}

# Configure health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:${APP_PORT:-8000}/health || exit 1

# Run the application
CMD ["poetry", "run", "gunicorn", "--bind", "0.0.0.0:${APP_PORT:-8000}", "app:app"]
