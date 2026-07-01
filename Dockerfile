FROM python:3.11-slim

WORKDIR /app

# Install deps first so Docker can cache this layer when only app code changes.
COPY backend/requirements.txt backend/requirements.txt
RUN pip install --no-cache-dir -r backend/requirements.txt

COPY backend/ backend/
COPY data/ data/
COPY evaluation/ evaluation/

ENV PYTHONUNBUFFERED=1

# Render sets PORT at runtime; gunicorn must bind to whatever it picks.
CMD ["sh", "-c", "gunicorn --chdir backend --bind 0.0.0.0:${PORT:-5000} app:app"]
