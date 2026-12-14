from __future__ import annotations

from fastapi import APIRouter

from app.api import admin, commerce, community, system, users

api_router = APIRouter(prefix="/api")
for router in (system.router, users.router, commerce.router, community.router, admin.router):
    api_router.include_router(router)

