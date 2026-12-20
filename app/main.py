import os
from datetime import datetime, timezone
from fastapi import FastAPI

app = FastAPI(title="Production VPS Demo Service", version="1.0.0")


@app.get("/")
async def root():
    return {
        "service": os.getenv("APP_NAME", "vps-production-deploy-kit"),
        "environment": os.getenv("APP_ENV", "production"),
        "status": "running",
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


@app.get("/health")
async def health():
    return {"status": "ok"}
