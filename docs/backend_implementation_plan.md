# Implementation Plan - Mode 2 Backend Infrastructure

# Goal Description
Enhance the backend infrastructure to support the "Pace Master" feature by introducing a caching layer (Service D) as defined in the SDD. This improves performance for high-frequency token validation and prepares the system for real-time analysis.

## User Review Required
> [!IMPORTANT]
> **Docker Rebuild**: This change adds a new `redis` container. You **MUST** rebuild your Docker stack (`docker-compose up -d --build` or using `start_backend.bat`) for changes to take effect.

## Proposed Changes

### Backend Infrastructure
#### [MODIFY] [docker-compose.yml](file:///d:/smart_yaps/docker-compose.yml)
- [x] Add `redis` service (Image: `redis:alpine`).
- [x] Map port `6379`.
- [x] Create `redis_data` volume for persistence.

### Backend Application
#### [MODIFY] [requirements.txt](file:///d:/smart_yaps/backend/requirements.txt)
- [x] Add `redis` python client.

#### [MODIFY] [pocketbase_service.py](file:///d:/smart_yaps/backend/services/pocketbase_service.py)
- [x] **New**: Initialize Redis connection.
- [x] **Modify**: `validate_token` now checks Redis before hitting PocketBase.
- [x] **Modify**: `validate_token` writes successful validations to Redis (TTL 60s).
- [x] **Fallback**: If Redis is unavailable, gracefully fall back to direct PocketBase API calls.

## Verification Plan

### Manual Verification
1.  **Container Check**:
    - Run `docker ps`. Verify `psc_redis` is Up.
2.  **Log Check**:
    - Run `docker logs psc_backend`. Look for `✅ Connected to Redis`.
3.  **App Test**:
    - Use Mode 2.
    - Check if "Pace Master" feels responsive.
    - Verify logs show fewer repetitive calls to PocketBase auth-refresh.
