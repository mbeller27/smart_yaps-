import httpx
import os
import asyncio
import time

# Config
POCKETBASE_URL = os.getenv("POCKETBASE_URL", "http://localhost:8090") # Uses localhost for running script from host
# Allow internal docker networking if running inside container
if os.getenv("POCKETBASE_HOST"):
     POCKETBASE_URL = f"http://{os.getenv('POCKETBASE_HOST')}:8090"

ADMIN_EMAIL = os.getenv("POCKETBASE_ADMIN_EMAIL", "admin@smartyaps.com")
ADMIN_PASS = os.getenv("POCKETBASE_ADMIN_PASSWORD", "admin123456")

async def setup_pocketbase():
    print(f"[{time.strftime('%X')}] Starting PocketBase Setup...")
    print(f"Target: {POCKETBASE_URL}")

    async with httpx.AsyncClient(timeout=10.0) as client:
        # Retry loop for connection (wait for PB to start)
        connected = False
        for i in range(12): # Try for 60 seconds (12 * 5s)
            try:
                resp = await client.get(f"{POCKETBASE_URL}/api/health")
                if resp.status_code == 200:
                    connected = True
                    print("PocketBase is online.")
                    break
            except Exception:
                pass
            print(f"Waiting for PocketBase... ({i+1}/12)")
            await asyncio.sleep(5)
        
        if not connected:
            print("❌ Failed to connect to PocketBase after 60 seconds. Aborting setup.")
            return

        # 1. Authenticate as Admin (or Create if new)
        token = ""
        try:
            # Try login first
            auth_resp = await client.post(
                f"{POCKETBASE_URL}/api/admins/auth-with-password",
                json={"identity": ADMIN_EMAIL, "password": ADMIN_PASS}
            )
            
            if auth_resp.status_code == 200:
                print("✅ Admin Login Success.")
                token = auth_resp.json()["token"]
            else:
                print("⚠️ Admin Login Failed. Attempting to create admin...")
                # Attempt to create admin (Only works if this is the FIRST admin)
                create_resp = await client.post(
                    f"{POCKETBASE_URL}/api/admins",
                    json={
                        "email": ADMIN_EMAIL,
                        "password": ADMIN_PASS,
                        "passwordConfirm": ADMIN_PASS
                    }
                )
                if create_resp.status_code == 200:
                    print("✅ Admin Created Successfully.")
                    # Login again to get token
                    auth_resp = await client.post(
                        f"{POCKETBASE_URL}/api/admins/auth-with-password",
                        json={"identity": ADMIN_EMAIL, "password": ADMIN_PASS}
                    )
                    if auth_resp.status_code == 200:
                         token = auth_resp.json()["token"]
                else:
                    print(f"❌ Failed to create admin: {create_resp.text}")
                    return

        except Exception as e:
            print(f"❌ Auth Error: {e}")
            return
            
        if not token:
            print("❌ No Auth Token. Cannot proceed.")
            return

        headers = {"Authorization": token}

        # 2. Define Sessions Collection Schema
        collection_data = {
            "name": "sessions",
            "type": "base",
            "schema": [
                {"name": "mode", "type": "text", "required": True},
                {"name": "transcript", "type": "text"},
                {"name": "feedback", "type": "text"},
                {"name": "stats", "type": "json"}, # Stores vector stats
                {"name": "duration_seconds", "type": "number"},
                {"name": "overall_score", "type": "number"},
                {"name": "user_id", "type": "relation", "required": True, "options": {
                    "collectionId": "_pb_users_auth_",
                    "cascadeDelete": False,
                    "maxSelect": 1,
                    "displayFields": []
                }}
            ],
            "listRule": "@request.auth.id != '' && user_id = @request.auth.id", # Only own sessions
            "viewRule": "@request.auth.id != '' && user_id = @request.auth.id",
            "createRule": "@request.auth.id != ''",
            "updateRule": "@request.auth.id != '' && user_id = @request.auth.id",
            "deleteRule": "@request.auth.id != '' && user_id = @request.auth.id",
        }

        # 3. Check if exists
        try:
            # LIST collections to check
            list_resp = await client.get(f"{POCKETBASE_URL}/api/collections/sessions", headers=headers)
            if list_resp.status_code == 200:
                print("ℹ️ Collection 'sessions' already exists. Updating rules...")
                # Get ID
                coll_id = list_resp.json()["id"]
                await client.patch(f"{POCKETBASE_URL}/api/collections/{coll_id}", json=collection_data, headers=headers)
            else:
                print("creating 'sessions' collection...")
                create_resp = await client.post(f"{POCKETBASE_URL}/api/collections", json=collection_data, headers=headers)
                if create_resp.status_code == 200:
                    print("✅ Collection created successfully!")
                else:
                    print(f"❌ Failed to create: {create_resp.text}")

        except Exception as e:
            print(f"❌ Error checking/creating collection: {e}")

if __name__ == "__main__":
    asyncio.run(setup_pocketbase())
