# Frontend
FROM node:22-alpine AS frontend
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ .
RUN npm run build

# Backend, que ademas sirve el frontend (como en el instalador)
FROM python:3.13-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY backend/requirements.txt docker/constraints.txt ./
RUN pip install --no-cache-dir -r requirements.txt -c constraints.txt

COPY backend/ ./backend/
COPY run.py .
COPY models/*.joblib ./models/
COPY --from=frontend /app/dist ./frontend/dist

# Certificado intermedio opcional (no se versiona): solo si esta presente.
RUN if [ -f backend/PerfectSSL.crt ]; then \
      cp backend/PerfectSSL.crt /usr/local/share/ca-certificates/ && update-ca-certificates; \
    fi

RUN mkdir -p /app/backend/data /keys

EXPOSE 8000
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000"]
