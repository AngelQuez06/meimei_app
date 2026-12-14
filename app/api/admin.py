from __future__ import annotations

from fastapi import APIRouter, Cookie, Depends, HTTPException, Request, Response
from pydantic import BaseModel, Field

from app.api.deps import get_admin, ok
from app.models import AdminLogin
from app.security import Session, verify_password

router = APIRouter(prefix="/admin", tags=["admin"])


class RefundResolutionInput(BaseModel):
    status: str = Field(pattern=r"^(APROBADO|RECHAZADO)$")


class LicenseActionInput(BaseModel):
    user_id: int = Field(gt=0)
    package_id: int = Field(gt=0)
    action: str = Field(pattern=r"^(GRANT|REVOKE)$")


class PromoActionInput(BaseModel):
    package_id: int = Field(gt=0)
    discount_pct: float = Field(ge=0, le=100)


@router.post("/login")
def login(payload: AdminLogin, request: Request, response: Response, meimei_session: str | None = Cookie(default=None)):
    encoded = request.app.state.settings.admin_password_hash
    if not encoded:
        raise HTTPException(503, "Configura ADMIN_PASSWORD_HASH para habilitar administración.")
    if not verify_password(payload.password, encoded):
        raise HTTPException(401, "Credenciales administrativas inválidas.")
    request.app.state.sessions.delete(meimei_session)
    token = request.app.state.sessions.create(0, "admin", is_admin=True)
    response.set_cookie("meimei_session", token, httponly=True, samesite="strict", secure=False, max_age=request.app.state.sessions.ttl_seconds, path="/")
    return ok({"is_admin": True})


@router.get("/refunds")
def refunds(request: Request, session: Session = Depends(get_admin)):
    return ok(request.app.state.oracle.refunds())


@router.patch("/refunds/{refund_id}")
def resolve_refund(refund_id: int, payload: RefundResolutionInput, request: Request, session: Session = Depends(get_admin)):
    try:
        return ok(request.app.state.oracle.resolve_refund(refund_id, payload.status))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.get("/catalog")
def admin_catalog(request: Request, session: Session = Depends(get_admin)):
    return ok(request.app.state.oracle.admin_catalog())


@router.post("/promos")
def set_promo(payload: PromoActionInput, request: Request, session: Session = Depends(get_admin)):
    try:
        return ok(request.app.state.oracle.set_promo(payload.package_id, payload.discount_pct))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.post("/licenses")
def manage_license(payload: LicenseActionInput, request: Request, session: Session = Depends(get_admin)):
    if payload.action == "GRANT":
        return ok(request.app.state.oracle.grant_license(payload.user_id, payload.package_id))
    return ok(request.app.state.oracle.revoke_license(payload.user_id, payload.package_id))


@router.get("/users/{user_id}/licenses")
def user_licenses(user_id: int, request: Request, session: Session = Depends(get_admin)):
    return ok({"oracle": request.app.state.oracle.library(user_id), "granted": []})


@router.get("/oracle/objects")
def oracle_objects(request: Request, session: Session = Depends(get_admin)):
    return ok(request.app.state.oracle.list_objects())


@router.get("/oracle/objects/{object_name}")
def oracle_object_rows(object_name: str, request: Request, session: Session = Depends(get_admin)):
    try:
        return ok(request.app.state.oracle.browse_object(object_name))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc
