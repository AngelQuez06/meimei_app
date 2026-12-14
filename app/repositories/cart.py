from threading import RLock
from decimal import Decimal


class ShoppingCart:
    def __init__(self, oracle):
        self.oracle = oracle
        self._items = {}
        self._lock = RLock()

    def cart(self, uid):
        with self._lock:
            # Recalculate live Oracle prices and ensure currencies are not mixed.
            products = {}
            for prod in self.oracle.products(uid):
                products[int(prod['package_id'])] = prod

            items = []
            currencies = set()
            total = Decimal(0)
            user_cart = self._items.get(uid, {})
            for pid in user_cart:
                if pid not in products:
                    raise ValueError('Un producto ya no esta disponible; retiralo del carrito.')
                item = dict(products[pid])
                item['quantity'] = 1
                item['subtotal'] = item['price']
                items.append(item)
                currencies.add(item['currency'])
                total += Decimal(str(item['price']))

            if len(currencies) > 1:
                raise ValueError('El carrito contiene monedas incompatibles.')

            if currencies:
                currency = next(iter(currencies))
            else:
                currency = self.oracle.wallet(uid)['currency']

            return {
                'items': items,
                'total': float(total),
                'currency': currency,
            }

    def put_cart(self, uid, pid, quantity):
        with self._lock:
            if quantity != 1:
                raise ValueError('Solo se permite una licencia por producto.')
            available_ids = set()
            
            for prod in self.oracle.products(uid):
                available_ids.add(int(prod['package_id']))
            if pid not in available_ids:
                raise ValueError('Producto no disponible para tu pais.')
            if uid not in self._items:
                self._items[uid] = {}
            self._items[uid][pid] = 1

            return self.cart(uid)

    def remove_cart(self, uid, pid):
        with self._lock:
            if uid not in self._items:
                self._items[uid] = {}
            self._items[uid].pop(pid, None)
            return self.cart(uid)

    def checkout(self, uid, method):
        with self._lock:
            # Execute purchase in Oracle and clear the cart only on success.
            items = []
            user_cart = self._items.get(uid, {})
            for pid, qty in user_cart.items():
                items.append({'package_id': pid, 'quantity': qty})
            result = self.oracle.checkout(uid, items, method)
            self._items.pop(uid, None)
            return result
