import unittest
from copy import deepcopy
from decimal import Decimal
from unittest.mock import Mock

from app.repositories.cart import ShoppingCart
from app.repositories.neo4j import Neo4jRepository
from app.repositories.purchases import Purchases


class FakeConnection:
    def __init__(self, db, fail=None):
        self.db = db
        self.data = deepcopy(db)
        self.fail = fail
        self.committed = False
        self.rolled = False
        self.seq = {}
        self.result = []
        self.sql = []

    def cursor(self):
        return self

    def __enter__(self):
        return self

    def __exit__(self, *args):
        pass

    def close(self):
        pass

    def commit(self):
        self.db.clear()
        self.db.update(deepcopy(self.data))
        self.committed = True

    def rollback(self):
        self.rolled = True

    def fetchone(self):
        return self.result[0]

    def fetchall(self):
        return self.result

    def execute(self, sql, **params):
        self.sql.append(sql)
        if self.fail and self.fail in sql:
            raise RuntimeError("injected failure")
        if sql.startswith("SELECT cve_cartera"):
            self.result = [(1, self.data["balance"], 3)]
        elif sql.startswith("SELECT codigo"):
            self.result = [("USD",)]
        elif sql.startswith("SELECT COUNT"):
            is_owned = (params["user_id"], params["pid"]) in self.data["owned"]
            self.result = [(int(is_owned),)]
        elif "MAX(" in sql:
            self.result = [(30,)]
        elif ".NEXTVAL" in sql:
            self.seq[sql] = self.seq.get(sql, 0) + 1
            self.result = [(self.seq[sql],)]
        elif sql.startswith("UPDATE cartera"):
            self.data["balance"] -= params["amount"]
        elif sql.startswith("INSERT INTO "):
            table = sql.split("INSERT INTO ")[1].split("(")[0]
            self.data["writes"].append((table, params))
            if table == "licencia":
                self.data["owned"].add((params["user_id"], params["pid"]))
        else:
            raise AssertionError(sql)


class FakePurchaseRepo(Purchases):
    def __init__(self, db, price=40, currency="USD", fail=None):
        self.db = db
        self.price = price
        self.currency = currency
        self.fail = fail
        self.con = None

    def connect(self):
        self.con = FakeConnection(self.db, self.fail)
        return self.con

    def products(self, uid, _connection=None):
        return [
            {
                "package_id": 2,
                "name": "Juego",
                "game": "Juego",
                "base_price": self.price,
                "discount_pct": 0,
                "price": self.price,
                "currency": self.currency,
            }
        ]

    def wallet(self, uid):
        return {
            "balance": float(self.db["balance"]),
            "currency": self.currency,
        }


class PersistenceTests(unittest.TestCase):
    def setUp(self):
        self.db = {
            "balance": Decimal(100),
            "owned": set(),
            "writes": [],
        }

    def buy(self, repo, method="wallet", quantity=1):
        items = [{"package_id": 2, "quantity": quantity}]
        return repo.checkout(50, items, method)

    def written_tables(self):
        tables = set()
        for table, _params in self.db["writes"]:
            tables.add(table)
        return tables

    def test_purchase_survives_repository_recreation(self):
        repo = FakePurchaseRepo(self.db)
        result = self.buy(repo)
        self.assertEqual(result["wallet_balance"], 60)
        self.assertEqual(FakePurchaseRepo(self.db).wallet(50)["balance"], 60)
        self.assertEqual(
            self.written_tables(),
            {"pedido", "det_pedido", "pago", "licencia", "mov_cartera"},
        )
        self.assertIn((50, 2), self.db["owned"])

        has_for_update = False
        for query in repo.con.sql:
            if "FOR UPDATE" in query:
                has_for_update = True
                break
        self.assertTrue(has_for_update)

        for _table, params in self.db["writes"]:
            for key in ("oid", "did", "lid", "payid", "movid"):
                if key in params:
                    self.assertGreater(params[key], 30)

    def test_duplicate_does_not_charge_twice(self):
        self.buy(FakePurchaseRepo(self.db))
        with self.assertRaises(ValueError):
            self.buy(FakePurchaseRepo(self.db))
        self.assertEqual(self.db["balance"], 60)

    def test_late_failure_rolls_back_all_writes(self):
        repo = FakePurchaseRepo(self.db, fail="INSERT INTO mov_cartera")
        with self.assertRaises(RuntimeError):
            self.buy(repo)
        self.assertTrue(repo.con.rolled)
        self.assertEqual(self.db["balance"], 100)
        self.assertEqual(self.db["writes"], [])
        self.assertEqual(self.db["owned"], set())

    def test_insufficient_balance(self):
        with self.assertRaises(ValueError):
            self.buy(FakePurchaseRepo(self.db, price=101))
        self.assertEqual(self.db["writes"], [])

    def test_wrong_currency(self):
        with self.assertRaises(ValueError):
            self.buy(FakePurchaseRepo(self.db, currency="EUR"))
        self.assertEqual(self.db["balance"], 100)

    def test_free_product_no_zero_payment(self):
        self.buy(FakePurchaseRepo(self.db, price=0))
        self.assertEqual(
            self.written_tables(),
            {"pedido", "det_pedido", "licencia"},
        )

    def test_card_does_not_debit_wallet(self):
        self.buy(FakePurchaseRepo(self.db), "card")
        self.assertEqual(self.db["balance"], 100)
        self.assertNotIn("mov_cartera", self.written_tables())

    def test_quantity_rejected(self):
        with self.assertRaises(ValueError):
            self.buy(FakePurchaseRepo(self.db), quantity=2)

    def test_cart_retained_on_failed_purchase(self):
        cart = ShoppingCart(FakePurchaseRepo(self.db, price=101))
        cart.put_cart(50, 2, 1)
        with self.assertRaises(ValueError):
            cart.checkout(50, "wallet")
        self.assertEqual(len(cart.cart(50)["items"]), 1)

    def test_cart_cleared_after_commit(self):
        cart = ShoppingCart(FakePurchaseRepo(self.db))
        cart.put_cart(50, 2, 1)
        cart.checkout(50, "wallet")
        self.assertEqual(cart.cart(50)["items"], [])

    def test_regional_prices_not_shared(self):
        repo = FakePurchaseRepo(self.db)

        def regional_products(uid):
            if uid == 1:
                price = 40
                currency = "USD"
            else:
                price = 800
                currency = "MXN"
            return [
                {
                    "package_id": 2,
                    "name": "Game",
                    "game": "Game",
                    "price": price,
                    "currency": currency,
                }
            ]

        repo.products = regional_products
        cart = ShoppingCart(repo)
        cart.put_cart(1, 2, 1)
        cart.put_cart(2, 2, 1)
        self.assertEqual(cart.cart(1)["total"], 40)
        self.assertEqual(cart.cart(2)["total"], 800)

    def test_neo4j_consumes_commit(self):
        repo = Neo4jRepository(Mock(neo4j_database="neo4j"))
        session = Mock()
        session.__enter__ = Mock(return_value=session)
        session.__exit__ = Mock(return_value=False)

        result = Mock()
        result.__iter__ = Mock(return_value=iter([]))

        session.run.return_value = result
        repo._driver = Mock()
        repo._driver.session.return_value = session

        repo.query("RETURN 1")
        result.consume.assert_called_once()

        result.consume.side_effect = RuntimeError("commit failed")
        with self.assertRaises(RuntimeError):
            repo.query("RETURN 1")


if __name__ == "__main__":
    unittest.main()
