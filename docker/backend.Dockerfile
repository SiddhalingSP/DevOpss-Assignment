# ============================================
# Backend Dockerfile — FastAPI (Python 3.11)
# ============================================
# Multi-stage not needed here; the app is tiny.
# We use python:3.11-slim for a small, secure image.

FROM python:3.11-slim

# Metadata
LABEL maintainer="devops-assignment"
LABEL description="FastAPI backend for DevOps Assignment"

# Set working directory
WORKDIR /app

# Install dependencies first (cached layer)
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY backend/app ./app

# Expose the port FastAPI listens on
EXPOSE 8000

# Health check — ECS/Cloud Run will use this
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')" || exit 1

# Run the application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
