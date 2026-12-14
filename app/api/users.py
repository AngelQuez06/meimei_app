from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor

from fastapi import APIRouter, Cookie, Depends, HTTPException, Request, Response

from app.api.deps import get_session, ok
from app.models import UserCreateInput, UserSelection, UserUpdateInput
from app.security import Session

router = APIRouter(tags=["users"])
COOKIE = "meimei_session"


@router.get("/catalogs/geo")
def geo_catalogs(request: Request):
    try:
        return ok({
            "countries": request.app.state.oracle.countries(),
            "currencies": request.app.state.oracle.currencies(),
        })
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar países y monedas: {exc}") from exc


@router.get("/users")
def list_users(request: Request):
    try:
        oracle_repo = request.app.state.oracle
        neo4j_repo = request.app.state.neo4j
        if hasattr(neo4j_repo, "user_ids"):
            with ThreadPoolExecutor(max_workers=2) as executor:
                f_oracle = executor.submit(oracle_repo.users)
                f_neo4j = executor.submit(neo4j_repo.user_ids)
                oracle_users = f_oracle.result()
                valid_ids = f_neo4j.result()
            synced = []
            for user in oracle_users:
                if int(user["id"]) in valid_ids:
                    synced.append(user)
            return ok(synced)
        return ok(oracle_repo.users())
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar usuarios: {exc}") from exc


@router.get("/users/{user_id}")
def get_user(user_id: int, request: Request):
    try:
        detail = request.app.state.oracle.user_detail(user_id)
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar el usuario: {exc}") from exc
    if not detail:
        raise HTTPException(404, "Usuario no encontrado.")
    return ok(detail)


@router.post("/users")
def create_user(payload: UserCreateInput, request: Request):
    try:
        created = request.app.state.oracle.create_user(
            alias=payload.alias,
            email=payload.email,
            nombre=payload.nombre,
            paterno=payload.paterno,
            materno=payload.materno,
            cve_pais=payload.cve_pais,
            cve_moneda=payload.cve_moneda,
        )
        try:
            request.app.state.neo4j.create_user(
                user_id=created["id"],
                alias=created["alias"],
                nombre_visible=created["name"],
                pais=created["country"],
            )
        except Exception:
            request.app.state.oracle.delete_user(created["id"])
            raise
        return ok(created)
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc
    except Exception as exc:
        raise HTTPException(503, f"No fue posible crear el usuario: {exc}") from exc


@router.put("/users/{user_id}")
def update_user(user_id: int, payload: UserUpdateInput, request: Request):
    try:
        updated = request.app.state.oracle.update_user(
            user_id,
            alias=payload.alias,
            email=payload.email,
            nombre=payload.nombre,
            paterno=payload.paterno,
            materno=payload.materno,
            cve_pais=payload.cve_pais,
        )
        request.app.state.neo4j.update_user(
            user_id,
            alias=updated["alias"],
            nombre_visible=updated["name"],
            pais=updated["country"],
        )
        return ok(updated)
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc
    except Exception as exc:
        raise HTTPException(503, f"No fue posible actualizar el usuario: {exc}") from exc


@router.delete("/users/{user_id}")
def delete_user(user_id: int, request: Request, response: Response, meimei_session: str | None = Cookie(default=None)):
    try:
        # Delete from Oracle and Neo4j, and clear the session if it was the active user.
        result = request.app.state.oracle.delete_user(user_id)
        request.app.state.neo4j.delete_user(user_id)
        current = request.app.state.sessions.get(meimei_session)
        if current and current.user_id == user_id:
            request.app.state.sessions.delete(meimei_session)
            response.delete_cookie(COOKIE, path="/")
        return ok(result)
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc
    except Exception as exc:
        raise HTTPException(503, f"No fue posible eliminar el usuario: {exc}") from exc


@router.post("/session/select")
def select_user(payload: UserSelection, request: Request, response: Response, meimei_session: str | None = Cookie(default=None)):
    try:
        profile = request.app.state.oracle.profile(payload.user_id)
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar el usuario: {exc}") from exc
    if not profile:
        raise HTTPException(404, "Usuario no encontrado.")
    # Replace previous session and store token in an HttpOnly cookie.
    request.app.state.sessions.delete(meimei_session)
    token = request.app.state.sessions.create(profile["id"], profile["alias"])
    response.set_cookie(COOKIE, token, httponly=True, samesite="strict", secure=False, max_age=request.app.state.sessions.ttl_seconds, path="/")
    return ok({"id": profile["id"], "alias": profile["alias"]})


@router.delete("/session")
def logout(request: Request, response: Response, meimei_session: str | None = Cookie(default=None)):
    request.app.state.sessions.delete(meimei_session)
    response.delete_cookie(COOKIE, path="/")
    return ok({"signed_out": True})


@router.get("/session")
def session_info(session: Session = Depends(get_session)):
    return ok({"user_id": session.user_id, "alias": session.alias, "is_admin": session.is_admin})


@router.get("/profile")
def profile(request: Request, session: Session = Depends(get_session)):
    with ThreadPoolExecutor(max_workers=2) as executor:
        f_oracle = executor.submit(request.app.state.oracle.profile, session.user_id)
        f_social = executor.submit(request.app.state.neo4j.profile_by_alias, session.alias)
        oracle = f_oracle.result()
        social = f_social.result()
    if not oracle:
        raise HTTPException(404, "Perfil de usuario no encontrado.")
    return ok({
        "oracle": oracle,
        "social": social or {"id": oracle["id"], "alias": oracle["alias"], "name": oracle["name"], "country": oracle["country"]},
    })
