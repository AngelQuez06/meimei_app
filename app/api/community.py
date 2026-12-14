from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, Request

from app.api.deps import get_session, ok
from app.models import InviteInput, InviteResponseInput, MessageInput, PostInput, QueueInput
from app.security import Session

router = APIRouter(tags=["community"])


def _user_country(request: Request, user_id: int) -> str | None:
    profile = request.app.state.oracle.profile(user_id)
    if profile:
        return profile.get("country")
    return None


@router.get("/wallet")
def wallet(request: Request, session: Session = Depends(get_session)):
    value = request.app.state.oracle.wallet(session.user_id)
    value["movements"] = request.app.state.oracle.query(
        """SELECT tipo AS type, importe AS amount, concepto AS concept, fecha AS created_at
           FROM mov_cartera
           WHERE cve_cartera = :wallet_id
           ORDER BY fecha DESC, cve_mov DESC""",
        wallet_id=value["id"],
    )
    return ok(value)


@router.get("/games")
def games(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.games())


@router.get("/queue")
def queue(request: Request, session: Session = Depends(get_session)):
    country = _user_country(request, session.user_id)
    return ok(request.app.state.neo4j.queue(session.alias, country=country))


@router.post("/queue")
def set_queue(payload: QueueInput, request: Request, session: Session = Depends(get_session)):
    country = _user_country(request, session.user_id)
    try:
        return ok(
            request.app.state.neo4j.set_queue(
                session.alias,
                payload.active,
                payload.region,
                country=country,
                game_id=payload.game_id,
                user_id=session.user_id,
            )
        )
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.get("/players")
def players(request: Request, session: Session = Depends(get_session)):
    try:
        items = request.app.state.neo4j.players(session.alias)
        for player in items:
            social_id = player.get("id")
            if social_id is not None:
                player["id"] = int(social_id)
        return ok(items)
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar matchmaking: {exc}") from exc


@router.get("/invitations")
def invitations(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.invitations(session.alias))


@router.get("/invitations/sent")
def sent_invitations(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.sent_invitations(session.user_id))


@router.get("/friends")
def friends(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.friends(session.alias))


@router.post("/invitations")
def invite(payload: InviteInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.invite(session.user_id, payload.recipient_id, payload.active))
    except (ValueError, LookupError) as exc:
        raise HTTPException(400, str(exc)) from exc


@router.delete("/friends/{friend_id}")
def remove_friend(friend_id: int, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.remove_friend(session.user_id, friend_id))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.post("/invitations/respond")
def respond(payload: InviteResponseInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.respond_invite(session.user_id, payload.sender_id, payload.accept))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc


@router.get("/clans")
def clans(request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.clans(session.alias))
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar clanes: {exc}") from exc


@router.get("/clans/{clan_id}")
def clan_members(clan_id: int, request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.clan_members(clan_id))


@router.get("/messages")
def messages(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.messages(session.alias))


@router.post("/messages")
def send_message(payload: MessageInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.send_message(session.user_id, payload.recipient_id, payload.content))
    except (ValueError, LookupError) as exc:
        raise HTTPException(400, str(exc)) from exc


@router.get("/feed")
def feed(request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.neo4j.feed(session.alias))


@router.post("/feed/{post_id}/react")
def react_post(post_id: int, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.react_post(session.user_id, post_id))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc


@router.post("/feed")
def publish(payload: PostInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.publish(session.user_id, payload.content, game_id=payload.game_id))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc


@router.get("/progress")
def progress(request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.neo4j.progress(session.alias))
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar progreso: {exc}") from exc
