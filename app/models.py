from __future__ import annotations

from pydantic import BaseModel, Field, field_validator


class UserSelection(BaseModel):
    user_id: int = Field(gt=0)


class UserCreateInput(BaseModel):
    alias: str = Field(min_length=2, max_length=40)
    email: str = Field(min_length=5, max_length=120)
    nombre: str = Field(min_length=1, max_length=50)
    paterno: str = Field(min_length=1, max_length=50)
    materno: str | None = Field(default=None, max_length=50)
    cve_pais: int = Field(gt=0)
    cve_moneda: int = Field(gt=0)

    @field_validator("alias", "email", "nombre", "paterno")
    @classmethod
    def clean_required(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("El campo no puede estar vacío.")
        return cleaned

    @field_validator("materno")
    @classmethod
    def clean_optional(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if cleaned:
            return cleaned
        return None


class UserUpdateInput(BaseModel):
    alias: str = Field(min_length=2, max_length=40)
    email: str = Field(min_length=5, max_length=120)
    nombre: str = Field(min_length=1, max_length=50)
    paterno: str = Field(min_length=1, max_length=50)
    materno: str | None = Field(default=None, max_length=50)
    cve_pais: int = Field(gt=0)

    @field_validator("alias", "email", "nombre", "paterno")
    @classmethod
    def clean_required(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("El campo no puede estar vacío.")
        return cleaned

    @field_validator("materno")
    @classmethod
    def clean_optional(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if cleaned:
            return cleaned
        return None


class AdminLogin(BaseModel):
    password: str = Field(min_length=1, max_length=512)


class CartItemInput(BaseModel):
    package_id: int = Field(gt=0)
    quantity: int = Field(default=1, ge=1, le=1)


class CheckoutInput(BaseModel):
    payment_method: str = Field(pattern=r"^(card|wallet|simulated_card|simulated_wallet)$")


class QueueInput(BaseModel):
    active: bool
    region: str | None = Field(default=None, min_length=2, max_length=12)
    game_id: int | None = Field(default=None, gt=0)


class InviteInput(BaseModel):
    recipient_id: int = Field(gt=0)
    active: bool = True


class InviteResponseInput(BaseModel):
    sender_id: int = Field(gt=0)
    accept: bool


class MessageInput(BaseModel):
    recipient_id: int = Field(gt=0)
    content: str = Field(min_length=1, max_length=250)

    @field_validator("content")
    @classmethod
    def clean_content(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("El mensaje no puede estar vacío.")
        return value


class PostInput(BaseModel):
    content: str = Field(min_length=1, max_length=500)
    game_id: int | None = Field(default=None, gt=0)

    @field_validator("content")
    @classmethod
    def clean_content(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("La publicación no puede estar vacía.")
        return value
