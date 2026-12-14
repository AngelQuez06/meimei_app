from __future__ import annotations

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from app.security import hash_password


def settings() -> Settings:
    return Settings(
        app_host="127.0.0.1",
        app_port=8000,
        session_ttl_minutes=60,
        admin_password_hash=hash_password("admin-super-seguro"),
        oracle_user="user",
        oracle_password="password",
        oracle_dsn="localhost:1521/XEPDB1",
        neo4j_uri="bolt://localhost:7687",
        neo4j_user="neo4j",
        neo4j_password="password",
        neo4j_database="neo4j",
    )


class FakeOracle:
    def __init__(self):
        self.users_list = [
            {
                "id": 4,
                "alias": "mdelgado",
                "name": "Marco Delgado",
                "country": "México",
            }
        ]
        self.balance = 500.0
        self.refunds_list = []

    def health(self):
        return {
            "connected": True,
            "engine": "Oracle fake",
        }

    def countries(self):
        return [
            {
                "id": 1,
                "name": "México",
                "region": "MX",
            }
        ]

    def currencies(self):
        return [
            {
                "id": 1,
                "code": "MXN",
                "name": "Peso Mexicano",
            }
        ]

    def users(self):
        return list(self.users_list)

    def profile(self, user_id):
        for user in self.users_list:
            if user["id"] == user_id:
                return user
        return None

    def user_detail(self, user_id):
        user = self.profile(user_id)
        if not user:
            return None
        return {
            "id": user["id"],
            "alias": user["alias"],
            "name": user["name"],
            "country": user["country"],
            "email": "mdelgado@mail.com",
            "cve_pais": 1,
            "cve_persona": user_id,
            "nombre": "Marco",
            "paterno": "Delgado",
            "materno": None,
            "cve_moneda": 1,
        }

    def create_user(self, **kwargs):
        new_user = {
            "id": 51,
            "alias": kwargs["alias"],
            "email": kwargs["email"],
            "name": f"{kwargs['nombre']} {kwargs['paterno']}",
            "country": "México",
        }
        self.users_list.append(new_user)
        return new_user

    def update_user(self, user_id, **kwargs):
        u = self.profile(user_id)
        if not u:
            raise LookupError("No encontrado")
        u["alias"] = kwargs["alias"]
        u["name"] = f"{kwargs['nombre']} {kwargs['paterno']}"
        return u

    def delete_user(self, user_id):
        remaining = []
        for user in self.users_list:
            if user["id"] != user_id:
                remaining.append(user)
        self.users_list = remaining
        return {
            "deleted": True,
            "user_id": user_id,
        }

    def wallet(self, user_id):
        return {
            "id": 1,
            "balance": self.balance,
            "currency": "MXN",
            "currency_name": "Peso Mexicano",
        }

    def products(self, user_id):
        return [
            {
                "package_id": 1,
                "dlc_id": 1,
                "name": "Half-Life 3 Complete Edition",
                "dlc_name": "Episode 1",
                "game_id": 1,
                "game": "Half-Life 3",
                "description": "Sci-Fi",
                "base_price": 1200.0,
                "discount_pct": 0.0,
                "price": 1200.0,
                "currency": "MXN",
            }
        ]

    def library(self, user_id):
        return []

    def orders(self, user_id):
        return []

    def refunds(self, user_id=None):
        return self.refunds_list

    def admin_catalog(self):
        return self.products(1)

    def list_objects(self):
        return {
            "tables": ["USUARIO"],
            "views": ["V_USUARIO_BALANCE_PEDIDOS"],
        }


class FakeNeo4j:
    _driver = None

    def __init__(self):
        self.created_users = []

    def health(self):
        return {
            "connected": True,
            "engine": "Neo4j fake",
        }

    def create_user(self, **kwargs):
        self.created_users.append(kwargs)
        return {
            "id": kwargs["user_id"],
            "alias": kwargs["alias"],
        }

    def update_user(self, user_id, **kwargs):
        return {
            "id": user_id,
            "alias": kwargs["alias"],
        }

    def delete_user(self, user_id):
        return {
            "deleted": True,
            "user_id": user_id,
        }

    def profile_by_alias(self, alias):
        return {
            "id": 4,
            "alias": alias,
            "name": "Marco Delgado",
            "country": "México",
        }

    def players(self, alias):
        return [
            {
                "id": 1,
                "alias": "DanSalazar",
                "level": 6,
                "region": "MX",
                "achievements": 1,
                "compatibility": 95,
                "estimated_ping": 28,
                "friend": False,
                "invited": False,
            }
        ]

    def invite(self, user_id, recipient_id, active):
        return {
            "recipient_id": recipient_id,
            "invited": active,
        }


def test_real_api_and_user_crud() -> None:
    app = create_app(settings())
    app.state.oracle = FakeOracle()
    app.state.neo4j = FakeNeo4j()

    with TestClient(app) as client:
        assert client.get("/").status_code == 200
        health = client.get("/api/health").json()["data"]
        assert health["oracle"]["connected"] and health["neo4j"]["connected"]

        created = client.post("/api/users", json={
            "alias": "NuevoPlayer",
            "email": "nuevo@mail.com",
            "nombre": "Ana",
            "paterno": "Lopez",
            "cve_pais": 1,
            "cve_moneda": 1,
        })
        assert created.status_code == 200
        uid = created.json()["data"]["id"]
        assert client.put(f"/api/users/{uid}", json={
            "alias": "NuevoPlayer2",
            "email": "nuevo@mail.com",
            "nombre": "Ana",
            "paterno": "Lopez",
            "cve_pais": 1,
        }).status_code == 200
        assert client.delete(f"/api/users/{uid}").status_code == 200

        assert client.post("/api/session/select", json={"user_id": 4}).status_code == 200
        assert client.get("/api/store").json()["data"][0]["price"] == 1200.0
        assert client.get("/api/library").json()["data"] == {"oracle": [], "recent": []}

        players = client.get("/api/players").json()["data"]
        assert players[0]["id"] == 1
        assert client.post("/api/invitations", json={"recipient_id": 1, "active": True}).status_code == 200

        assert client.post("/api/admin/login", json={"password": "admin-super-seguro"}).status_code == 200
        assert client.get("/api/admin/catalog").status_code == 200
