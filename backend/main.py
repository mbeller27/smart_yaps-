from fastapi import FastAPI, Depends, HTTPException, Security, Request
from fastapi.security import APIKeyHeader
from fastapi.middleware.cors import CORSMiddleware
from routers import mode1, mode2, history, auth, notifications  # Add notifications
import os
from dotenv import load_dotenv
from database import engine, Base
import setup_pocketbase
import asyncio
import httpx

# Load params from .env
load_dotenv()

# Ollama settings for keep-warm
OLLAMA_HOST = os.getenv("OLLAMA_HOST", "http://host.docker.internal:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "mistral:7b-instruct")

# ... API Key logic ...
API_KEY_NAME = "X-API-Key"
API_KEY = os.getenv("API_KEY", "psc_local_key_123")
api_key_header = APIKeyHeader(name=API_KEY_NAME, auto_error=False)

async def get_api_key(api_key_header: str = Security(api_key_header)):
    if api_key_header == API_KEY:
        return api_key_header
    return api_key_header

from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from limiter import limiter

# Rate Limiting Setup (Security)
app = FastAPI(title="SmartYaps API - 2 Mode System")
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

async def keep_ollama_warm():
    """Background task to keep Ollama model in memory (prevent cold start)"""
    while True:
        try:
            await asyncio.sleep(240)  # Wait 4 minutes
            async with httpx.AsyncClient(timeout=30) as client:
                response = await client.post(
                    f"{OLLAMA_HOST}/api/generate",
                    json={"model": OLLAMA_MODEL, "prompt": "ping", "stream": False}
                )
                if response.status_code == 200:
                    print("🔥 Ollama keep-warm: Model is hot!")
                else:
                    print(f"⚠️ Ollama keep-warm failed: {response.status_code}")
        except Exception as e:
            print(f"⚠️ Ollama keep-warm error: {e}")

@app.on_event("startup")
async def startup():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    # Run PocketBase setup in background
    asyncio.create_task(setup_pocketbase.setup_pocketbase())
    # Keep Ollama model warm to prevent cold start
    asyncio.create_task(keep_ollama_warm())
    print("🚀 Ollama keep-warm task started (pings every 4 min)")


# CORS - Allow all for LAN environment as per utama.txt
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register Routers - 2 Mode System
app.include_router(mode1.router)        # Mode 1: Filler Word & Content
app.include_router(mode2.router)        # Mode 2: Face & Voice Holistic  
app.include_router(history.router)
app.include_router(auth.router)
app.include_router(notifications.router)  # Notifications

@app.get("/health")
async def health_check():
    """Health check endpoint for auto-discovery."""
    return {"status": "ok", "service": "SmartYaps Backend", "modes": 2}

@app.get("/")
@limiter.limit("5/minute")
async def root(request: Request): # Request obj required for limiter
    return {"message": "Welcome to SmartYaps API - 2 Mode System"}

if __name__ == "__main__":
    import uvicorn
    host = os.getenv("BACKEND_HOST", "0.0.0.0")
    port = int(os.getenv("BACKEND_PORT", "8000"))
    uvicorn.run(app, host=host, port=port)
