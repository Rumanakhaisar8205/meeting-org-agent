
#!/bin/bash

set -e

echo "Checking database migrations..."
python -m alembic upgrade head

echo "Starting background worker..."
python -m worker.worker &
WORKER_PID=$!

echo "Starting FastAPI backend..."
python -m uvicorn backend.app.main:app \
    --host 0.0.0.0 \
    --port "${PORT:-8000}" &
API_PID=$!

cleanup() {
    echo "Stopping application services..."
    kill "$WORKER_PID" "$API_PID" 2>/dev/null || true
    wait "$WORKER_PID" "$API_PID" 2>/dev/null || true
}

trap 'cleanup; exit 0' SIGTERM SIGINT

set +e
wait -n "$WORKER_PID" "$API_PID"
EXIT_CODE=$?

cleanup
exit "$EXIT_CODE"
