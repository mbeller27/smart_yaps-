# Auth & Scalability Improvement Plan

# Goal Description
Optimize the authentication logic to support a large user base ("many accounts") and improve robustness. The current implementation works for small scale but has potential bottlenecks and edge cases.

## User Review Required
> [!NOTE]
> **Performance vs Complexity**: Implementing Token Caching improves performance significantly but adds state verification complexity (cache invalidation).

## Implementation Analysis

### Current Limitations
1.  **Token Validation Overhead**: Every API request calls `pocketbase_service.validate_token`, which triggers an HTTP request to PocketBase. This effectively doubles the load on the DB for every authenticated action.
2.  **Username Collisions**: The random suffix `uuid.hex[:6]` allows for 16 million combinations. While high, a collision (Birthday Paradox) becomes likely as users grow, and there is no retry logic to handle it.
3.  **Missing Security Features**: No Rate Limiting on Login/Register endpoints.

## Proposed Changes

### 1. Robust User Creation (Scalability)
**File**: `backend/services/pocketbase_service.py`
-   **Change**: Increase random suffix length to 12 characters (practically collision-proof) OR implement a retry loop.
-   **Why**: Ensures `create_user` never fails due to a random collision.

### 2. Token Caching (Performance)
**File**: `backend/services/pocketbase_service.py`
-   **Change**: Use `diskcache` or `functools.lru_cache` (TTL) to cache the results of `validate_token` for a short duration (e.g., 60 seconds).
-   **Why**: Reduces database hits by 90%+ for active users.

### 3. Rate Limiting (Security)
**File**: `backend/main.py`
-   **Change**: Add `slowapi` or similar middleware to limit `POST /api/auth/*` requests.
-   **Why**: Prevents brute-force attacks and bot registration spam.

## Recommendation
For the immediate request ("is logic perfect?"), I recommend implementing **Point 1 (Username Robustness)** and **Point 2 (Caching)** immediately.
