import httpx
import os
import uuid
import json
import redis
from dotenv import load_dotenv

load_dotenv()

POCKETBASE_URL = os.getenv("POCKETBASE_URL", "http://pocketbase:8090")

# Initialize Redis (Service D: Cache Layer)
# Fallback to localhost if not in docker
REDIS_HOST = os.getenv("REDIS_HOST", "redis")
try:
    cache = redis.Redis(host=REDIS_HOST, port=6379, db=0, decode_responses=True)
    cache.ping() # Test connection
    print(f"✅ Connected to Redis at {REDIS_HOST}")
except Exception as e:
    print(f"⚠️ Redis connection failed: {e}. Caching disabled.")
    cache = None

class PocketBaseService:
    async def validate_token(self, token):
        """Validates token via PocketBase auth-refresh and returns user data if valid. Cached for 60s via Redis."""
        
        # 1. Check Redis Cache
        if cache:
            try:
                import asyncio
                cached_data = await asyncio.to_thread(cache.get, f"token:{token}")
                if cached_data:
                    return json.loads(cached_data)
            except Exception as e:
                print(f"Redis Read Error: {e}")

        headers = {"Authorization": f"Bearer {token}"}
        async with httpx.AsyncClient() as client:
            try:
                response = await client.post(
                    f"{POCKETBASE_URL}/api/collections/users/auth-refresh",
                    headers=headers,
                    timeout=5.0
                )
                if response.status_code == 200:
                    data = response.json()
                    result = {
                        "valid": True, 
                        "user_id": data.get("record", {}).get("id"),
                        "username": data.get("record", {}).get("username"),
                        "email": data.get("record", {}).get("email")
                    }
                    # 2. Set Redis Cache (60 seconds TTL)
                    if cache:
                        try:
                            await asyncio.to_thread(cache.setex, f"token:{token}", 60, json.dumps(result))
                        except Exception as e:
                            print(f"Redis Write Error: {e}")
                            
                    return result
                else:
                    return {"valid": False}
            except Exception as e:
                print(f"Token Validation Error: {e}")
                return {"valid": False}

    async def login(self, identity, password):
        async with httpx.AsyncClient() as client:
            try:
                # 1. Try Configured User Login
                response = await client.post(
                    f"{POCKETBASE_URL}/api/collections/users/auth-with-password",
                    json={"identity": identity, "password": password},
                    timeout=10.0
                )
                if response.status_code == 200:
                    return response.json()
                
                # 2. Return error info for better debugging
                print(f"PB Login Failed: {response.text}")
                try:
                    error_data = response.json()
                    return {"error": True, "message": error_data.get("message", "Invalid credentials")}
                except:
                    return {"error": True, "message": "Invalid credentials"}

            except Exception as e:
                print(f"PB Connection Error: {e}")
                return {"error": True, "message": f"Connection error: {str(e)}"}

    async def create_user(self, email, password, name):
        async with httpx.AsyncClient() as client:
            # Retry loop for username collision handling (Robustness)
            max_retries = 3
            for attempt in range(max_retries):
                try:
                    # Generate unique username
                    email_prefix = email.split('@')[0]
                    # 12 chars hex = 48 bits entropy (virtually collision proof, but we retry just in case)
                    unique_suffix = uuid.uuid4().hex[:12]
                    unique_username = f"{email_prefix}_{unique_suffix}"
                    
                    # Register new user in 'users' collection
                    payload = {
                        "username": unique_username,
                        "email": email,
                        "emailVisibility": True,
                        "password": password,
                        "passwordConfirm": password,
                        "name": name
                    }
                    response = await client.post(
                        f"{POCKETBASE_URL}/api/collections/users/records",
                        json=payload,
                        timeout=10.0
                    )
                    
                    if response.status_code == 200:
                        return {"success": True, "data": response.json()}
                    
                    # Analyze error
                    error_data = response.json()
                    error_msg = error_data.get("message", "Registration failed")
                    
                    # Use safe navigation for nested data
                    if isinstance(error_data.get("data"), dict):
                        # Use dict comprehension for cleaner error extraction
                        field_errors = [
                            f"{k}: {v['message']}" 
                            for k, v in error_data["data"].items() 
                            if isinstance(v, dict) and "message" in v
                        ]
                        if field_errors:
                            error_msg = "; ".join(field_errors)

                    # If username collision (unlikely but possible), loop will retry with new UUID
                    # But if email collision, no point retrying
                    if "email" in error_msg.lower() or "email" in str(error_data.get("data", "")).lower():
                        return {"error": True, "message": "Email sudah terdaftar."}

                    print(f"Create User Failed (Attempt {attempt+1}): {response.text}")
                    if attempt == max_retries - 1:
                        return {"error": True, "message": error_msg}
                        
                except Exception as e:
                    print(f"PB Create User Error (Attempt {attempt+1}): {e}")
                    if attempt == max_retries - 1:
                        return {"error": True, "message": f"Server error: {str(e)}"}

    async def create_session(self, token: str, user_id: str, data: dict):
        """
        Saves analysis result to PocketBase 'sessions' collection.
        """
        headers = {"Authorization": f"Bearer {token}"} if token else {}
        # Ensure user_id is set in data relation
        data["user_id"] = user_id
        
        async with httpx.AsyncClient() as client:
            try:
                response = await client.post(
                    f"{POCKETBASE_URL}/api/collections/sessions/records",
                    json=data,
                    headers=headers,
                    timeout=10.0
                )
                if response.status_code == 200:
                    return response.json()
                else:
                    print(f"Save Session Failed: {response.text}")
                    return None
            except Exception as e:
                print(f"PB Save Error: {e}")
                return None

    async def get_history(self, token: str, user_id: str):
        headers = {"Authorization": f"Bearer {token}"}
        async with httpx.AsyncClient() as client:
            try:
                # Filter by user_id (though API rule handles it, explicit filter is good practice)
                filter_query = f'user_id="{user_id}"'
                response = await client.get(
                    f"{POCKETBASE_URL}/api/collections/sessions/records",
                    params={"filter": filter_query, "sort": "-created"},
                    headers=headers
                )
                if response.status_code == 200:
                    return response.json().get("items", [])
                return []
            except Exception as e:
                print(f"PB History Error: {e}")
                return []

    async def update_user(self, token: str, user_id: str, data: dict):
        """
        Update user record (profile or password).
        """
        headers = {"Authorization": f"Bearer {token}"}
        async with httpx.AsyncClient() as client:
            try:
                response = await client.patch(
                    f"{POCKETBASE_URL}/api/collections/users/records/{user_id}",
                    json=data,
                    headers=headers,
                    timeout=10.0
                )
                if response.status_code == 200:
                    return {"success": True, "data": response.json()}
                
                # Retrieve error message
                try:
                    error_data = response.json()
                    error_msg = error_data.get("message", "Update failed")
                     # Extract field errors
                    if isinstance(error_data.get("data"), dict):
                        field_errors = [
                            f"{k}: {v['message']}" 
                            for k, v in error_data["data"].items() 
                            if isinstance(v, dict) and "message" in v
                        ]
                        if field_errors:
                            error_msg = "; ".join(field_errors)
                    return {"success": False, "message": error_msg}
                except:
                    return {"success": False, "message": "Update failed"}
                    
            except Exception as e:
                print(f"PB Update Error: {e}")
                return {"success": False, "message": str(e)}

    async def create_notification(self, token: str, user_id: str, title: str, message: str, type: str = "info", metadata: dict = None):
        """
        Creates a notification for the user.
        Uses the user's own token to create the record (assumes 'create' rule allows user to create their own notifs).
        """
        headers = {"Authorization": f"Bearer {token}"}
        
        # Determine icon based on type
        icon = "🔔"
        if type == "success": icon = "✅"
        elif type == "error": icon = "⚠️"
        elif type == "warning": icon = "⚡"
        
        data = {
            "user_id": user_id,
            "title": title,
            "message": message,
            "type": type,
            "is_read": False,
            "icon": icon,
            "metadata": metadata if metadata else {}
        }
        
        async with httpx.AsyncClient() as client:
            try:
                response = await client.post(
                    f"{POCKETBASE_URL}/api/collections/notifications/records",
                    json=data,
                    headers=headers,
                    timeout=5.0
                )
                if response.status_code == 200:
                    return True
                else:
                    print(f"Failed to create notification: {response.text}")
                    return False
            except Exception as e:
                print(f"Notification Error: {e}")
                return False

pocketbase_service = PocketBaseService()
