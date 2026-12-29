import logging
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
from instagrapi import Client
from app.core.exceptions import LinkLensException

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/instagram", tags=["Instagram Search"])

# Global client - you should ideally instantiate this with a background worker or a specific connection pool
# and handle rate limiting carefully.
cl = Client()

class InstagramLoginRequest(BaseModel):
    username: str
    password: str

@router.post("/login")
async def login_instagram(req: InstagramLoginRequest):
    """
    Login to the dummy Instagram account. This creates a session for the client.
    """
    try:
        # Warning: login blocks for a bit. Consider running in a thread pool for production.
        result = cl.login(req.username, req.password)
        if result:
            return {"status": "success", "message": f"Logged in as {req.username}"}
        else:
            raise HTTPException(status_code=401, detail="Login failed")
    except Exception as e:
        logger.error(f"Instagrapi login error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/search/users")
async def search_users(query: str, count: int = 10):
    """
    Search Instagram users by query string.
    Note: You must be logged in first by calling /login!
    """
    try:
        users = cl.search_users(query)
        # return up to 'count' users and extract public dict info
        return {"users": [u.dict() for u in users[:count]]}
    except Exception as e:
        logger.error(f"Instagrapi search_users error: {e}")
        raise HTTPException(status_code=500, detail="Failed to search users. Are you logged in?")

@router.get("/search/hashtags")
async def search_hashtags(query: str):
    """
    Search hashtags on Instagram.
    """
    try:
        hashtags = cl.hashtag_search(query)
        return {"hashtags": [h.dict() for h in hashtags]}
    except Exception as e:
        logger.error(f"Instagrapi hashtag_search error: {e}")
        raise HTTPException(status_code=500, detail="Failed to search hashtags. Are you logged in?")
