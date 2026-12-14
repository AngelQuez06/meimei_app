from __future__ import annotations

from fastapi import Cookie, Depends, HTTPException, Request, status

from app.security import Session


def ok(data=None):
    return {
               "ok": True, 
               "data": data
            }


def get_session(request: Request, meimei_session: str | None = Cookie(default=None)) -> Session:
    session = request.app.state.sessions.get(meimei_session)
    if not session:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Selecciona un usuario para continuar.")
    return session


def get_admin(session: Session = Depends(get_session)) -> Session:
    if not session.is_admin:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Se requiere una sesión administrativa.")
    return session

