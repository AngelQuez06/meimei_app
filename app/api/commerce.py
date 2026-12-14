from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import BaseModel, Field

from app.api.deps import get_session, ok
from app.models import CartItemInput, CheckoutInput
from app.security import Session

router = APIRouter(tags=["commerce"])


class RefundRequestInput(BaseModel):
    order_id: int = Field(gt=0)
    reason: str = Field(min_length=4, max_length=100)


class WalletTopupInput(BaseModel):
    amount: float = Field(gt=0, le=50000)


@router.get("/store")
def store(request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.oracle.products(session.user_id))
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar la tienda: {exc}") from exc


@router.get("/cart")
def cart(request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.cart.cart(session.user_id))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.put("/cart/items")
def add_cart(payload: CartItemInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.cart.put_cart(session.user_id, payload.package_id, payload.quantity))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc


@router.delete("/cart/items/{package_id}")
def delete_cart(package_id: int, request: Request, session: Session = Depends(get_session)):
    return ok(request.app.state.cart.remove_cart(session.user_id, package_id))


@router.post("/checkout")
def checkout(payload: CheckoutInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.cart.checkout(session.user_id, payload.payment_method))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.post("/wallet/topup")
def topup_wallet(payload: WalletTopupInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.oracle.topup_wallet(session.user_id, payload.amount))
    except LookupError as exc:
        raise HTTPException(404, str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.get("/orders")
def orders(request: Request, session: Session = Depends(get_session)):
    try:
        return ok({
            "oracle": request.app.state.oracle.orders(session.user_id),
            "refund_requests": request.app.state.oracle.refunds(session.user_id),
        })
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar pedidos: {exc}") from exc


@router.post("/refunds")
def request_refund(payload: RefundRequestInput, request: Request, session: Session = Depends(get_session)):
    try:
        return ok(request.app.state.oracle.request_refund(session.user_id, payload.order_id, payload.reason))
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@router.get("/library")
def library(request: Request, session: Session = Depends(get_session)):
    try:
        return ok({"oracle": request.app.state.oracle.library(session.user_id), "recent": []})
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar la biblioteca: {exc}") from exc


@router.get("/inventory")
def inventory(request: Request, session: Session = Depends(get_session)):
    try:
        return ok({
            "items": request.app.state.oracle.inventory(session.user_id),
            "market": request.app.state.oracle.market(session.user_id),
        })
    except Exception as exc:
        raise HTTPException(503, f"No fue posible consultar inventario: {exc}") from exc
