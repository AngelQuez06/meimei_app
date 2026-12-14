from __future__ import annotations

from decimal import Decimal
import threading

from app.config import Settings
from app.repositories.purchases import Purchases, next_seq_id


class OracleRepository(Purchases):
    def __init__(self, settings: Settings):
        self.settings = settings
        self._pool = None
        self._pool_lock = threading.Lock()

    def _get_pool(self):
        if self._pool is None:
            with self._pool_lock:
                if self._pool is None:
                    if not all((self.settings.oracle_user, self.settings.oracle_password, self.settings.oracle_dsn)):
                        raise RuntimeError("Falta configurar ORACLE_USER, ORACLE_PASSWORD u ORACLE_DSN.")
                    import oracledb
                    # Reuse Oracle sessions across requests to avoid reconnect overhead.
                    self._pool = oracledb.create_pool(
                        user=self.settings.oracle_user,
                        password=self.settings.oracle_password,
                        dsn=self.settings.oracle_dsn,
                        min=2,
                        max=8,
                        increment=1,
                    )
        return self._pool

    def connect(self):
        return self._get_pool().acquire()

    def query(self, sql: str, _connection=None, **params) -> list[dict]:
        connection = _connection or self.connect()
        try:
            with connection.cursor() as cursor:
                cursor.execute(sql, params)
                keys = []
                for item in cursor.description:
                    keys.append(item[0].lower())
                rows = []
                for raw_row in cursor.fetchall():
                    rows.append(dict(zip(keys, raw_row)))
                for row in rows:
                    # Normalize Decimal and dates for direct JSON serialization.
                    for key, value in tuple(row.items()):
                        if isinstance(value, Decimal):
                            row[key] = float(value)
                        elif hasattr(value, "isoformat"):
                            row[key] = value.isoformat(sep=" ", timespec="seconds")
                return rows
        finally:
            if _connection is None:
                connection.close()

    def health(self) -> dict:
        return {"connected": self.query("SELECT 1 AS ok FROM dual")[0]["ok"] == 1, "engine": "Oracle"}

    def countries(self) -> list[dict]:
        return self.query("SELECT cve_pais AS id, nombre AS name, region_global AS region FROM pais ORDER BY nombre")

    def currencies(self) -> list[dict]:
        return self.query("SELECT cve_moneda AS id, codigo AS code, nombre AS name FROM moneda ORDER BY codigo")

    def users(self) -> list[dict]:
        return self.query(
            """SELECT u.cve_usuario AS id,
                      u.alias,
                      p.nombre || ' ' || p.paterno AS name,
                      pa.nombre AS country
               FROM usuario u
               JOIN persona p ON p.cve_persona = u.cve_persona
               JOIN pais pa ON pa.cve_pais = u.cve_pais
               ORDER BY u.alias"""
        )

    def profile(self, user_id: int) -> dict | None:
        rows = self.query(
            """SELECT u.cve_usuario AS id,
                      u.alias,
                      p.nombre || ' ' || p.paterno AS name,
                      pa.nombre AS country
               FROM usuario u
               JOIN persona p ON p.cve_persona = u.cve_persona
               JOIN pais pa ON pa.cve_pais = u.cve_pais
               WHERE u.cve_usuario = :user_id""",
            user_id=user_id,
        )
        if rows:
            return rows[0]
        return None

    def user_detail(self, user_id: int) -> dict | None:
        rows = self.query(
            """SELECT u.cve_usuario AS id,
                      u.alias,
                      u.email,
                      u.cve_pais,
                      pa.nombre AS country,
                      p.cve_persona,
                      p.nombre,
                      p.paterno,
                      p.materno,
                      c.cve_moneda
               FROM usuario u
               JOIN persona p ON p.cve_persona = u.cve_persona
               JOIN pais pa ON pa.cve_pais = u.cve_pais
               LEFT JOIN cartera c ON c.cve_usuario = u.cve_usuario
               WHERE u.cve_usuario = :user_id""",
            user_id=user_id,
        )
        if rows:
            return rows[0]
        return None

    def create_user(
        self,
        *,
        alias: str,
        email: str,
        nombre: str,
        paterno: str,
        materno: str | None,
        cve_pais: int,
        cve_moneda: int,
    ) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute(
                    "SELECT COUNT(*) FROM usuario WHERE LOWER(alias) = LOWER(:alias) OR LOWER(email) = LOWER(:email)",
                    alias=alias,
                    email=email,
                )
                if cur.fetchone()[0]:
                    raise ValueError("Ya existe un usuario con ese alias o correo electrónico.")

                cur.execute("SELECT nombre FROM pais WHERE cve_pais = :cve_pais", cve_pais=cve_pais)
                pais_row = cur.fetchone()
                if not pais_row:
                    raise ValueError("País no válido.")
                country_name = pais_row[0]

                cur.execute("SELECT COUNT(*) FROM moneda WHERE cve_moneda = :cve_moneda", cve_moneda=cve_moneda)
                if not cur.fetchone()[0]:
                    raise ValueError("Moneda no válida.")

                # Create persona, user, and wallet in a single transaction.
                persona_id = next_seq_id(cur, "persona", "cve_persona", "persona_seq")
                cur.execute(
                    "INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (:pid, :nombre, :paterno, :materno)",
                    pid=persona_id,
                    nombre=nombre,
                    paterno=paterno,
                    materno=materno,
                )

                user_id = next_seq_id(cur, "usuario", "cve_usuario", "usuario_seq")
                cur.execute(
                    """INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais)
                       VALUES (:user_id, :alias, :email, SYSDATE, :pid, :cve_pais)""",
                    user_id=user_id,
                    alias=alias,
                    email=email,
                    pid=persona_id,
                    cve_pais=cve_pais,
                )

                wallet_id = next_seq_id(cur, "cartera", "cve_cartera", "cartera_seq")
                cur.execute(
                    "INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (:wid, 0, :user_id, :mid)",
                    wid=wallet_id,
                    user_id=user_id,
                    mid=cve_moneda,
                )
                con.commit()
                return {
                    "id": user_id,
                    "alias": alias,
                    "email": email,
                    "name": f"{nombre} {paterno}",
                    "country": country_name,
                }
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def update_user(
        self,
        user_id: int,
        *,
        alias: str,
        email: str,
        nombre: str,
        paterno: str,
        materno: str | None,
        cve_pais: int,
    ) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute("SELECT cve_persona FROM usuario WHERE cve_usuario = :user_id", user_id=user_id)
                row = cur.fetchone()
                if not row:
                    raise LookupError("Usuario no encontrado.")
                persona_id = int(row[0])

                cur.execute(
                    """SELECT COUNT(*) FROM usuario
                       WHERE (LOWER(alias) = LOWER(:alias) OR LOWER(email) = LOWER(:email))
                         AND cve_usuario <> :user_id""",
                    alias=alias,
                    email=email,
                    user_id=user_id,
                )
                if cur.fetchone()[0]:
                    raise ValueError("Otro usuario ya usa ese alias o correo electrónico.")

                cur.execute("SELECT nombre FROM pais WHERE cve_pais = :cve_pais", cve_pais=cve_pais)
                pais_row = cur.fetchone()
                if not pais_row:
                    raise ValueError("País no válido.")
                country_name = pais_row[0]

                cur.execute(
                    "UPDATE persona SET nombre = :nombre, paterno = :paterno, materno = :materno WHERE cve_persona = :pid",
                    nombre=nombre,
                    paterno=paterno,
                    materno=materno,
                    pid=persona_id,
                )
                cur.execute(
                    "UPDATE usuario SET alias = :alias, email = :email, cve_pais = :cve_pais WHERE cve_usuario = :user_id",
                    alias=alias,
                    email=email,
                    cve_pais=cve_pais,
                    user_id=user_id,
                )
                con.commit()
                return {
                    "id": user_id,
                    "alias": alias,
                    "email": email,
                    "name": f"{nombre} {paterno}",
                    "country": country_name,
                }
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def delete_user(self, user_id: int) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute("SELECT cve_persona FROM usuario WHERE cve_usuario = :user_id", user_id=user_id)
                row = cur.fetchone()
                if not row:
                    raise LookupError("Usuario no encontrado.")
                persona_id = int(row[0])

                checks = (
                    ("pedido", "cve_usuario = :user_id"),
                    ("licencia", "cve_usuario = :user_id"),
                    ("inventario", "cve_usuario = :user_id"),
                    ("anuncio", "cve_usuario = :user_id"),
                    ("intercambio", "cve_emisor = :user_id OR cve_receptor = :user_id"),
                    ("venta", "cve_usuario = :user_id"),
                )
                for table, cond in checks:
                    cur.execute(f"SELECT COUNT(*) FROM {table} WHERE {cond}", user_id=user_id)
                    if cur.fetchone()[0] > 0:
                        raise ValueError(
                            f"No se puede eliminar el usuario porque tiene registros en {table}."
                        )

                cur.execute("SELECT cve_cartera, saldo FROM cartera WHERE cve_usuario = :user_id", user_id=user_id)
                wallet_row = cur.fetchone()
                if wallet_row:
                    wid, saldo = int(wallet_row[0]), float(wallet_row[1])
                    if saldo > 0:
                        raise ValueError("No se puede eliminar un usuario con saldo positivo en cartera.")
                    cur.execute("SELECT COUNT(*) FROM mov_cartera WHERE cve_cartera = :wid", wid=wid)
                    if cur.fetchone()[0] > 0:
                        raise ValueError("No se puede eliminar el usuario porque tiene movimientos en cartera.")
                    cur.execute("DELETE FROM cartera WHERE cve_cartera = :wid", wid=wid)

                cur.execute("DELETE FROM usuario WHERE cve_usuario = :user_id", user_id=user_id)

                cur.execute("SELECT COUNT(*) FROM empleado WHERE cve_persona = :pid", pid=persona_id)
                if cur.fetchone()[0] == 0:
                    cur.execute("DELETE FROM persona WHERE cve_persona = :pid", pid=persona_id)

                con.commit()
                return {"deleted": True, "user_id": user_id}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def wallet(self, user_id: int) -> dict:
        rows = self.query(
            """SELECT c.cve_cartera AS id, c.saldo AS balance, m.codigo AS currency, m.nombre AS currency_name
               FROM cartera c
               JOIN moneda m ON m.cve_moneda = c.cve_moneda
               WHERE c.cve_usuario = :user_id""",
            user_id=user_id,
        )
        if rows:
            return rows[0]
        return {"id": 0, "balance": 0.0, "currency": "MXN", "currency_name": "Peso Mexicano"}

    def topup_wallet(self, user_id: int, amount: float) -> dict:
        if amount <= 0:
            raise ValueError("El monto de recarga debe ser mayor a cero.")
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute(
                    "SELECT cve_cartera, saldo FROM cartera WHERE cve_usuario = :user_id FOR UPDATE",
                    user_id=user_id,
                )
                row = cur.fetchone()
                if not row:
                    raise LookupError("Cartera no encontrada para el usuario.")
                wid, balance = int(row[0]), Decimal(str(row[1]))
                inc = Decimal(str(round(amount, 2)))
                cur.execute("UPDATE cartera SET saldo = saldo + :inc WHERE cve_cartera = :wid", inc=inc, wid=wid)
                move_id = next_seq_id(cur, "mov_cartera", "cve_mov", "mov_cartera_seq")
                cur.execute(
                    """INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera)
                       VALUES (:movid, SYSDATE, 'DEPOSITO', :inc, 'Recarga de saldo en cartera', :wid)""",
                    movid=move_id,
                    inc=inc,
                    wid=wid,
                )
                con.commit()
                return {"wallet_id": wid, "balance": float(balance + inc)}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def products(self, user_id: int, _connection=None) -> list[dict]:
        rows = self.query(
            """SELECT p.cve_paquete AS package_id,
                      NVL(MIN(d.cve_dlc), 0) AS dlc_id,
                      p.nombre AS name,
                      NVL(MIN(d.nombre), 'Juego Base') AS dlc_name,
                      MIN(j.cve_juego) AS game_id,
                      MIN(j.nombre) AS game,
                      MIN(j.descripcion) AS description,
                      pr.importe AS base_price,
                      NVL(MAX(CASE WHEN SYSDATE BETWEEN o.inicio AND o.fin THEN op.porcentaje ELSE 0 END), 0) AS discount_pct,
                      m.codigo AS currency,
                      pr.cve_precio AS price_id
               FROM paquete p
               JOIN jue_paq jp ON jp.cve_paquete = p.cve_paquete
               JOIN juego j ON j.cve_juego = jp.cve_juego
               LEFT JOIN dlc_paq dp ON dp.cve_paquete = p.cve_paquete
               LEFT JOIN dlc d ON d.cve_dlc = dp.cve_dlc
               JOIN precio pr ON pr.cve_paquete = p.cve_paquete
               JOIN moneda m ON m.cve_moneda = pr.cve_moneda
               JOIN usuario u ON u.cve_pais = pr.cve_pais
               LEFT JOIN oferta_paq op ON op.cve_paquete = p.cve_paquete
               LEFT JOIN oferta o ON o.cve_oferta = op.cve_oferta
               WHERE u.cve_usuario = :user_id
               GROUP BY p.cve_paquete, p.nombre, pr.importe, m.codigo, pr.cve_precio
               ORDER BY p.cve_paquete, pr.cve_precio DESC""",
            user_id=user_id,
            _connection=_connection,
        )
        # Deduplicate by package, keeping the most recent price.
        products: dict[int, dict] = {}
        for row in rows:
            row.pop("price_id", None)
            base = float(row["base_price"])
            disc = float(row["discount_pct"])
            row["price"] = round(base * (1 - disc / 100.0), 2)
            products.setdefault(int(row["package_id"]), row)
        return list(products.values())

    def library(self, user_id: int) -> list[dict]:
        return self.query(
            """SELECT l.cve_licencia AS license_id,
                      l.fecha AS acquired_at,
                      l.origen AS origin,
                      l.estado AS status,
                      p.cve_paquete AS package_id,
                      p.nombre AS package_name,
                      j.cve_juego AS game_id,
                      j.nombre AS game,
                      j.modalidad AS game_mode,
                      NVL(d.nombre, 'Juego Base') AS dlc_name
               FROM licencia l
               JOIN paquete p ON p.cve_paquete = l.cve_paquete
               JOIN jue_paq jp ON jp.cve_paquete = p.cve_paquete
               JOIN juego j ON j.cve_juego = jp.cve_juego
               LEFT JOIN dlc_paq dp ON dp.cve_paquete = p.cve_paquete
               LEFT JOIN dlc d ON d.cve_dlc = dp.cve_dlc
               WHERE l.cve_usuario = :user_id AND l.estado = 'ACTIVA'
               ORDER BY l.fecha DESC, j.nombre ASC""",
            user_id=user_id,
        )

    def orders(self, user_id: int) -> list[dict]:
        return self.query(
            """SELECT p.cve_pedido AS id,
                      p.estado AS status,
                      p.fecha AS created_at,
                      SUM(d.importe) AS total,
                      m.codigo AS currency,
                      MAX(pg.medio) AS payment_method,
                      MAX(pg.estado) AS payment_status,
                      NVL(SUM(r.importe), 0) AS refunded_amount,
                      MAX(r.estado) AS refund_status,
                      MAX(r.motivo) AS refund_reason
               FROM pedido p
               JOIN det_pedido d ON d.cve_pedido = p.cve_pedido
               JOIN moneda m ON m.cve_moneda = p.cve_moneda
               LEFT JOIN pago pg ON pg.cve_pedido = p.cve_pedido
               LEFT JOIN reembolso r ON r.cve_pago = pg.cve_pago
               WHERE p.cve_usuario = :user_id
               GROUP BY p.cve_pedido, p.estado, p.fecha, m.codigo
               ORDER BY p.fecha DESC, p.cve_pedido DESC""",
            user_id=user_id,
        )

    def inventory(self, user_id: int) -> list[dict]:
        return self.query(
            """SELECT i.cve_inventario AS inventory_id,
                      i.fecha AS acquired_at,
                      o.cve_objeto AS item_id,
                      o.nombre AS item_name,
                      o.negociable AS tradable,
                      j.nombre AS game
               FROM inventario i
               JOIN objeto o ON o.cve_objeto = i.cve_objeto
               JOIN juego j ON j.cve_juego = o.cve_juego
               WHERE i.cve_usuario = :user_id
               ORDER BY i.fecha DESC""",
            user_id=user_id,
        )

    def market(self, user_id: int) -> list[dict]:
        # Convert listing price to the user's currency via tipo_cambio.
        return self.query(
            """SELECT a.cve_anuncio AS listing_id,
                      ROUND(a.importe * NVL(tc_orig.factor_mxn, 1) / NVL(tc_dest.factor_mxn, 1), 2) AS price,
                      m_dest.codigo AS currency,
                      a.importe AS original_price,
                      m_orig.codigo AS original_currency,
                      a.fecha AS created_at,
                      a.estado AS status,
                      u.alias AS seller,
                      o.nombre AS item_name,
                      j.nombre AS game
               FROM anuncio a
               JOIN moneda m_orig ON m_orig.cve_moneda = a.cve_moneda
               LEFT JOIN tipo_cambio tc_orig ON tc_orig.cve_moneda = a.cve_moneda
               JOIN usuario u ON u.cve_usuario = a.cve_usuario
               JOIN inventario i ON i.cve_inventario = a.cve_inventario
               JOIN objeto o ON o.cve_objeto = i.cve_objeto
               JOIN juego j ON j.cve_juego = o.cve_juego
               JOIN cartera c_dest ON c_dest.cve_usuario = :user_id
               JOIN moneda m_dest ON m_dest.cve_moneda = c_dest.cve_moneda
               LEFT JOIN tipo_cambio tc_dest ON tc_dest.cve_moneda = c_dest.cve_moneda
               WHERE a.estado = 'ACTIVO'
               ORDER BY a.fecha DESC""",
            user_id=user_id,
        )

    def refunds(self, user_id: int | None = None) -> list[dict]:
        sql = """SELECT r.cve_reembolso AS id,
                        pe.cve_usuario AS user_id,
                        u.alias,
                        pe.cve_pedido AS order_id,
                        r.importe AS amount,
                        m.codigo AS currency,
                        r.motivo AS reason,
                        r.estado AS status,
                        r.fecha AS created_at
                 FROM reembolso r
                 JOIN pago pg ON pg.cve_pago = r.cve_pago
                 JOIN pedido pe ON pe.cve_pedido = pg.cve_pedido
                 JOIN usuario u ON u.cve_usuario = pe.cve_usuario
                 JOIN moneda m ON m.cve_moneda = pe.cve_moneda"""
        if user_id is not None:
            sql += " WHERE pe.cve_usuario = :user_id ORDER BY r.cve_reembolso DESC"
            return self.query(sql, user_id=user_id)
        sql += " ORDER BY r.cve_reembolso DESC"
        return self.query(sql)

    def request_refund(self, user_id: int, order_id: int, reason: str) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute(
                    """SELECT pg.cve_pago, pg.importe, m.codigo
                       FROM pedido pe
                       JOIN pago pg ON pg.cve_pedido = pe.cve_pedido
                       JOIN moneda m ON m.cve_moneda = pe.cve_moneda
                       WHERE pe.cve_pedido = :order_id AND pe.cve_usuario = :user_id AND pg.estado = 'APROBADO'""",
                    order_id=order_id,
                    user_id=user_id,
                )
                pay_row = cur.fetchone()
                if not pay_row:
                    raise ValueError("No se encontró un pago aprobado para ese pedido.")
                pay_id, amount, currency = int(pay_row[0]), Decimal(str(pay_row[1])), pay_row[2]

                cur.execute(
                    "SELECT COUNT(*) FROM reembolso WHERE cve_pago = :pay_id AND estado IN ('PENDIENTE', 'APROBADO')",
                    pay_id=pay_id,
                )
                if cur.fetchone()[0]:
                    raise ValueError("Ya existe una solicitud de reembolso activa o aprobada para este pedido.")

                refund_id = next_seq_id(cur, "reembolso", "cve_reembolso", "reembolso_seq")
                cur.execute(
                    """INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago)
                       VALUES (:rid, SYSDATE, :amount, :reason, 'PENDIENTE', :pay_id)""",
                    rid=refund_id,
                    amount=amount,
                    reason=reason.strip()[:100],
                    pay_id=pay_id,
                )
                con.commit()
                return {
                    "id": refund_id,
                    "order_id": order_id,
                    "amount": float(amount),
                    "currency": currency,
                    "reason": reason.strip()[:100],
                    "status": "PENDIENTE",
                }
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def resolve_refund(self, refund_id: int, status: str) -> dict:
        if status not in ("APROBADO", "RECHAZADO"):
            raise ValueError("Estado de reembolso no válido.")
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute(
                    """SELECT r.estado, r.importe, pe.cve_usuario, pe.cve_pedido
                       FROM reembolso r
                       JOIN pago pg ON pg.cve_pago = r.cve_pago
                       JOIN pedido pe ON pe.cve_pedido = pg.cve_pedido
                       WHERE r.cve_reembolso = :rid FOR UPDATE""",
                    rid=refund_id,
                )
                row = cur.fetchone()
                if not row:
                    raise LookupError("Solicitud de reembolso no encontrada.")
                prev_status, amount, user_id, order_id = row[0], Decimal(str(row[1])), int(row[2]), int(row[3])
                if prev_status != "PENDIENTE":
                    raise ValueError("El reembolso ya fue resuelto anteriormente.")

                cur.execute("UPDATE reembolso SET estado = :status WHERE cve_reembolso = :rid", status=status, rid=refund_id)
                if status == "APROBADO":
                    # Credit refund amount to user wallet if approved.
                    cur.execute(
                        "SELECT cve_cartera FROM cartera WHERE cve_usuario = :user_id FOR UPDATE",
                        user_id=user_id,
                    )
                    w_row = cur.fetchone()
                    if not w_row:
                        raise ValueError("El usuario no tiene cartera para acreditar el reembolso.")
                    wid = int(w_row[0])
                    cur.execute("UPDATE cartera SET saldo = saldo + :amount WHERE cve_cartera = :wid", amount=amount, wid=wid)
                    move_id = next_seq_id(cur, "mov_cartera", "cve_mov", "mov_cartera_seq")
                    cur.execute(
                        """INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera)
                           VALUES (:movid, SYSDATE, 'REEMBOLSO', :amount, :concept, :wid)""",
                        movid=move_id,
                        amount=amount,
                        concept=f"Reembolso aprobado Pedido #{order_id}",
                        wid=wid,
                    )
                con.commit()
                return {"id": refund_id, "user_id": user_id, "order_id": order_id, "status": status}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def admin_catalog(self) -> list[dict]:
        rows = self.query(
            """SELECT p.cve_paquete AS package_id,
                      p.nombre AS name,
                      MIN(j.cve_juego) AS game_id,
                      MIN(j.nombre) AS game,
                      MIN(pr.importe) AS base_price,
                      MIN(m.codigo) AS currency,
                      NVL(MAX(CASE WHEN SYSDATE BETWEEN o.inicio AND o.fin THEN op.porcentaje ELSE 0 END), 0) AS discount_pct
               FROM paquete p
               JOIN jue_paq jp ON jp.cve_paquete = p.cve_paquete
               JOIN juego j ON j.cve_juego = jp.cve_juego
               LEFT JOIN precio pr ON pr.cve_paquete = p.cve_paquete
               LEFT JOIN moneda m ON m.cve_moneda = pr.cve_moneda
               LEFT JOIN oferta_paq op ON op.cve_paquete = p.cve_paquete
               LEFT JOIN oferta o ON o.cve_oferta = op.cve_oferta
               GROUP BY p.cve_paquete, p.nombre
               ORDER BY p.cve_paquete"""
        )
        for row in rows:
            base = float(row["base_price"] or 0)
            disc = float(row["discount_pct"] or 0)
            row["base_price"] = base
            row["currency"] = row["currency"] or "MXN"
            row["price"] = round(base * (1 - disc / 100.0), 2)
        return rows

    def set_promo(self, package_id: int, discount_pct: float) -> dict:
        if not (0 <= discount_pct <= 100):
            raise ValueError("El descuento debe estar entre 0 y 100.")
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM paquete WHERE cve_paquete = :pid", pid=package_id)
                if not cur.fetchone()[0]:
                    raise LookupError("Paquete no encontrado.")

                cur.execute(
                    """SELECT op.cve_oferta_paq
                       FROM oferta_paq op
                       JOIN oferta o ON o.cve_oferta = op.cve_oferta
                       WHERE op.cve_paquete = :pid AND SYSDATE BETWEEN o.inicio AND o.fin""",
                    pid=package_id,
                )
                # Disable, update, or create a 30-day active promotion.
                active_rows = cur.fetchall()
                if discount_pct == 0:
                    for (op_id,) in active_rows:
                        cur.execute("DELETE FROM oferta_paq WHERE cve_oferta_paq = :op_id", op_id=op_id)
                elif active_rows:
                    cur.execute(
                        "UPDATE oferta_paq SET porcentaje = :pct WHERE cve_oferta_paq = :op_id",
                        pct=discount_pct,
                        op_id=active_rows[0][0],
                    )
                else:
                    offer_id = next_seq_id(cur, "oferta", "cve_oferta", "oferta_seq")
                    cur.execute(
                        "INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (:oid, :name, SYSDATE - 1, SYSDATE + 30)",
                        oid=offer_id,
                        name=f"Promo Admin Paquete #{package_id}",
                    )
                    op_id = next_seq_id(cur, "oferta_paq", "cve_oferta_paq", "oferta_paq_seq")
                    cur.execute(
                        "INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (:op_id, :pct, :oid, :pid)",
                        op_id=op_id,
                        pct=discount_pct,
                        oid=offer_id,
                        pid=package_id,
                    )
                con.commit()
                return {"package_id": package_id, "discount_pct": round(float(discount_pct), 2)}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def grant_license(self, user_id: int, package_id: int) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM licencia WHERE cve_usuario = :user_id AND cve_paquete = :pid", user_id=user_id, pid=package_id)
                if cur.fetchone()[0]:
                    cur.execute(
                        "UPDATE licencia SET estado = 'ACTIVA', fecha = SYSDATE WHERE cve_usuario = :user_id AND cve_paquete = :pid",
                        user_id=user_id,
                        pid=package_id,
                    )
                else:
                    lid = next_seq_id(cur, "licencia", "cve_licencia", "licencia_seq")
                    cur.execute(
                        """INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete)
                           VALUES (:lid, SYSDATE, 'REGALO', 'ACTIVA', :user_id, :pid)""",
                        lid=lid,
                        user_id=user_id,
                        pid=package_id,
                    )
                con.commit()
                return {"user_id": user_id, "package_id": package_id, "status": "ACTIVA"}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def revoke_license(self, user_id: int, package_id: int) -> dict:
        con = self.connect()
        try:
            with con.cursor() as cur:
                cur.execute(
                    "UPDATE licencia SET estado = 'REVOCADA' WHERE cve_usuario = :user_id AND cve_paquete = :pid",
                    user_id=user_id,
                    pid=package_id,
                )
                con.commit()
                return {"user_id": user_id, "package_id": package_id, "status": "REVOCADA"}
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()

    def list_objects(self) -> dict:
        tables = self.query("SELECT table_name AS name FROM user_tables ORDER BY table_name")
        views = self.query("SELECT view_name AS name FROM user_views ORDER BY view_name")
        table_names = []
        for row in tables:
            table_names.append(row["name"])
        view_names = []
        for row in views:
            view_names.append(row["name"])
        return {
            "tables": table_names,
            "views": view_names,
        }

    def browse_object(self, object_name: str, limit: int = 200) -> dict:
        # Validate name against real tables/views to prevent SQL injection.
        clean_name = object_name.strip().upper()
        allowed = self.list_objects()
        valid_names = set(allowed["tables"]) | set(allowed["views"])
        if clean_name not in valid_names:
            raise ValueError(f"La tabla o vista '{object_name}' no existe en el esquema.")

        connection = self.connect()
        try:
            with connection.cursor() as cursor:
                cursor.execute(f"SELECT * FROM {clean_name} FETCH FIRST :lim ROWS ONLY", lim=limit)
                columns = []
                for item in cursor.description:
                    columns.append(item[0].lower())
                rows = []
                for raw_row in cursor.fetchall():
                    item = {}
                    for col, val in zip(columns, raw_row):
                        if isinstance(val, Decimal):
                            item[col] = float(val)
                        elif hasattr(val, "isoformat"):
                            item[col] = val.isoformat(sep=" ", timespec="seconds")
                        else:
                            item[col] = val
                    rows.append(item)
                return {"name": clean_name, "columns": columns, "rows": rows}
        finally:
            connection.close()
