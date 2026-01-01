from fastapi import APIRouter, Depends, HTTPException, status, Request
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from services.pocketbase_service import pocketbase_service
from schemas import UserCreate, Token, UserUpdate, PasswordChange
from limiter import limiter

# Moving logic to limiter.py first
# See next tool calls

router = APIRouter(prefix="/api/auth", tags=["Authentication"])

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="api/auth/login")

# Dependency: Validate Token via PocketBase
async def get_current_user(token: str = Depends(oauth2_scheme)):
    # Verify token with PocketBase
    user_data = await pocketbase_service.validate_token(token)
    
    if not user_data.get("valid"):
         raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    return {
        "token": token, 
        "user_id": user_data["user_id"], 
        "username": user_data["username"]
    } 

@router.post("/login", response_model=Token)
@limiter.limit("5/minute")
async def login(request: Request, form_data: OAuth2PasswordRequestForm = Depends()):
    # 1. Logic in Python: Call PocketBase
    pb_response = await pocketbase_service.login(form_data.username, form_data.password)
    
    # Check for error response
    if not pb_response or pb_response.get("error"):
        error_msg = pb_response.get("message", "Invalid credentials") if pb_response else "Invalid credentials"
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=error_msg,
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    # 2. Logic: Extract Token
    token = pb_response.get("token")
    record = pb_response.get("record")
    
    return {"access_token": token, "token_type": "bearer", "record": record}

# 3. Logic: Register Route (Proxy to PB)
@router.post("/register")
@limiter.limit("5/minute")
async def register(request: Request, user: UserCreate):
    # Call PB Service to create user
    print(f"Registering User: {user.email}")
    
    # Validate password length (PocketBase requires minimum 8 characters)
    if len(user.password) < 8:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must be at least 8 characters long",
        )
    
    result = await pocketbase_service.create_user(user.email, user.password, user.username)
    
    # Check for error response
    if not result or result.get("error"):
        error_msg = result.get("message", "Registration failed") if result else "Registration failed"
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=error_msg,
        )
    
    return {"message": "User created successfully"}
    return {"message": "User created successfully"}

@router.put("/profile")
async def update_profile(
    data: UserUpdate,
    current_user: dict = Depends(get_current_user)
):
    token = current_user["token"]
    user_id = current_user["user_id"]
    
    update_data = {}
    if data.name:
        update_data["name"] = data.name
    if data.email:
        update_data["email"] = data.email
    
    if not update_data:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No data to update"
        )

    result = await pocketbase_service.update_user(token, user_id, update_data)
    
    if not result.get("success"):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result.get("message", "Update failed")
        )
        
    return {"message": "Profile updated successfully", "data": result.get("data")}

@router.put("/password")
async def change_password(
    data: PasswordChange,
    current_user: dict = Depends(get_current_user)
):
    token = current_user["token"]
    user_id = current_user["user_id"]
    
    if data.new_password != data.new_password_confirm:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="New passwords do not match"
        )
        
    if len(data.new_password) < 8:
         raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must be at least 8 characters"
        )
        
    update_data = {
        "oldPassword": data.old_password,
        "password": data.new_password,
        "passwordConfirm": data.new_password_confirm
    }
    
    result = await pocketbase_service.update_user(token, user_id, update_data)
    
    if not result.get("success"):
         raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result.get("message", "Password update failed")
        )
        
    return {"message": "Password updated successfully"}
