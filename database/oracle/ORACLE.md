# Oracle Database Setup

The SQL schema, sequences, analytical views, and initial seed data are located at `database/oracle/init.sql` (corresponding to `docs/ML.pdf` and `docs/MF.pdf`):

- **Core tables**: `persona`, `usuario`, `cartera`, `mov_cartera`, `pais`, `moneda`, `tipo_cambio`, `paquete`, `juego`, `dlc`, `precio`, `oferta`, `oferta_paq`, `pedido`, `det_pedido`, `pago`, `reembolso`, `licencia`, `inventario`, `objeto`, `anuncio`, `intercambio`, `venta`, and `empleado`.
- **Analytical views**: `v_desarrollador_juegos`, `v_usuario_anuncios_saldo`, `v_usuario_balance_pedidos`, `v_balance_anuncios`, and `v_usu_anuncios_sin_pedidos`.

Execute `database/oracle/init.sql` in your Oracle instance (e.g., `XEPDB1`) before starting the application. The backend reads and writes to this schema through `app/repositories/oracle.py` and `app/repositories/purchases.py`.

For the role-based access control design (4 functional roles across 83 tables and views), see [Matrices_Seguridad.pdf](../../docs/Matrices_Seguridad.pdf).
