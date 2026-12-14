from decimal import Decimal, ROUND_HALF_UP

def next_seq_id(cur, table: str, key: str, sequence: str) -> int:
    cur.execute(f"SELECT NVL(MAX({key}), 0) FROM {table}")
    maximum = cur.fetchone()[0]
    while True:
        cur.execute(f"SELECT {sequence}.NEXTVAL FROM dual")
        value = cur.fetchone()[0]
        if value > maximum:
            return int(value)


class Purchases:
    def checkout(self, user_id, items, payment_method):
        if payment_method not in ('wallet', 'simulated_wallet', 'card', 'simulated_card'):
            raise ValueError('Metodo de pago invalido.')
        if not items:
            raise ValueError('El carrito esta vacio.')
        ids = []
        for item in items:
            if item['quantity'] != 1:
                raise ValueError('Solo se permite una licencia por producto y usuario.')
            ids.append(int(item['package_id']))
        if len(ids) != len(set(ids)):
            raise ValueError('Productos duplicados.')
        con = self.connect()
        try:
            with con.cursor() as cur:
                # Lock user wallet to prevent concurrent purchases.
                cur.execute('SELECT cve_cartera,saldo,cve_moneda FROM cartera WHERE cve_usuario=:user_id FOR UPDATE', user_id=user_id)
                wallets = cur.fetchall()
                if len(wallets) != 1:
                    raise ValueError('Se requiere una cartera unica para el usuario.')
                wallet_id, balance, currency_id = wallets[0]
                balance = Decimal(str(balance))
                cur.execute('SELECT codigo FROM moneda WHERE cve_moneda=:mid', mid=currency_id)
                currency = cur.fetchone()[0]
                # Re-read regional prices/offers on this connection; never trust client amounts.
                catalog = {}
                for product in self.products(user_id, _connection=con):
                    catalog[int(product['package_id'])] = product
                amounts = {}
                for pid in ids:
                    product = catalog.get(pid)
                    if not product or product['currency'] != currency:
                        raise ValueError('Producto no disponible en la moneda de tu cartera.')
                    cur.execute("SELECT COUNT(*) FROM licencia WHERE cve_usuario=:user_id AND cve_paquete=:pid AND estado='ACTIVA'", user_id=user_id, pid=pid)
                    if cur.fetchone()[0]:
                        raise ValueError('Ya tienes uno de los productos del carrito.')
                    amount = (Decimal(str(product['base_price'])) * (1 - Decimal(str(product['discount_pct'])) / 100)).quantize(Decimal('.01'), rounding=ROUND_HALF_UP)
                    if amount < 0:
                        raise ValueError('Precio invalido.')
                    amounts[pid] = amount
                total = sum(amounts.values(), Decimal(0))
                use_wallet = 'wallet' in payment_method
                if use_wallet and balance < total:
                    raise ValueError('Saldo insuficiente.')

                order_id = next_seq_id(cur, 'pedido', 'cve_pedido', 'pedido_seq')
                cur.execute("INSERT INTO pedido(cve_pedido,fecha,estado,cve_moneda,cve_usuario) VALUES(:oid,SYSDATE,'PAGADO',:mid,:user_id)", oid=order_id, mid=currency_id, user_id=user_id)
                for pid, amount in amounts.items():
                    detail = next_seq_id(cur, 'det_pedido', 'cve_det_pedido', 'det_pedido_seq')
                    cur.execute('INSERT INTO det_pedido(cve_det_pedido,importe,cve_pedido,cve_paquete) VALUES(:did,:amount,:oid,:pid)', did=detail, amount=amount, oid=order_id, pid=pid)
                    if amount == 0:
                        origin = 'GRATUITO'
                    else:
                        origin = 'COMPRA'
                    # Insert or reactivate license as needed.
                    cur.execute("SELECT COUNT(*) FROM licencia WHERE cve_usuario=:user_id AND cve_paquete=:pid", user_id=user_id, pid=pid)
                    if cur.fetchone()[0]:
                        cur.execute("UPDATE licencia SET fecha=SYSDATE,origen=:origin,estado='ACTIVA' WHERE cve_usuario=:user_id AND cve_paquete=:pid", origin=origin, user_id=user_id, pid=pid)
                    else:
                        license_id = next_seq_id(cur, 'licencia', 'cve_licencia', 'licencia_seq')
                        cur.execute("INSERT INTO licencia(cve_licencia,fecha,origen,estado,cve_usuario,cve_paquete) VALUES(:lid,SYSDATE,:origin,'ACTIVA',:user_id,:pid)", lid=license_id, origin=origin, user_id=user_id, pid=pid)
                if use_wallet:
                    medium = 'CARTERA'
                else:
                    medium = 'TARJETA'
                # Oracle disallows zero-value payments and wallet movements.
                if total > 0:
                    pay_id = next_seq_id(cur, 'pago', 'cve_pago', 'pago_seq')
                    cur.execute("INSERT INTO pago(cve_pago,fecha,importe,medio,estado,cve_pedido) VALUES(:payid,SYSDATE,:amount,:medium,'APROBADO',:oid)", payid=pay_id, amount=total, medium=medium, oid=order_id)
                    if use_wallet:
                        cur.execute('UPDATE cartera SET saldo=saldo-:amount WHERE cve_cartera=:wid', amount=total, wid=wallet_id)
                        move_id = next_seq_id(cur, 'mov_cartera', 'cve_mov', 'mov_cartera_seq')
                        cur.execute("INSERT INTO mov_cartera(cve_mov,fecha,tipo,importe,concepto,cve_cartera) VALUES(:movid,SYSDATE,'COMPRA',:amount,:concept,:wid)", movid=move_id, amount=total, concept=f'Compra pedido {order_id}', wid=wallet_id)
                con.commit()
                if use_wallet:
                    new_balance = float(balance - total)
                else:
                    new_balance = float(balance)
                return {
                    'order_id': order_id,
                    'status': 'PAGADO',
                    'total': float(total),
                    'currency': currency,
                    'payment_reference': f'ORACLE-{order_id}',
                    'payment_method': medium,
                    'wallet_balance': new_balance,
                }
        except Exception:
            con.rollback()
            raise
        finally:
            con.close()
