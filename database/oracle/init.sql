-- Esquema principal, secuencias, triggers, vistas y datos iniciales para Oracle.

-----------------------------------------
-- DDL
-----------------------------------------
CREATE TABLE anuncio (
    cve_anuncio    NUMBER NOT NULL,
    importe        NUMBER(12, 2) NOT NULL,
    fecha          DATE NOT NULL,
    estado         VARCHAR2(10 CHAR) NOT NULL,
    cve_moneda     NUMBER NOT NULL,
    cve_usuario    NUMBER NOT NULL,
    cve_inventario NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE anuncio ADD CONSTRAINT ck_anuncio_cve CHECK ( cve_anuncio > 0 );

ALTER TABLE anuncio ADD CONSTRAINT ck_anuncio_importe CHECK ( importe > 0 );

ALTER TABLE anuncio
    ADD CONSTRAINT ck_anuncio_estado CHECK ( estado IN ( 'ACTIVO', 'CANCELADO', 'VENDIDO' ) );

ALTER TABLE anuncio ADD CONSTRAINT ck_anuncio_moneda CHECK ( cve_moneda > 0 );

ALTER TABLE anuncio ADD CONSTRAINT ck_anuncio_usuario CHECK ( cve_usuario > 0 );

ALTER TABLE anuncio ADD CONSTRAINT ck_anuncio_inventario CHECK ( cve_inventario > 0 );

CREATE INDEX ak_anuncio_fec_est ON
    anuncio (
        estado
    ASC,
        fecha
    ASC ) TABLESPACE INDX;

ALTER TABLE anuncio
    ADD CONSTRAINT pk_anuncio PRIMARY KEY ( cve_anuncio )
        USING INDEX TABLESPACE INDX;

CREATE TABLE cartera (
    cve_cartera NUMBER NOT NULL,
    saldo       NUMBER(12, 2) NOT NULL,
    cve_usuario NUMBER NOT NULL,
    cve_moneda  NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE cartera ADD CONSTRAINT ck_cartera_cve CHECK ( cve_cartera > 0 );

ALTER TABLE cartera ADD CONSTRAINT ck_cartera_saldo CHECK ( saldo >= 0 );

ALTER TABLE cartera ADD CONSTRAINT ck_cartera_usuario CHECK ( cve_usuario > 0 );

ALTER TABLE cartera ADD CONSTRAINT ck_cartera_moneda CHECK ( cve_moneda > 0 );

CREATE UNIQUE INDEX ak_cartera_cve_usuario ON
    cartera (
        cve_usuario
    ASC ) TABLESPACE INDX;

ALTER TABLE cartera
    ADD CONSTRAINT pk_cartera PRIMARY KEY ( cve_cartera )
        USING INDEX TABLESPACE INDX;

CREATE TABLE desarrollador (
    cve_desarrollador NUMBER NOT NULL,
    sitio_web         VARCHAR2(120 CHAR) NOT NULL,
    nombre            VARCHAR2(80 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE desarrollador ADD CONSTRAINT ck_desarrollador_cve CHECK ( cve_desarrollador > 0 );

CREATE UNIQUE INDEX ak_desarrollador_nombre ON
    desarrollador (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE desarrollador
    ADD CONSTRAINT pk_desarrollador PRIMARY KEY ( cve_desarrollador )
        USING INDEX TABLESPACE INDX;

CREATE TABLE det_int (
    cve_intercambio NUMBER NOT NULL,
    cve_inventario  NUMBER NOT NULL,
    lado            CHAR(1 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE det_int ADD CONSTRAINT ck_det_int_int CHECK ( cve_intercambio > 0 );

ALTER TABLE det_int ADD CONSTRAINT ck_det_int_inv CHECK ( cve_inventario > 0 );

ALTER TABLE det_int ADD CONSTRAINT ck_det_int_lado CHECK ( lado IN ( 'E', 'R' ) );

ALTER TABLE det_int
    ADD CONSTRAINT pk_det_int PRIMARY KEY ( cve_intercambio,
                                            cve_inventario )
        USING INDEX TABLESPACE INDX;

CREATE TABLE det_pedido (
    cve_det_pedido NUMBER NOT NULL,
    importe        NUMBER(12, 2) NOT NULL,
    cve_pedido     NUMBER NOT NULL,
    cve_paquete    NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE det_pedido ADD CONSTRAINT ck_det_pedido_cve CHECK ( cve_det_pedido > 0 );

ALTER TABLE det_pedido ADD CONSTRAINT ck_det_pedido_importe CHECK ( importe >= 0 );

ALTER TABLE det_pedido ADD CONSTRAINT ck_det_pedido_pedido CHECK ( cve_pedido > 0 );

ALTER TABLE det_pedido ADD CONSTRAINT ck_det_pedido_paquete CHECK ( cve_paquete > 0 );

ALTER TABLE det_pedido
    ADD CONSTRAINT pk_det_pedido PRIMARY KEY ( cve_det_pedido )
        USING INDEX TABLESPACE INDX;

CREATE TABLE dlc (
    cve_dlc   NUMBER NOT NULL,
    nombre    VARCHAR2(120 CHAR) NOT NULL,
    fecha     DATE NOT NULL,
    cve_juego NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE dlc ADD CONSTRAINT ck_dlc_cve CHECK ( cve_dlc > 0 );

ALTER TABLE dlc ADD CONSTRAINT ck_dlc_juego CHECK ( cve_juego > 0 );

ALTER TABLE dlc
    ADD CONSTRAINT pk_dlc PRIMARY KEY ( cve_dlc )
        USING INDEX TABLESPACE INDX;

CREATE TABLE dlc_paq (
    cve_dlc     NUMBER NOT NULL,
    cve_paquete NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE dlc_paq ADD CONSTRAINT ck_dlc_paq_dlc CHECK ( cve_dlc > 0 );

ALTER TABLE dlc_paq ADD CONSTRAINT ck_dlc_paq_paq CHECK ( cve_paquete > 0 );

ALTER TABLE dlc_paq
    ADD CONSTRAINT pk_dlc_paq PRIMARY KEY ( cve_dlc,
                                            cve_paquete )
        USING INDEX TABLESPACE INDX;

CREATE TABLE editor (
    cve_editor  NUMBER NOT NULL,
    presupuesto NUMBER(12, 2) NOT NULL,
    nombre      VARCHAR2(80 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE editor ADD CONSTRAINT ck_editor_cve CHECK ( cve_editor > 0 );

ALTER TABLE editor ADD CONSTRAINT ck_editor_presupuesto CHECK ( presupuesto >= 0 );

CREATE UNIQUE INDEX ak_editor_nombre ON
    editor (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE editor
    ADD CONSTRAINT pk_editor PRIMARY KEY ( cve_editor )
        USING INDEX TABLESPACE INDX;

CREATE TABLE empleado (
    cve_empleado NUMBER NOT NULL,
    num_empleado VARCHAR2(20 CHAR) NOT NULL,
    puesto       VARCHAR2(50 CHAR) NOT NULL,
    cve_persona  NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE empleado ADD CONSTRAINT ck_empleado_cve CHECK ( cve_empleado > 0 );

ALTER TABLE empleado ADD CONSTRAINT ck_empleado_persona CHECK ( cve_persona > 0 );

CREATE UNIQUE INDEX ak_empleado_cve_persona ON
    empleado (
        cve_persona
    ASC ) TABLESPACE INDX;

CREATE UNIQUE INDEX ak_empleado_num_empleado ON
    empleado (
        num_empleado
    ASC ) TABLESPACE INDX;

ALTER TABLE empleado
    ADD CONSTRAINT pk_empleado PRIMARY KEY ( cve_empleado )
        USING INDEX TABLESPACE INDX;

CREATE TABLE etiqueta (
    cve_etiqueta NUMBER NOT NULL,
    nombre       VARCHAR2(80 CHAR) NOT NULL,
    descripcion  VARCHAR2(300 CHAR)
) TABLESPACE DATOS;

ALTER TABLE etiqueta ADD CONSTRAINT ck_etiqueta_cve CHECK ( cve_etiqueta > 0 );

CREATE UNIQUE INDEX ak_etiqueta_nombre ON
    etiqueta (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE etiqueta
    ADD CONSTRAINT pk_etiqueta PRIMARY KEY ( cve_etiqueta )
        USING INDEX TABLESPACE INDX;

CREATE TABLE genero (
    cve_genero  NUMBER NOT NULL,
    nombre      VARCHAR2(80 CHAR) NOT NULL,
    descripcion VARCHAR2(300 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE genero ADD CONSTRAINT ck_genero_cve CHECK ( cve_genero > 0 );

CREATE UNIQUE INDEX ak_genero_nombre ON
    genero (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE genero
    ADD CONSTRAINT pk_genero PRIMARY KEY ( cve_genero )
        USING INDEX TABLESPACE INDX;

CREATE TABLE idioma (
    cve_idioma NUMBER NOT NULL,
    nombre     VARCHAR2(80 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE idioma ADD CONSTRAINT ck_idioma_cve CHECK ( cve_idioma > 0 );

CREATE UNIQUE INDEX ak_idioma_nombre ON
    idioma (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE idioma
    ADD CONSTRAINT pk_idioma PRIMARY KEY ( cve_idioma )
        USING INDEX TABLESPACE INDX;

CREATE TABLE intercambio (
    cve_intercambio NUMBER NOT NULL,
    fecha           DATE NOT NULL,
    estado          VARCHAR2(30 CHAR) NOT NULL,
    cve_emisor      NUMBER NOT NULL,
    cve_receptor    NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE intercambio ADD CONSTRAINT ck_intercambio_cve CHECK ( cve_intercambio > 0 );

ALTER TABLE intercambio ADD CONSTRAINT ck_intercambio_emisor CHECK ( cve_emisor > 0 );

ALTER TABLE intercambio ADD CONSTRAINT ck_intercambio_receptor CHECK ( cve_receptor > 0 );

ALTER TABLE intercambio
    ADD CONSTRAINT ck_intercambio_estado CHECK ( estado IN ( 'PENDIENTE', 'ACEPTADO', 'RECHAZADO' ) );

ALTER TABLE intercambio ADD CONSTRAINT ck_intercambio_usuarios CHECK ( cve_emisor <> cve_receptor );

ALTER TABLE intercambio
    ADD CONSTRAINT pk_intercambio PRIMARY KEY ( cve_intercambio )
        USING INDEX TABLESPACE INDX;

CREATE TABLE inventario (
    cve_inventario NUMBER NOT NULL,
    fecha          DATE NOT NULL,
    cve_usuario    NUMBER NOT NULL,
    cve_objeto     NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE inventario ADD CONSTRAINT ck_inventario_cve CHECK ( cve_inventario > 0 );

ALTER TABLE inventario ADD CONSTRAINT ck_inventario_usuario CHECK ( cve_usuario > 0 );

ALTER TABLE inventario ADD CONSTRAINT ck_inventario_objeto CHECK ( cve_objeto > 0 );

ALTER TABLE inventario
    ADD CONSTRAINT pk_inventario PRIMARY KEY ( cve_inventario )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_des (
    cve_juego         NUMBER NOT NULL,
    cve_desarrollador NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_des ADD CONSTRAINT ck_jue_des_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_des ADD CONSTRAINT ck_jue_des_des CHECK ( cve_desarrollador > 0 );

ALTER TABLE jue_des
    ADD CONSTRAINT pk_jue_des PRIMARY KEY ( cve_juego,
                                            cve_desarrollador )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_edi (
    cve_juego  NUMBER NOT NULL,
    cve_editor NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_edi ADD CONSTRAINT ck_jue_edi_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_edi ADD CONSTRAINT ck_jue_edi_edi CHECK ( cve_editor > 0 );

ALTER TABLE jue_edi
    ADD CONSTRAINT pk_jue_edi PRIMARY KEY ( cve_juego,
                                            cve_editor )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_eti (
    cve_juego    NUMBER NOT NULL,
    cve_etiqueta NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_eti ADD CONSTRAINT ck_jue_eti_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_eti ADD CONSTRAINT ck_jue_eti_eti CHECK ( cve_etiqueta > 0 );

ALTER TABLE jue_eti
    ADD CONSTRAINT pk_jue_eti PRIMARY KEY ( cve_juego,
                                            cve_etiqueta )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_gen (
    cve_juego  NUMBER NOT NULL,
    cve_genero NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_gen ADD CONSTRAINT ck_jue_gen_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_gen ADD CONSTRAINT ck_jue_gen_gen CHECK ( cve_genero > 0 );

ALTER TABLE jue_gen
    ADD CONSTRAINT pk_jue_gen PRIMARY KEY ( cve_juego,
                                            cve_genero )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_idi (
    cve_juego  NUMBER NOT NULL,
    cve_idioma NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_idi ADD CONSTRAINT ck_jue_idi_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_idi ADD CONSTRAINT ck_jue_idi_idi CHECK ( cve_idioma > 0 );

ALTER TABLE jue_idi
    ADD CONSTRAINT pk_jue_idi PRIMARY KEY ( cve_juego,
                                            cve_idioma )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_paq (
    cve_juego   NUMBER NOT NULL,
    cve_paquete NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_paq ADD CONSTRAINT ck_jue_paq_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_paq ADD CONSTRAINT ck_jue_paq_paq CHECK ( cve_paquete > 0 );

ALTER TABLE jue_paq
    ADD CONSTRAINT pk_jue_paq PRIMARY KEY ( cve_juego,
                                            cve_paquete )
        USING INDEX TABLESPACE INDX;

CREATE TABLE jue_sis (
    cve_juego   NUMBER NOT NULL,
    cve_sistema NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE jue_sis ADD CONSTRAINT ck_jue_sis_jue CHECK ( cve_juego > 0 );

ALTER TABLE jue_sis ADD CONSTRAINT ck_jue_sis_sis CHECK ( cve_sistema > 0 );

ALTER TABLE jue_sis
    ADD CONSTRAINT pk_jue_sis PRIMARY KEY ( cve_juego,
                                            cve_sistema )
        USING INDEX TABLESPACE INDX;

CREATE TABLE juego (
    cve_juego   NUMBER NOT NULL,
    nombre      VARCHAR2(120 CHAR) NOT NULL,
    descripcion VARCHAR2(500 CHAR) NOT NULL,
    fecha       DATE NOT NULL,
    modalidad   VARCHAR2(10 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE juego ADD CONSTRAINT ck_juego_cve CHECK ( cve_juego > 0 );

ALTER TABLE juego
    ADD CONSTRAINT ck_juego_modalidad CHECK ( modalidad IN ( 'GRATUITO', 'PAGO' ) );

CREATE UNIQUE INDEX ak_juego_nombre ON
    juego (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE juego
    ADD CONSTRAINT pk_juego PRIMARY KEY ( cve_juego )
        USING INDEX TABLESPACE INDX;

CREATE TABLE licencia (
    cve_licencia NUMBER NOT NULL,
    fecha        DATE NOT NULL,
    origen       VARCHAR2(12 CHAR) NOT NULL,
    estado       VARCHAR2(10 CHAR) NOT NULL,
    cve_usuario  NUMBER NOT NULL,
    cve_paquete  NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE licencia ADD CONSTRAINT ck_licencia_cve CHECK ( cve_licencia > 0 );

ALTER TABLE licencia ADD CONSTRAINT ck_licencia_usuario CHECK ( cve_usuario > 0 );

ALTER TABLE licencia ADD CONSTRAINT ck_licencia_paquete CHECK ( cve_paquete > 0 );

ALTER TABLE licencia
    ADD CONSTRAINT ck_licencia_origen CHECK ( origen IN ( 'CLAVE', 'COMPRA', 'GRATUITO', 'REGALO' ) );

ALTER TABLE licencia
    ADD CONSTRAINT ck_licencia_estado CHECK ( estado IN ( 'ACTIVA', 'REVOCADA' ) );

CREATE UNIQUE INDEX ak_licencia_cve_usu_paq ON
    licencia (
        cve_usuario
    ASC,
        cve_paquete
    ASC ) TABLESPACE INDX;

ALTER TABLE licencia
    ADD CONSTRAINT pk_licencia PRIMARY KEY ( cve_licencia )
        USING INDEX TABLESPACE INDX;

CREATE TABLE moneda (
    cve_moneda NUMBER NOT NULL,
    codigo     VARCHAR2(3 CHAR) NOT NULL,
    nombre     VARCHAR2(40 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE moneda ADD CONSTRAINT ck_moneda_cve CHECK ( cve_moneda > 0 );

CREATE UNIQUE INDEX ak_moneda_codigo ON
    moneda (
        codigo
    ASC ) TABLESPACE INDX;

ALTER TABLE moneda
    ADD CONSTRAINT pk_moneda PRIMARY KEY ( cve_moneda )
        USING INDEX TABLESPACE INDX;

CREATE TABLE mov_cartera (
    cve_mov     NUMBER NOT NULL,
    fecha       DATE NOT NULL,
    tipo        VARCHAR2(50 CHAR) NOT NULL,
    importe     NUMBER(12, 2) NOT NULL,
    concepto    VARCHAR2(200 CHAR),
    cve_cartera NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE mov_cartera ADD CONSTRAINT ck_mov_cartera_cve CHECK ( cve_mov > 0 );

ALTER TABLE mov_cartera ADD CONSTRAINT ck_mov_cartera_importe CHECK ( importe > 0 );

ALTER TABLE mov_cartera ADD CONSTRAINT ck_mov_cartera_cartera CHECK ( cve_cartera > 0 );

CREATE INDEX ak_mov_cartera_car_fec ON
    mov_cartera (
        fecha
    ASC,
        cve_cartera
    ASC ) TABLESPACE INDX;

ALTER TABLE mov_cartera
    ADD CONSTRAINT pk_mov_cartera PRIMARY KEY ( cve_mov )
        USING INDEX TABLESPACE INDX;

CREATE TABLE objeto (
    cve_objeto NUMBER NOT NULL,
    nombre     VARCHAR2(120 CHAR) NOT NULL,
    negociable VARCHAR2(1 CHAR) NOT NULL,
    cve_juego  NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE objeto ADD CONSTRAINT ck_objeto_cve CHECK ( cve_objeto > 0 );

ALTER TABLE objeto ADD CONSTRAINT ck_objeto_juego CHECK ( cve_juego > 0 );

ALTER TABLE objeto
    ADD CONSTRAINT ck_objeto_negociable CHECK ( negociable IN ( 'N', 'S' ) );

ALTER TABLE objeto
    ADD CONSTRAINT pk_objeto PRIMARY KEY ( cve_objeto )
        USING INDEX TABLESPACE INDX;

CREATE TABLE oferta (
    cve_oferta NUMBER NOT NULL,
    nombre     VARCHAR2(80 CHAR) NOT NULL,
    inicio     DATE NOT NULL,
    fin        DATE NOT NULL
) TABLESPACE DATOS;

ALTER TABLE oferta ADD CONSTRAINT ck_oferta_cve CHECK ( cve_oferta > 0 );

ALTER TABLE oferta ADD CONSTRAINT ck_oferta_fechas CHECK ( fin >= inicio );

ALTER TABLE oferta
    ADD CONSTRAINT pk_oferta PRIMARY KEY ( cve_oferta )
        USING INDEX TABLESPACE INDX;

CREATE TABLE oferta_paq (
    cve_oferta_paq NUMBER NOT NULL,
    porcentaje     NUMBER(5, 2) NOT NULL,
    cve_oferta     NUMBER NOT NULL,
    cve_paquete    NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE oferta_paq ADD CONSTRAINT ck_oferta_paq_cve CHECK ( cve_oferta_paq > 0 );

ALTER TABLE oferta_paq ADD CONSTRAINT ck_oferta_paq_ofe CHECK ( cve_oferta > 0 );

ALTER TABLE oferta_paq ADD CONSTRAINT ck_oferta_paq_paq CHECK ( cve_paquete > 0 );

ALTER TABLE oferta_paq
    ADD CONSTRAINT ck_oferta_paq_pct CHECK ( porcentaje > 0
                                             AND porcentaje <= 100 );

CREATE UNIQUE INDEX ak_oferta_paq_ofe ON
    oferta_paq (
        cve_oferta
    ASC,
        cve_paquete
    ASC ) TABLESPACE INDX;

ALTER TABLE oferta_paq
    ADD CONSTRAINT pk_oferta_paq PRIMARY KEY ( cve_oferta_paq )
        USING INDEX TABLESPACE INDX;

CREATE TABLE pago (
    cve_pago   NUMBER NOT NULL,
    fecha      DATE NOT NULL,
    importe    NUMBER(12, 2) NOT NULL,
    medio      VARCHAR2(15 CHAR) NOT NULL,
    estado     VARCHAR2(12 CHAR) NOT NULL,
    cve_pedido NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE pago ADD CONSTRAINT ck_pago_cve CHECK ( cve_pago > 0 );

ALTER TABLE pago ADD CONSTRAINT ck_pago_importe CHECK ( importe > 0 );

ALTER TABLE pago ADD CONSTRAINT ck_pago_pedido CHECK ( cve_pedido > 0 );

ALTER TABLE pago
    ADD CONSTRAINT ck_pago_medio CHECK ( medio IN ( 'CARTERA', 'TARJETA', 'TRANSFERENCIA' ) );

ALTER TABLE pago
    ADD CONSTRAINT ck_pago_estado CHECK ( estado IN ( 'APROBADO', 'RECHAZADO' ) );

CREATE INDEX ak_pago_fec_est ON
    pago (
        fecha
    ASC,
        estado
    ASC ) TABLESPACE INDX;

ALTER TABLE pago
    ADD CONSTRAINT pk_pago PRIMARY KEY ( cve_pago )
        USING INDEX TABLESPACE INDX;

CREATE TABLE pais (
    cve_pais      NUMBER NOT NULL,
    nombre        VARCHAR2(80 CHAR) NOT NULL,
    region_global VARCHAR2(50 CHAR)
) TABLESPACE DATOS;

ALTER TABLE pais ADD CONSTRAINT ck_pais_cve CHECK ( cve_pais > 0 );

CREATE UNIQUE INDEX ak_pais_nombre ON
    pais (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE pais
    ADD CONSTRAINT pk_pais PRIMARY KEY ( cve_pais )
        USING INDEX TABLESPACE INDX;

CREATE TABLE paquete (
    cve_paquete NUMBER NOT NULL,
    nombre      VARCHAR2(120 CHAR) NOT NULL,
    modalidad   VARCHAR2(10 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE paquete ADD CONSTRAINT ck_paquete_cve CHECK ( cve_paquete > 0 );

ALTER TABLE paquete
    ADD CONSTRAINT ck_paquete_modalidad CHECK ( modalidad IN ( 'GRATUITO', 'PAGO' ) );

ALTER TABLE paquete
    ADD CONSTRAINT pk_paquete PRIMARY KEY ( cve_paquete )
        USING INDEX TABLESPACE INDX;

CREATE TABLE pedido (
    cve_pedido  NUMBER NOT NULL,
    fecha       DATE NOT NULL,
    estado      VARCHAR2(12 CHAR) NOT NULL,
    cve_moneda  NUMBER NOT NULL,
    cve_usuario NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE pedido ADD CONSTRAINT ck_pedido_cve CHECK ( cve_pedido > 0 );

ALTER TABLE pedido ADD CONSTRAINT ck_pedido_moneda CHECK ( cve_moneda > 0 );

ALTER TABLE pedido ADD CONSTRAINT ck_pedido_usuario CHECK ( cve_usuario > 0 );

ALTER TABLE pedido
    ADD CONSTRAINT ck_pedido_estado CHECK ( estado IN ( 'CANCELADO', 'PAGADO', 'PENDIENTE' ) );

CREATE INDEX ak_pedido_fecha ON
    pedido (
        fecha
    ASC ) TABLESPACE INDX;

ALTER TABLE pedido
    ADD CONSTRAINT pk_pedido PRIMARY KEY ( cve_pedido )
        USING INDEX TABLESPACE INDX;

CREATE TABLE persona (
    cve_persona NUMBER NOT NULL,
    nombre      VARCHAR2(50 CHAR) NOT NULL,
    paterno     VARCHAR2(50 CHAR) NOT NULL,
    materno     VARCHAR2(50 CHAR)
) TABLESPACE DATOS;

ALTER TABLE persona ADD CONSTRAINT ck_persona_cve CHECK ( cve_persona > 0 );

CREATE INDEX ak_persona_pat_mat_nom ON
    persona (
        paterno
    ASC,
        materno
    ASC,
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE persona
    ADD CONSTRAINT pk_persona PRIMARY KEY ( cve_persona )
        USING INDEX TABLESPACE INDX;

CREATE TABLE precio (
    cve_precio  NUMBER NOT NULL,
    importe     NUMBER(12, 2) NOT NULL,
    cve_pais    NUMBER NOT NULL,
    cve_moneda  NUMBER NOT NULL,
    cve_paquete NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE precio ADD CONSTRAINT ck_precio_cve CHECK ( cve_precio > 0 );

ALTER TABLE precio ADD CONSTRAINT ck_precio_importe CHECK ( importe >= 0 );

ALTER TABLE precio ADD CONSTRAINT ck_precio_pais CHECK ( cve_pais > 0 );

ALTER TABLE precio ADD CONSTRAINT ck_precio_moneda CHECK ( cve_moneda > 0 );

ALTER TABLE precio ADD CONSTRAINT ck_precio_paquete CHECK ( cve_paquete > 0 );

CREATE UNIQUE INDEX ak_precio_paq_pai_mon ON
    precio (
        cve_paquete
    ASC,
        cve_pais
    ASC,
        cve_moneda
    ASC ) TABLESPACE INDX;

ALTER TABLE precio
    ADD CONSTRAINT pk_precio PRIMARY KEY ( cve_precio )
        USING INDEX TABLESPACE INDX;

CREATE TABLE reembolso (
    cve_reembolso NUMBER NOT NULL,
    fecha         DATE NOT NULL,
    importe       NUMBER(12, 2) NOT NULL,
    motivo        VARCHAR2(100 CHAR) NOT NULL,
    estado        VARCHAR2(30 CHAR) NOT NULL,
    cve_pago      NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE reembolso ADD CONSTRAINT ck_reembolso_cve CHECK ( cve_reembolso > 0 );

ALTER TABLE reembolso ADD CONSTRAINT ck_reembolso_importe CHECK ( importe > 0 );

ALTER TABLE reembolso ADD CONSTRAINT ck_reembolso_pago CHECK ( cve_pago > 0 );

ALTER TABLE reembolso
    ADD CONSTRAINT pk_reembolso PRIMARY KEY ( cve_reembolso )
        USING INDEX TABLESPACE INDX;

CREATE TABLE sistema (
    cve_sistema    NUMBER NOT NULL,
    nombre         VARCHAR2(80 CHAR) NOT NULL,
    version_minima VARCHAR2(50 CHAR) NOT NULL
) TABLESPACE DATOS;

ALTER TABLE sistema ADD CONSTRAINT ck_sistema_cve CHECK ( cve_sistema > 0 );

CREATE UNIQUE INDEX ak_sistema_nombre ON
    sistema (
        nombre
    ASC ) TABLESPACE INDX;

ALTER TABLE sistema
    ADD CONSTRAINT pk_sistema PRIMARY KEY ( cve_sistema )
        USING INDEX TABLESPACE INDX;

CREATE TABLE tipo_cambio (
    cve_tipo_cambio NUMBER NOT NULL,
    factor_mxn      NUMBER(12, 4) NOT NULL,
    cve_moneda      NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE tipo_cambio ADD CONSTRAINT ck_tipo_cambio_cve CHECK ( cve_tipo_cambio > 0 );

ALTER TABLE tipo_cambio ADD CONSTRAINT ck_tipo_cambio_factor_mxn CHECK ( factor_mxn > 0 );

ALTER TABLE tipo_cambio ADD CONSTRAINT ck_tipo_cambio_cve_moneda CHECK ( cve_moneda > 0 );


CREATE UNIQUE INDEX ak_tipo_cambio_cve_moneda ON
    tipo_cambio (
        cve_moneda
    ASC ) TABLESPACE INDX;

ALTER TABLE tipo_cambio 
    ADD CONSTRAINT pk_tipo_cambio PRIMARY KEY ( cve_tipo_cambio )
        USING INDEX TABLESPACE INDX;

CREATE TABLE usuario (
    cve_usuario NUMBER NOT NULL,
    alias       VARCHAR2(40 CHAR) NOT NULL,
    email       VARCHAR2(120 CHAR) NOT NULL,
    fecha_alta  DATE NOT NULL,
    cve_persona NUMBER NOT NULL,
    cve_pais    NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE usuario ADD CONSTRAINT ck_usuario_cve CHECK ( cve_usuario > 0 );

ALTER TABLE usuario ADD CONSTRAINT ck_usuario_persona CHECK ( cve_persona > 0 );

ALTER TABLE usuario ADD CONSTRAINT ck_usuario_pais CHECK ( cve_pais > 0 );

CREATE UNIQUE INDEX ak_usuario_cve_persona ON
    usuario (
        cve_persona
    ASC ) TABLESPACE INDX;

CREATE UNIQUE INDEX ak_usuario_alias ON
    usuario (
        alias
    ASC ) TABLESPACE INDX;

CREATE UNIQUE INDEX ak_usuario_email ON
    usuario (
        email
    ASC ) TABLESPACE INDX;

ALTER TABLE usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY ( cve_usuario )
        USING INDEX TABLESPACE INDX;

CREATE TABLE venta (
    cve_venta   NUMBER NOT NULL,
    fecha       DATE NOT NULL,
    cve_anuncio NUMBER NOT NULL,
    cve_usuario NUMBER NOT NULL
) TABLESPACE DATOS;

ALTER TABLE venta ADD CONSTRAINT ck_venta_cve CHECK ( cve_venta > 0 );

ALTER TABLE venta ADD CONSTRAINT ck_venta_anuncio CHECK ( cve_anuncio > 0 );

ALTER TABLE venta ADD CONSTRAINT ck_venta_usuario CHECK ( cve_usuario > 0 );

CREATE UNIQUE INDEX ak_venta_cve_anuncio ON
    venta (
        cve_anuncio
    ASC ) TABLESPACE INDX;

ALTER TABLE venta
    ADD CONSTRAINT pk_venta PRIMARY KEY ( cve_venta )
        USING INDEX TABLESPACE INDX;

-----------------------------------------
-- llaves Foráneas
-----------------------------------------
ALTER TABLE venta
    ADD CONSTRAINT fk_anuncio_venta FOREIGN KEY ( cve_anuncio )
        REFERENCES anuncio ( cve_anuncio );
ALTER TABLE mov_cartera
    ADD CONSTRAINT fk_cartera_mov_cartera FOREIGN KEY ( cve_cartera )
        REFERENCES cartera ( cve_cartera );
ALTER TABLE jue_des
    ADD CONSTRAINT fk_desarrollador_jue_des FOREIGN KEY ( cve_desarrollador )
        REFERENCES desarrollador ( cve_desarrollador );
ALTER TABLE dlc_paq
    ADD CONSTRAINT fk_dlc_dlc_paq FOREIGN KEY ( cve_dlc )
        REFERENCES dlc ( cve_dlc );
ALTER TABLE jue_edi
    ADD CONSTRAINT fk_editor_jue_edi FOREIGN KEY ( cve_editor )
        REFERENCES editor ( cve_editor );
ALTER TABLE jue_eti
    ADD CONSTRAINT fk_etiqueta_jue_eti FOREIGN KEY ( cve_etiqueta )
        REFERENCES etiqueta ( cve_etiqueta );
ALTER TABLE jue_gen
    ADD CONSTRAINT fk_genero_jue_gen FOREIGN KEY ( cve_genero )
        REFERENCES genero ( cve_genero );
ALTER TABLE jue_idi
    ADD CONSTRAINT fk_idioma_jue_idi FOREIGN KEY ( cve_idioma )
        REFERENCES idioma ( cve_idioma );
ALTER TABLE det_int
    ADD CONSTRAINT fk_intercambio_det_int FOREIGN KEY ( cve_intercambio )
        REFERENCES intercambio ( cve_intercambio );
ALTER TABLE anuncio
    ADD CONSTRAINT fk_inventario_anuncio FOREIGN KEY ( cve_inventario )
        REFERENCES inventario ( cve_inventario );
ALTER TABLE det_int
    ADD CONSTRAINT fk_inventario_det_int FOREIGN KEY ( cve_inventario )
        REFERENCES inventario ( cve_inventario );
ALTER TABLE dlc
    ADD CONSTRAINT fk_juego_dlc FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_des
    ADD CONSTRAINT fk_juego_jue_des FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_edi
    ADD CONSTRAINT fk_juego_jue_edi FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_eti
    ADD CONSTRAINT fk_juego_jue_eti FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_gen
    ADD CONSTRAINT fk_juego_jue_gen FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_idi
    ADD CONSTRAINT fk_juego_jue_idi FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_paq
    ADD CONSTRAINT fk_juego_jue_paq FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE jue_sis
    ADD CONSTRAINT fk_juego_jue_sis FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE objeto
    ADD CONSTRAINT fk_juego_objeto FOREIGN KEY ( cve_juego )
        REFERENCES juego ( cve_juego );
ALTER TABLE anuncio
    ADD CONSTRAINT fk_moneda_anuncio FOREIGN KEY ( cve_moneda )
        REFERENCES moneda ( cve_moneda );
ALTER TABLE cartera
    ADD CONSTRAINT fk_moneda_cartera FOREIGN KEY ( cve_moneda )
        REFERENCES moneda ( cve_moneda );
ALTER TABLE pedido
    ADD CONSTRAINT fk_moneda_pedido FOREIGN KEY ( cve_moneda )
        REFERENCES moneda ( cve_moneda );
ALTER TABLE precio
    ADD CONSTRAINT fk_moneda_precio FOREIGN KEY ( cve_moneda )
        REFERENCES moneda ( cve_moneda );
ALTER TABLE tipo_cambio
    ADD CONSTRAINT fk_moneda_tipo_cambio FOREIGN KEY ( cve_moneda )
        REFERENCES moneda ( cve_moneda );
ALTER TABLE inventario
    ADD CONSTRAINT fk_objeto_inventario FOREIGN KEY ( cve_objeto )
        REFERENCES objeto ( cve_objeto );
ALTER TABLE oferta_paq
    ADD CONSTRAINT fk_oferta_oferta_paq FOREIGN KEY ( cve_oferta )
        REFERENCES oferta ( cve_oferta );
ALTER TABLE reembolso
    ADD CONSTRAINT fk_pago_reembolso FOREIGN KEY ( cve_pago )
        REFERENCES pago ( cve_pago );
ALTER TABLE precio
    ADD CONSTRAINT fk_pais_precio FOREIGN KEY ( cve_pais )
        REFERENCES pais ( cve_pais );
ALTER TABLE usuario
    ADD CONSTRAINT fk_pais_usuario FOREIGN KEY ( cve_pais )
        REFERENCES pais ( cve_pais );
ALTER TABLE det_pedido
    ADD CONSTRAINT fk_paquete_det_pedido FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE dlc_paq
    ADD CONSTRAINT fk_paquete_dlc_paq FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE jue_paq
    ADD CONSTRAINT fk_paquete_jue_paq FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE licencia
    ADD CONSTRAINT fk_paquete_licencia FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE oferta_paq
    ADD CONSTRAINT fk_paquete_oferta_paq FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE precio
    ADD CONSTRAINT fk_paquete_precio FOREIGN KEY ( cve_paquete )
        REFERENCES paquete ( cve_paquete );
ALTER TABLE det_pedido
    ADD CONSTRAINT fk_pedido_det_pedido FOREIGN KEY ( cve_pedido )
        REFERENCES pedido ( cve_pedido );
ALTER TABLE pago
    ADD CONSTRAINT fk_pedido_pago FOREIGN KEY ( cve_pedido )
        REFERENCES pedido ( cve_pedido );
ALTER TABLE empleado
    ADD CONSTRAINT fk_persona_empleado FOREIGN KEY ( cve_persona )
        REFERENCES persona ( cve_persona );
ALTER TABLE usuario
    ADD CONSTRAINT fk_persona_usuario FOREIGN KEY ( cve_persona )
        REFERENCES persona ( cve_persona );
ALTER TABLE jue_sis
    ADD CONSTRAINT fk_sistema_jue_sis FOREIGN KEY ( cve_sistema )
        REFERENCES sistema ( cve_sistema );
ALTER TABLE anuncio
    ADD CONSTRAINT fk_usuario_anuncio FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE cartera
    ADD CONSTRAINT fk_usuario_cartera FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE intercambio
    ADD CONSTRAINT fk_usuario_emisor FOREIGN KEY ( cve_emisor )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE inventario
    ADD CONSTRAINT fk_usuario_inventario FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE licencia
    ADD CONSTRAINT fk_usuario_licencia FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE pedido
    ADD CONSTRAINT fk_usuario_pedido FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE intercambio
    ADD CONSTRAINT fk_usuario_receptor FOREIGN KEY ( cve_receptor )
        REFERENCES usuario ( cve_usuario );
ALTER TABLE venta
    ADD CONSTRAINT fk_usuario_venta FOREIGN KEY ( cve_usuario )
        REFERENCES usuario ( cve_usuario );


--------------------------------------------------------------------------
-- 100% AUDITORÍA HISTÓRICA Y TRIGGERS DE AUTOINCREMENTO (39 TABLAS)
--------------------------------------------------------------------------

-- 1. PAIS
CREATE SEQUENCE pais_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pais_bi
BEFORE INSERT ON pais FOR EACH ROW
BEGIN
    IF :NEW.cve_pais IS NULL THEN
        SELECT pais_seq.NEXTVAL INTO :NEW.cve_pais FROM DUAL;
    END IF;
END;
/
CREATE TABLE pais_h (
    id_historico NUMBER NOT NULL, cve_pais NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    region_global VARCHAR2(50 CHAR), modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE pais_h ADD CONSTRAINT ck_pais_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_pais_h ON pais_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE pais_h ADD CONSTRAINT pk_pais_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE pais_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pais_h
AFTER INSERT OR UPDATE OR DELETE ON pais FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO pais_h (
            id_historico, cve_pais, nombre, region_global,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pais_h_seq.NEXTVAL, :NEW.cve_pais, :NEW.nombre, :NEW.region_global,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO pais_h (
            id_historico, cve_pais, nombre, region_global,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pais_h_seq.NEXTVAL, :NEW.cve_pais, :NEW.nombre, :NEW.region_global,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO pais_h (
            id_historico, cve_pais, nombre, region_global,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pais_h_seq.NEXTVAL, :OLD.cve_pais, :OLD.nombre, :OLD.region_global,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 2. MONEDA
CREATE SEQUENCE moneda_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_moneda_bi
BEFORE INSERT ON moneda FOR EACH ROW
BEGIN
    IF :NEW.cve_moneda IS NULL THEN
        SELECT moneda_seq.NEXTVAL INTO :NEW.cve_moneda FROM DUAL;
    END IF;
END;
/
CREATE TABLE moneda_h (
    id_historico NUMBER NOT NULL, cve_moneda NUMBER NOT NULL, codigo VARCHAR2(3 CHAR) NOT NULL,
    nombre VARCHAR2(40 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE moneda_h ADD CONSTRAINT ck_moneda_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_moneda_h ON moneda_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE moneda_h ADD CONSTRAINT pk_moneda_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE moneda_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_moneda_h
AFTER INSERT OR UPDATE OR DELETE ON moneda FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO moneda_h (
            id_historico, cve_moneda, codigo, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            moneda_h_seq.NEXTVAL, :NEW.cve_moneda, :NEW.codigo, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO moneda_h (
            id_historico, cve_moneda, codigo, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            moneda_h_seq.NEXTVAL, :NEW.cve_moneda, :NEW.codigo, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO moneda_h (
            id_historico, cve_moneda, codigo, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            moneda_h_seq.NEXTVAL, :OLD.cve_moneda, :OLD.codigo, :OLD.nombre,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 3. TIPO_CAMBIO
CREATE SEQUENCE tipo_cambio_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_tipo_cambio_bi
BEFORE INSERT ON tipo_cambio FOR EACH ROW
BEGIN
    IF :NEW.cve_tipo_cambio IS NULL THEN
        SELECT tipo_cambio_seq.NEXTVAL INTO :NEW.cve_tipo_cambio FROM DUAL;
    END IF;
END;
/
CREATE TABLE tipo_cambio_h (
    id_historico NUMBER NOT NULL, cve_tipo_cambio NUMBER NOT NULL, factor_mxn NUMBER(12, 4) NOT NULL,
    cve_moneda NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE tipo_cambio_h ADD CONSTRAINT ck_tipo_cambio_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_tipo_cambio_h ON tipo_cambio_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE tipo_cambio_h ADD CONSTRAINT pk_tipo_cambio_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE tipo_cambio_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_tipo_cambio_h
AFTER INSERT OR UPDATE OR DELETE ON tipo_cambio FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO tipo_cambio_h (
            id_historico, cve_tipo_cambio, factor_mxn, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            tipo_cambio_h_seq.NEXTVAL, :NEW.cve_tipo_cambio, :NEW.factor_mxn, :NEW.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO tipo_cambio_h (
            id_historico, cve_tipo_cambio, factor_mxn, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            tipo_cambio_h_seq.NEXTVAL, :NEW.cve_tipo_cambio, :NEW.factor_mxn, :NEW.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO tipo_cambio_h (
            id_historico, cve_tipo_cambio, factor_mxn, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            tipo_cambio_h_seq.NEXTVAL, :OLD.cve_tipo_cambio, :OLD.factor_mxn, :OLD.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 4. PERSONA
CREATE SEQUENCE persona_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_persona_bi
BEFORE INSERT ON persona FOR EACH ROW
BEGIN
    IF :NEW.cve_persona IS NULL THEN
        SELECT persona_seq.NEXTVAL INTO :NEW.cve_persona FROM DUAL;
    END IF;
END;
/
CREATE TABLE persona_h (
    id_historico NUMBER NOT NULL, cve_persona NUMBER NOT NULL, nombre VARCHAR2(50 CHAR) NOT NULL,
    paterno VARCHAR2(50 CHAR) NOT NULL, materno VARCHAR2(50 CHAR), modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE persona_h ADD CONSTRAINT ck_persona_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_persona_h ON persona_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE persona_h ADD CONSTRAINT pk_persona_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE persona_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_persona_h
AFTER INSERT OR UPDATE OR DELETE ON persona FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO persona_h (
            id_historico, cve_persona, nombre, paterno, materno,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            persona_h_seq.NEXTVAL, :NEW.cve_persona, :NEW.nombre, :NEW.paterno, :NEW.materno,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO persona_h (
            id_historico, cve_persona, nombre, paterno, materno,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            persona_h_seq.NEXTVAL, :NEW.cve_persona, :NEW.nombre, :NEW.paterno, :NEW.materno,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO persona_h (
            id_historico, cve_persona, nombre, paterno, materno,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            persona_h_seq.NEXTVAL, :OLD.cve_persona, :OLD.nombre, :OLD.paterno, :OLD.materno,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 5. DESARROLLADOR
CREATE SEQUENCE desarrollador_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_desarrollador_bi
BEFORE INSERT ON desarrollador FOR EACH ROW
BEGIN
    IF :NEW.cve_desarrollador IS NULL THEN
        SELECT desarrollador_seq.NEXTVAL INTO :NEW.cve_desarrollador FROM DUAL;
    END IF;
END;
/
CREATE TABLE desarrollador_h (
    id_historico NUMBER NOT NULL, cve_desarrollador NUMBER NOT NULL, sitio_web VARCHAR2(120 CHAR) NOT NULL,
    nombre VARCHAR2(80 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE desarrollador_h ADD CONSTRAINT ck_desarrollador_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_desarrollador_h ON desarrollador_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE desarrollador_h ADD CONSTRAINT pk_desarrollador_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE desarrollador_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_desarrollador_h
AFTER INSERT OR UPDATE OR DELETE ON desarrollador FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO desarrollador_h (
            id_historico, cve_desarrollador, sitio_web, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            desarrollador_h_seq.NEXTVAL, :NEW.cve_desarrollador, :NEW.sitio_web, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO desarrollador_h (
            id_historico, cve_desarrollador, sitio_web, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            desarrollador_h_seq.NEXTVAL, :NEW.cve_desarrollador, :NEW.sitio_web, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO desarrollador_h (
            id_historico, cve_desarrollador, sitio_web, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            desarrollador_h_seq.NEXTVAL, :OLD.cve_desarrollador, :OLD.sitio_web, :OLD.nombre,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 6. EDITOR
CREATE SEQUENCE editor_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_editor_bi
BEFORE INSERT ON editor FOR EACH ROW
BEGIN
    IF :NEW.cve_editor IS NULL THEN
        SELECT editor_seq.NEXTVAL INTO :NEW.cve_editor FROM DUAL;
    END IF;
END;
/
CREATE TABLE editor_h (
    id_historico NUMBER NOT NULL, cve_editor NUMBER NOT NULL, presupuesto NUMBER(12, 2) NOT NULL,
    nombre VARCHAR2(80 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE editor_h ADD CONSTRAINT ck_editor_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_editor_h ON editor_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE editor_h ADD CONSTRAINT pk_editor_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE editor_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_editor_h
AFTER INSERT OR UPDATE OR DELETE ON editor FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO editor_h (
            id_historico, cve_editor, presupuesto, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            editor_h_seq.NEXTVAL, :NEW.cve_editor, :NEW.presupuesto, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO editor_h (
            id_historico, cve_editor, presupuesto, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            editor_h_seq.NEXTVAL, :NEW.cve_editor, :NEW.presupuesto, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO editor_h (
            id_historico, cve_editor, presupuesto, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            editor_h_seq.NEXTVAL, :OLD.cve_editor, :OLD.presupuesto, :OLD.nombre,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 7. GENERO
CREATE SEQUENCE genero_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_genero_bi
BEFORE INSERT ON genero FOR EACH ROW
BEGIN
    IF :NEW.cve_genero IS NULL THEN
        SELECT genero_seq.NEXTVAL INTO :NEW.cve_genero FROM DUAL;
    END IF;
END;
/
CREATE TABLE genero_h (
    id_historico NUMBER NOT NULL, cve_genero NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    descripcion VARCHAR2(300 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE genero_h ADD CONSTRAINT ck_genero_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_genero_h ON genero_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE genero_h ADD CONSTRAINT pk_genero_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE genero_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_genero_h
AFTER INSERT OR UPDATE OR DELETE ON genero FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO genero_h (
            id_historico, cve_genero, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            genero_h_seq.NEXTVAL, :NEW.cve_genero, :NEW.nombre, :NEW.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO genero_h (
            id_historico, cve_genero, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            genero_h_seq.NEXTVAL, :NEW.cve_genero, :NEW.nombre, :NEW.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO genero_h (
            id_historico, cve_genero, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            genero_h_seq.NEXTVAL, :OLD.cve_genero, :OLD.nombre, :OLD.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 8. IDIOMA
CREATE SEQUENCE idioma_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_idioma_bi
BEFORE INSERT ON idioma FOR EACH ROW
BEGIN
    IF :NEW.cve_idioma IS NULL THEN
        SELECT idioma_seq.NEXTVAL INTO :NEW.cve_idioma FROM DUAL;
    END IF;
END;
/
CREATE TABLE idioma_h (
    id_historico NUMBER NOT NULL, cve_idioma NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE idioma_h ADD CONSTRAINT ck_idioma_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_idioma_h ON idioma_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE idioma_h ADD CONSTRAINT pk_idioma_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE idioma_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_idioma_h
AFTER INSERT OR UPDATE OR DELETE ON idioma FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO idioma_h (
            id_historico, cve_idioma, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            idioma_h_seq.NEXTVAL, :NEW.cve_idioma, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO idioma_h (
            id_historico, cve_idioma, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            idioma_h_seq.NEXTVAL, :NEW.cve_idioma, :NEW.nombre,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO idioma_h (
            id_historico, cve_idioma, nombre,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            idioma_h_seq.NEXTVAL, :OLD.cve_idioma, :OLD.nombre,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 9. ETIQUETA
CREATE SEQUENCE etiqueta_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_etiqueta_bi
BEFORE INSERT ON etiqueta FOR EACH ROW
BEGIN
    IF :NEW.cve_etiqueta IS NULL THEN
        SELECT etiqueta_seq.NEXTVAL INTO :NEW.cve_etiqueta FROM DUAL;
    END IF;
END;
/
CREATE TABLE etiqueta_h (
    id_historico NUMBER NOT NULL, cve_etiqueta NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    descripcion VARCHAR2(300 CHAR), modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE etiqueta_h ADD CONSTRAINT ck_etiqueta_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_etiqueta_h ON etiqueta_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE etiqueta_h ADD CONSTRAINT pk_etiqueta_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE etiqueta_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_etiqueta_h
AFTER INSERT OR UPDATE OR DELETE ON etiqueta FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO etiqueta_h (
            id_historico, cve_etiqueta, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            etiqueta_h_seq.NEXTVAL, :NEW.cve_etiqueta, :NEW.nombre, :NEW.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO etiqueta_h (
            id_historico, cve_etiqueta, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            etiqueta_h_seq.NEXTVAL, :NEW.cve_etiqueta, :NEW.nombre, :NEW.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO etiqueta_h (
            id_historico, cve_etiqueta, nombre, descripcion,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            etiqueta_h_seq.NEXTVAL, :OLD.cve_etiqueta, :OLD.nombre, :OLD.descripcion,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 10. SISTEMA
CREATE SEQUENCE sistema_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_sistema_bi
BEFORE INSERT ON sistema FOR EACH ROW
BEGIN
    IF :NEW.cve_sistema IS NULL THEN
        SELECT sistema_seq.NEXTVAL INTO :NEW.cve_sistema FROM DUAL;
    END IF;
END;
/
CREATE TABLE sistema_h (
    id_historico NUMBER NOT NULL, cve_sistema NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    version_minima VARCHAR2(50 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE sistema_h ADD CONSTRAINT ck_sistema_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_sistema_h ON sistema_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE sistema_h ADD CONSTRAINT pk_sistema_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE sistema_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_sistema_h
AFTER INSERT OR UPDATE OR DELETE ON sistema FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO sistema_h (
            id_historico, cve_sistema, nombre, version_minima,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            sistema_h_seq.NEXTVAL, :NEW.cve_sistema, :NEW.nombre, :NEW.version_minima,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO sistema_h (
            id_historico, cve_sistema, nombre, version_minima,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            sistema_h_seq.NEXTVAL, :NEW.cve_sistema, :NEW.nombre, :NEW.version_minima,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO sistema_h (
            id_historico, cve_sistema, nombre, version_minima,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            sistema_h_seq.NEXTVAL, :OLD.cve_sistema, :OLD.nombre, :OLD.version_minima,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 11. EMPLEADO
CREATE SEQUENCE empleado_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_empleado_bi
BEFORE INSERT ON empleado FOR EACH ROW
BEGIN
    IF :NEW.cve_empleado IS NULL THEN
        SELECT empleado_seq.NEXTVAL INTO :NEW.cve_empleado FROM DUAL;
    END IF;
END;
/
CREATE TABLE empleado_h (
    id_historico NUMBER NOT NULL, cve_empleado NUMBER NOT NULL, num_empleado VARCHAR2(20 CHAR) NOT NULL,
    puesto VARCHAR2(50 CHAR) NOT NULL, cve_persona NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE empleado_h ADD CONSTRAINT ck_empleado_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_empleado_h ON empleado_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE empleado_h ADD CONSTRAINT pk_empleado_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE empleado_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_empleado_h
AFTER INSERT OR UPDATE OR DELETE ON empleado FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO empleado_h (
            id_historico, cve_empleado, num_empleado, puesto, cve_persona,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            empleado_h_seq.NEXTVAL, :NEW.cve_empleado, :NEW.num_empleado, :NEW.puesto, :NEW.cve_persona,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO empleado_h (
            id_historico, cve_empleado, num_empleado, puesto, cve_persona,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            empleado_h_seq.NEXTVAL, :NEW.cve_empleado, :NEW.num_empleado, :NEW.puesto, :NEW.cve_persona,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO empleado_h (
            id_historico, cve_empleado, num_empleado, puesto, cve_persona,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            empleado_h_seq.NEXTVAL, :OLD.cve_empleado, :OLD.num_empleado, :OLD.puesto, :OLD.cve_persona,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 12. USUARIO
CREATE SEQUENCE usuario_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_usuario_bi
BEFORE INSERT ON usuario FOR EACH ROW
BEGIN
    IF :NEW.cve_usuario IS NULL THEN
        SELECT usuario_seq.NEXTVAL INTO :NEW.cve_usuario FROM DUAL;
    END IF;
END;
/
CREATE TABLE usuario_h (
    id_historico NUMBER NOT NULL, cve_usuario NUMBER NOT NULL, alias VARCHAR2(40 CHAR) NOT NULL,
    email VARCHAR2(120 CHAR) NOT NULL, fecha_alta DATE NOT NULL, cve_persona NUMBER NOT NULL,
    cve_pais NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE usuario_h ADD CONSTRAINT ck_usuario_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_usuario_h ON usuario_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE usuario_h ADD CONSTRAINT pk_usuario_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE usuario_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_usuario_h
AFTER INSERT OR UPDATE OR DELETE ON usuario FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO usuario_h (
            id_historico, cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            usuario_h_seq.NEXTVAL, :NEW.cve_usuario, :NEW.alias, :NEW.email, :NEW.fecha_alta,
            :NEW.cve_persona, :NEW.cve_pais, USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO usuario_h (
            id_historico, cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            usuario_h_seq.NEXTVAL, :NEW.cve_usuario, :NEW.alias, :NEW.email, :NEW.fecha_alta,
            :NEW.cve_persona, :NEW.cve_pais, USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO usuario_h (
            id_historico, cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            usuario_h_seq.NEXTVAL, :OLD.cve_usuario, :OLD.alias, :OLD.email, :OLD.fecha_alta,
            :OLD.cve_persona, :OLD.cve_pais, USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 13. JUEGO
CREATE SEQUENCE juego_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_juego_bi
BEFORE INSERT ON juego FOR EACH ROW
BEGIN
    IF :NEW.cve_juego IS NULL THEN
        SELECT juego_seq.NEXTVAL INTO :NEW.cve_juego FROM DUAL;
    END IF;
END;
/
CREATE TABLE juego_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, nombre VARCHAR2(120 CHAR) NOT NULL,
    descripcion VARCHAR2(500 CHAR) NOT NULL, fecha DATE NOT NULL, modalidad VARCHAR2(10 CHAR) NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE juego_h ADD CONSTRAINT ck_juego_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_juego_h ON juego_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE juego_h ADD CONSTRAINT pk_juego_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE juego_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_juego_h
AFTER INSERT OR UPDATE OR DELETE ON juego FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO juego_h (
            id_historico, cve_juego, nombre, descripcion, fecha, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            juego_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.nombre, :NEW.descripcion, :NEW.fecha, :NEW.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO juego_h (
            id_historico, cve_juego, nombre, descripcion, fecha, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            juego_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.nombre, :NEW.descripcion, :NEW.fecha, :NEW.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO juego_h (
            id_historico, cve_juego, nombre, descripcion, fecha, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            juego_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.nombre, :OLD.descripcion, :OLD.fecha, :OLD.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 14. DLC
CREATE SEQUENCE dlc_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_dlc_bi
BEFORE INSERT ON dlc FOR EACH ROW
BEGIN
    IF :NEW.cve_dlc IS NULL THEN
        SELECT dlc_seq.NEXTVAL INTO :NEW.cve_dlc FROM DUAL;
    END IF;
END;
/
CREATE TABLE dlc_h (
    id_historico NUMBER NOT NULL, cve_dlc NUMBER NOT NULL, nombre VARCHAR2(120 CHAR) NOT NULL,
    fecha DATE NOT NULL, cve_juego NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE dlc_h ADD CONSTRAINT ck_dlc_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_dlc_h ON dlc_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE dlc_h ADD CONSTRAINT pk_dlc_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE dlc_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_dlc_h
AFTER INSERT OR UPDATE OR DELETE ON dlc FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO dlc_h (
            id_historico, cve_dlc, nombre, fecha, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_h_seq.NEXTVAL, :NEW.cve_dlc, :NEW.nombre, :NEW.fecha, :NEW.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO dlc_h (
            id_historico, cve_dlc, nombre, fecha, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_h_seq.NEXTVAL, :NEW.cve_dlc, :NEW.nombre, :NEW.fecha, :NEW.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO dlc_h (
            id_historico, cve_dlc, nombre, fecha, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_h_seq.NEXTVAL, :OLD.cve_dlc, :OLD.nombre, :OLD.fecha, :OLD.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 15. PAQUETE
CREATE SEQUENCE paquete_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_paquete_bi
BEFORE INSERT ON paquete FOR EACH ROW
BEGIN
    IF :NEW.cve_paquete IS NULL THEN
        SELECT paquete_seq.NEXTVAL INTO :NEW.cve_paquete FROM DUAL;
    END IF;
END;
/
CREATE TABLE paquete_h (
    id_historico NUMBER NOT NULL, cve_paquete NUMBER NOT NULL, nombre VARCHAR2(120 CHAR) NOT NULL,
    modalidad VARCHAR2(10 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE paquete_h ADD CONSTRAINT ck_paquete_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_paquete_h ON paquete_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE paquete_h ADD CONSTRAINT pk_paquete_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE paquete_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_paquete_h
AFTER INSERT OR UPDATE OR DELETE ON paquete FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO paquete_h (
            id_historico, cve_paquete, nombre, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            paquete_h_seq.NEXTVAL, :NEW.cve_paquete, :NEW.nombre, :NEW.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO paquete_h (
            id_historico, cve_paquete, nombre, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            paquete_h_seq.NEXTVAL, :NEW.cve_paquete, :NEW.nombre, :NEW.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO paquete_h (
            id_historico, cve_paquete, nombre, modalidad,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            paquete_h_seq.NEXTVAL, :OLD.cve_paquete, :OLD.nombre, :OLD.modalidad,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 16. OBJETO
CREATE SEQUENCE objeto_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_objeto_bi
BEFORE INSERT ON objeto FOR EACH ROW
BEGIN
    IF :NEW.cve_objeto IS NULL THEN
        SELECT objeto_seq.NEXTVAL INTO :NEW.cve_objeto FROM DUAL;
    END IF;
END;
/
CREATE TABLE objeto_h (
    id_historico NUMBER NOT NULL, cve_objeto NUMBER NOT NULL, nombre VARCHAR2(120 CHAR) NOT NULL,
    negociable VARCHAR2(1 CHAR) NOT NULL, cve_juego NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE objeto_h ADD CONSTRAINT ck_objeto_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_objeto_h ON objeto_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE objeto_h ADD CONSTRAINT pk_objeto_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE objeto_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_objeto_h
AFTER INSERT OR UPDATE OR DELETE ON objeto FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO objeto_h (
            id_historico, cve_objeto, nombre, negociable, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            objeto_h_seq.NEXTVAL, :NEW.cve_objeto, :NEW.nombre, :NEW.negociable, :NEW.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO objeto_h (
            id_historico, cve_objeto, nombre, negociable, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            objeto_h_seq.NEXTVAL, :NEW.cve_objeto, :NEW.nombre, :NEW.negociable, :NEW.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO objeto_h (
            id_historico, cve_objeto, nombre, negociable, cve_juego,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            objeto_h_seq.NEXTVAL, :OLD.cve_objeto, :OLD.nombre, :OLD.negociable, :OLD.cve_juego,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 17. OFERTA
CREATE SEQUENCE oferta_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_oferta_bi
BEFORE INSERT ON oferta FOR EACH ROW
BEGIN
    IF :NEW.cve_oferta IS NULL THEN
        SELECT oferta_seq.NEXTVAL INTO :NEW.cve_oferta FROM DUAL;
    END IF;
END;
/
CREATE TABLE oferta_h (
    id_historico NUMBER NOT NULL, cve_oferta NUMBER NOT NULL, nombre VARCHAR2(80 CHAR) NOT NULL,
    inicio DATE NOT NULL, fin DATE NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE oferta_h ADD CONSTRAINT ck_oferta_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_oferta_h ON oferta_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE oferta_h ADD CONSTRAINT pk_oferta_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE oferta_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_oferta_h
AFTER INSERT OR UPDATE OR DELETE ON oferta FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO oferta_h (
            id_historico, cve_oferta, nombre, inicio, fin,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_h_seq.NEXTVAL, :NEW.cve_oferta, :NEW.nombre, :NEW.inicio, :NEW.fin,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO oferta_h (
            id_historico, cve_oferta, nombre, inicio, fin,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_h_seq.NEXTVAL, :NEW.cve_oferta, :NEW.nombre, :NEW.inicio, :NEW.fin,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO oferta_h (
            id_historico, cve_oferta, nombre, inicio, fin,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_h_seq.NEXTVAL, :OLD.cve_oferta, :OLD.nombre, :OLD.inicio, :OLD.fin,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 18. OFERTA_PAQ
CREATE SEQUENCE oferta_paq_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_oferta_paq_bi
BEFORE INSERT ON oferta_paq FOR EACH ROW
BEGIN
    IF :NEW.cve_oferta_paq IS NULL THEN
        SELECT oferta_paq_seq.NEXTVAL INTO :NEW.cve_oferta_paq FROM DUAL;
    END IF;
END;
/
CREATE TABLE oferta_paq_h (
    id_historico NUMBER NOT NULL, cve_oferta_paq NUMBER NOT NULL, porcentaje NUMBER(5, 2) NOT NULL,
    cve_oferta NUMBER NOT NULL, cve_paquete NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE oferta_paq_h ADD CONSTRAINT ck_oferta_paq_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_oferta_paq_h ON oferta_paq_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE oferta_paq_h ADD CONSTRAINT pk_oferta_paq_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE oferta_paq_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_oferta_paq_h
AFTER INSERT OR UPDATE OR DELETE ON oferta_paq FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO oferta_paq_h (
            id_historico, cve_oferta_paq, porcentaje, cve_oferta, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_paq_h_seq.NEXTVAL, :NEW.cve_oferta_paq, :NEW.porcentaje, :NEW.cve_oferta, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO oferta_paq_h (
            id_historico, cve_oferta_paq, porcentaje, cve_oferta, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_paq_h_seq.NEXTVAL, :NEW.cve_oferta_paq, :NEW.porcentaje, :NEW.cve_oferta, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO oferta_paq_h (
            id_historico, cve_oferta_paq, porcentaje, cve_oferta, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            oferta_paq_h_seq.NEXTVAL, :OLD.cve_oferta_paq, :OLD.porcentaje, :OLD.cve_oferta, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 19. PRECIO
CREATE SEQUENCE precio_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_precio_bi
BEFORE INSERT ON precio FOR EACH ROW
BEGIN
    IF :NEW.cve_precio IS NULL THEN
        SELECT precio_seq.NEXTVAL INTO :NEW.cve_precio FROM DUAL;
    END IF;
END;
/
CREATE TABLE precio_h (
    id_historico NUMBER NOT NULL, cve_precio NUMBER NOT NULL, importe NUMBER(12, 2) NOT NULL,
    cve_pais NUMBER NOT NULL, cve_moneda NUMBER NOT NULL, cve_paquete NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE precio_h ADD CONSTRAINT ck_precio_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_precio_h ON precio_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE precio_h ADD CONSTRAINT pk_precio_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE precio_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_precio_h
AFTER INSERT OR UPDATE OR DELETE ON precio FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO precio_h (
            id_historico, cve_precio, importe, cve_pais, cve_moneda, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            precio_h_seq.NEXTVAL, :NEW.cve_precio, :NEW.importe, :NEW.cve_pais, :NEW.cve_moneda, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO precio_h (
            id_historico, cve_precio, importe, cve_pais, cve_moneda, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            precio_h_seq.NEXTVAL, :NEW.cve_precio, :NEW.importe, :NEW.cve_pais, :NEW.cve_moneda, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO precio_h (
            id_historico, cve_precio, importe, cve_pais, cve_moneda, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            precio_h_seq.NEXTVAL, :OLD.cve_precio, :OLD.importe, :OLD.cve_pais, :OLD.cve_moneda, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 20. CARTERA
CREATE SEQUENCE cartera_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_cartera_bi
BEFORE INSERT ON cartera FOR EACH ROW
BEGIN
    IF :NEW.cve_cartera IS NULL THEN
        SELECT cartera_seq.NEXTVAL INTO :NEW.cve_cartera FROM DUAL;
    END IF;
END;
/
CREATE TABLE cartera_h (
    id_historico NUMBER NOT NULL, cve_cartera NUMBER NOT NULL, saldo NUMBER(12, 2) NOT NULL,
    cve_usuario NUMBER NOT NULL, cve_moneda NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE cartera_h ADD CONSTRAINT ck_cartera_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_cartera_h ON cartera_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE cartera_h ADD CONSTRAINT pk_cartera_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE cartera_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_cartera_h
AFTER INSERT OR UPDATE OR DELETE ON cartera FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO cartera_h (
            id_historico, cve_cartera, saldo, cve_usuario, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            cartera_h_seq.NEXTVAL, :NEW.cve_cartera, :NEW.saldo, :NEW.cve_usuario, :NEW.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO cartera_h (
            id_historico, cve_cartera, saldo, cve_usuario, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            cartera_h_seq.NEXTVAL, :NEW.cve_cartera, :NEW.saldo, :NEW.cve_usuario, :NEW.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO cartera_h (
            id_historico, cve_cartera, saldo, cve_usuario, cve_moneda,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            cartera_h_seq.NEXTVAL, :OLD.cve_cartera, :OLD.saldo, :OLD.cve_usuario, :OLD.cve_moneda,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 21. MOV_CARTERA
CREATE SEQUENCE mov_cartera_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_mov_cartera_bi
BEFORE INSERT ON mov_cartera FOR EACH ROW
BEGIN
    IF :NEW.cve_mov IS NULL THEN
        SELECT mov_cartera_seq.NEXTVAL INTO :NEW.cve_mov FROM DUAL;
    END IF;
END;
/
CREATE TABLE mov_cartera_h (
    id_historico NUMBER NOT NULL, cve_mov NUMBER NOT NULL, fecha DATE NOT NULL,
    tipo VARCHAR2(50 CHAR) NOT NULL, importe NUMBER(12, 2) NOT NULL, concepto VARCHAR2(200 CHAR),
    cve_cartera NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE mov_cartera_h ADD CONSTRAINT ck_mov_cartera_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_mov_cartera_h ON mov_cartera_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE mov_cartera_h ADD CONSTRAINT pk_mov_cartera_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE mov_cartera_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_mov_cartera_h
AFTER INSERT OR UPDATE OR DELETE ON mov_cartera FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO mov_cartera_h (
            id_historico, cve_mov, fecha, tipo, importe, concepto, cve_cartera,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            mov_cartera_h_seq.NEXTVAL, :NEW.cve_mov, :NEW.fecha, :NEW.tipo, :NEW.importe, :NEW.concepto, :NEW.cve_cartera,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO mov_cartera_h (
            id_historico, cve_mov, fecha, tipo, importe, concepto, cve_cartera,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            mov_cartera_h_seq.NEXTVAL, :NEW.cve_mov, :NEW.fecha, :NEW.tipo, :NEW.importe, :NEW.concepto, :NEW.cve_cartera,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO mov_cartera_h (
            id_historico, cve_mov, fecha, tipo, importe, concepto, cve_cartera,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            mov_cartera_h_seq.NEXTVAL, :OLD.cve_mov, :OLD.fecha, :OLD.tipo, :OLD.importe, :OLD.concepto, :OLD.cve_cartera,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 22. INVENTARIO
CREATE SEQUENCE inventario_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_inventario_bi
BEFORE INSERT ON inventario FOR EACH ROW
BEGIN
    IF :NEW.cve_inventario IS NULL THEN
        SELECT inventario_seq.NEXTVAL INTO :NEW.cve_inventario FROM DUAL;
    END IF;
END;
/
CREATE TABLE inventario_h (
    id_historico NUMBER NOT NULL, cve_inventario NUMBER NOT NULL, fecha DATE NOT NULL,
    cve_usuario NUMBER NOT NULL, cve_objeto NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE inventario_h ADD CONSTRAINT ck_inventario_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_inventario_h ON inventario_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE inventario_h ADD CONSTRAINT pk_inventario_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE inventario_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_inventario_h
AFTER INSERT OR UPDATE OR DELETE ON inventario FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO inventario_h (
            id_historico, cve_inventario, fecha, cve_usuario, cve_objeto,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            inventario_h_seq.NEXTVAL, :NEW.cve_inventario, :NEW.fecha, :NEW.cve_usuario, :NEW.cve_objeto,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO inventario_h (
            id_historico, cve_inventario, fecha, cve_usuario, cve_objeto,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            inventario_h_seq.NEXTVAL, :NEW.cve_inventario, :NEW.fecha, :NEW.cve_usuario, :NEW.cve_objeto,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO inventario_h (
            id_historico, cve_inventario, fecha, cve_usuario, cve_objeto,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            inventario_h_seq.NEXTVAL, :OLD.cve_inventario, :OLD.fecha, :OLD.cve_usuario, :OLD.cve_objeto,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 23. LICENCIA
CREATE SEQUENCE licencia_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_licencia_bi
BEFORE INSERT ON licencia FOR EACH ROW
BEGIN
    IF :NEW.cve_licencia IS NULL THEN
        SELECT licencia_seq.NEXTVAL INTO :NEW.cve_licencia FROM DUAL;
    END IF;
END;
/
CREATE TABLE licencia_h (
    id_historico NUMBER NOT NULL, cve_licencia NUMBER NOT NULL, fecha DATE NOT NULL,
    origen VARCHAR2(12 CHAR) NOT NULL, estado VARCHAR2(10 CHAR) NOT NULL, cve_usuario NUMBER NOT NULL,
    cve_paquete NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE licencia_h ADD CONSTRAINT ck_licencia_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_licencia_h ON licencia_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE licencia_h ADD CONSTRAINT pk_licencia_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE licencia_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_licencia_h
AFTER INSERT OR UPDATE OR DELETE ON licencia FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO licencia_h (
            id_historico, cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            licencia_h_seq.NEXTVAL, :NEW.cve_licencia, :NEW.fecha, :NEW.origen, :NEW.estado, :NEW.cve_usuario, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO licencia_h (
            id_historico, cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            licencia_h_seq.NEXTVAL, :NEW.cve_licencia, :NEW.fecha, :NEW.origen, :NEW.estado, :NEW.cve_usuario, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO licencia_h (
            id_historico, cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            licencia_h_seq.NEXTVAL, :OLD.cve_licencia, :OLD.fecha, :OLD.origen, :OLD.estado, :OLD.cve_usuario, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 24. ANUNCIO
CREATE SEQUENCE anuncio_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_anuncio_bi
BEFORE INSERT ON anuncio FOR EACH ROW
BEGIN
    IF :NEW.cve_anuncio IS NULL THEN
        SELECT anuncio_seq.NEXTVAL INTO :NEW.cve_anuncio FROM DUAL;
    END IF;
END;
/
CREATE TABLE anuncio_h (
    id_historico NUMBER NOT NULL, cve_anuncio NUMBER NOT NULL, importe NUMBER(12, 2) NOT NULL,
    fecha DATE NOT NULL, estado VARCHAR2(10 CHAR) NOT NULL, cve_moneda NUMBER NOT NULL,
    cve_usuario NUMBER NOT NULL, cve_inventario NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE anuncio_h ADD CONSTRAINT ck_anuncio_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_anuncio_h ON anuncio_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE anuncio_h ADD CONSTRAINT pk_anuncio_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE anuncio_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_anuncio_h
AFTER INSERT OR UPDATE OR DELETE ON anuncio FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO anuncio_h (
            id_historico, cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            anuncio_h_seq.NEXTVAL, :NEW.cve_anuncio, :NEW.importe, :NEW.fecha, :NEW.estado, :NEW.cve_moneda, :NEW.cve_usuario, :NEW.cve_inventario,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO anuncio_h (
            id_historico, cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            anuncio_h_seq.NEXTVAL, :NEW.cve_anuncio, :NEW.importe, :NEW.fecha, :NEW.estado, :NEW.cve_moneda, :NEW.cve_usuario, :NEW.cve_inventario,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO anuncio_h (
            id_historico, cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            anuncio_h_seq.NEXTVAL, :OLD.cve_anuncio, :OLD.importe, :OLD.fecha, :OLD.estado, :OLD.cve_moneda, :OLD.cve_usuario, :OLD.cve_inventario,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 25. PEDIDO
CREATE SEQUENCE pedido_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pedido_bi
BEFORE INSERT ON pedido FOR EACH ROW
BEGIN
    IF :NEW.cve_pedido IS NULL THEN
        SELECT pedido_seq.NEXTVAL INTO :NEW.cve_pedido FROM DUAL;
    END IF;
END;
/
CREATE TABLE pedido_h (
    id_historico NUMBER NOT NULL, cve_pedido NUMBER NOT NULL, fecha DATE NOT NULL,
    estado VARCHAR2(12 CHAR) NOT NULL, cve_moneda NUMBER NOT NULL, cve_usuario NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE pedido_h ADD CONSTRAINT ck_pedido_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_pedido_h ON pedido_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE pedido_h ADD CONSTRAINT pk_pedido_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE pedido_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pedido_h
AFTER INSERT OR UPDATE OR DELETE ON pedido FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO pedido_h (
            id_historico, cve_pedido, fecha, estado, cve_moneda, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pedido_h_seq.NEXTVAL, :NEW.cve_pedido, :NEW.fecha, :NEW.estado, :NEW.cve_moneda, :NEW.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO pedido_h (
            id_historico, cve_pedido, fecha, estado, cve_moneda, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pedido_h_seq.NEXTVAL, :NEW.cve_pedido, :NEW.fecha, :NEW.estado, :NEW.cve_moneda, :NEW.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO pedido_h (
            id_historico, cve_pedido, fecha, estado, cve_moneda, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pedido_h_seq.NEXTVAL, :OLD.cve_pedido, :OLD.fecha, :OLD.estado, :OLD.cve_moneda, :OLD.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 26. DET_PEDIDO
CREATE SEQUENCE det_pedido_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_det_pedido_bi
BEFORE INSERT ON det_pedido FOR EACH ROW
BEGIN
    IF :NEW.cve_det_pedido IS NULL THEN
        SELECT det_pedido_seq.NEXTVAL INTO :NEW.cve_det_pedido FROM DUAL;
    END IF;
END;
/
CREATE TABLE det_pedido_h (
    id_historico NUMBER NOT NULL, cve_det_pedido NUMBER NOT NULL, importe NUMBER(12, 2) NOT NULL,
    cve_pedido NUMBER NOT NULL, cve_paquete NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE det_pedido_h ADD CONSTRAINT ck_det_pedido_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_det_pedido_h ON det_pedido_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE det_pedido_h ADD CONSTRAINT pk_det_pedido_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE det_pedido_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_det_pedido_h
AFTER INSERT OR UPDATE OR DELETE ON det_pedido FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO det_pedido_h (
            id_historico, cve_det_pedido, importe, cve_pedido, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_pedido_h_seq.NEXTVAL, :NEW.cve_det_pedido, :NEW.importe, :NEW.cve_pedido, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO det_pedido_h (
            id_historico, cve_det_pedido, importe, cve_pedido, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_pedido_h_seq.NEXTVAL, :NEW.cve_det_pedido, :NEW.importe, :NEW.cve_pedido, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO det_pedido_h (
            id_historico, cve_det_pedido, importe, cve_pedido, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_pedido_h_seq.NEXTVAL, :OLD.cve_det_pedido, :OLD.importe, :OLD.cve_pedido, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 27. PAGO
CREATE SEQUENCE pago_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pago_bi
BEFORE INSERT ON pago FOR EACH ROW
BEGIN
    IF :NEW.cve_pago IS NULL THEN
        SELECT pago_seq.NEXTVAL INTO :NEW.cve_pago FROM DUAL;
    END IF;
END;
/
CREATE TABLE pago_h (
    id_historico NUMBER NOT NULL, cve_pago NUMBER NOT NULL, fecha DATE NOT NULL,
    importe NUMBER(12, 2) NOT NULL, medio VARCHAR2(15 CHAR) NOT NULL, estado VARCHAR2(12 CHAR) NOT NULL,
    cve_pedido NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE pago_h ADD CONSTRAINT ck_pago_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_pago_h ON pago_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE pago_h ADD CONSTRAINT pk_pago_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE pago_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_pago_h
AFTER INSERT OR UPDATE OR DELETE ON pago FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO pago_h (
            id_historico, cve_pago, fecha, importe, medio, estado, cve_pedido,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pago_h_seq.NEXTVAL, :NEW.cve_pago, :NEW.fecha, :NEW.importe, :NEW.medio, :NEW.estado, :NEW.cve_pedido,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO pago_h (
            id_historico, cve_pago, fecha, importe, medio, estado, cve_pedido,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pago_h_seq.NEXTVAL, :NEW.cve_pago, :NEW.fecha, :NEW.importe, :NEW.medio, :NEW.estado, :NEW.cve_pedido,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO pago_h (
            id_historico, cve_pago, fecha, importe, medio, estado, cve_pedido,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            pago_h_seq.NEXTVAL, :OLD.cve_pago, :OLD.fecha, :OLD.importe, :OLD.medio, :OLD.estado, :OLD.cve_pedido,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 28. REEMBOLSO
CREATE SEQUENCE reembolso_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_reembolso_bi
BEFORE INSERT ON reembolso FOR EACH ROW
BEGIN
    IF :NEW.cve_reembolso IS NULL THEN
        SELECT reembolso_seq.NEXTVAL INTO :NEW.cve_reembolso FROM DUAL;
    END IF;
END;
/
CREATE TABLE reembolso_h (
    id_historico NUMBER NOT NULL, cve_reembolso NUMBER NOT NULL, fecha DATE NOT NULL,
    importe NUMBER(12, 2) NOT NULL, motivo VARCHAR2(100 CHAR) NOT NULL, estado VARCHAR2(30 CHAR) NOT NULL,
    cve_pago NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE reembolso_h ADD CONSTRAINT ck_reembolso_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_reembolso_h ON reembolso_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE reembolso_h ADD CONSTRAINT pk_reembolso_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE reembolso_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_reembolso_h
AFTER INSERT OR UPDATE OR DELETE ON reembolso FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO reembolso_h (
            id_historico, cve_reembolso, fecha, importe, motivo, estado, cve_pago,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            reembolso_h_seq.NEXTVAL, :NEW.cve_reembolso, :NEW.fecha, :NEW.importe, :NEW.motivo, :NEW.estado, :NEW.cve_pago,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO reembolso_h (
            id_historico, cve_reembolso, fecha, importe, motivo, estado, cve_pago,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            reembolso_h_seq.NEXTVAL, :NEW.cve_reembolso, :NEW.fecha, :NEW.importe, :NEW.motivo, :NEW.estado, :NEW.cve_pago,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO reembolso_h (
            id_historico, cve_reembolso, fecha, importe, motivo, estado, cve_pago,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            reembolso_h_seq.NEXTVAL, :OLD.cve_reembolso, :OLD.fecha, :OLD.importe, :OLD.motivo, :OLD.estado, :OLD.cve_pago,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 29. INTERCAMBIO
CREATE SEQUENCE intercambio_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_intercambio_bi
BEFORE INSERT ON intercambio FOR EACH ROW
BEGIN
    IF :NEW.cve_intercambio IS NULL THEN
        SELECT intercambio_seq.NEXTVAL INTO :NEW.cve_intercambio FROM DUAL;
    END IF;
END;
/
CREATE TABLE intercambio_h (
    id_historico NUMBER NOT NULL, cve_intercambio NUMBER NOT NULL, fecha DATE NOT NULL,
    estado VARCHAR2(30 CHAR) NOT NULL, cve_emisor NUMBER NOT NULL, cve_receptor NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE intercambio_h ADD CONSTRAINT ck_intercambio_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_intercambio_h ON intercambio_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE intercambio_h ADD CONSTRAINT pk_intercambio_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE intercambio_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_intercambio_h
AFTER INSERT OR UPDATE OR DELETE ON intercambio FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO intercambio_h (
            id_historico, cve_intercambio, fecha, estado, cve_emisor, cve_receptor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            intercambio_h_seq.NEXTVAL, :NEW.cve_intercambio, :NEW.fecha, :NEW.estado, :NEW.cve_emisor, :NEW.cve_receptor,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO intercambio_h (
            id_historico, cve_intercambio, fecha, estado, cve_emisor, cve_receptor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            intercambio_h_seq.NEXTVAL, :NEW.cve_intercambio, :NEW.fecha, :NEW.estado, :NEW.cve_emisor, :NEW.cve_receptor,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO intercambio_h (
            id_historico, cve_intercambio, fecha, estado, cve_emisor, cve_receptor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            intercambio_h_seq.NEXTVAL, :OLD.cve_intercambio, :OLD.fecha, :OLD.estado, :OLD.cve_emisor, :OLD.cve_receptor,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 30. VENTA
CREATE SEQUENCE venta_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_venta_bi
BEFORE INSERT ON venta FOR EACH ROW
BEGIN
    IF :NEW.cve_venta IS NULL THEN
        SELECT venta_seq.NEXTVAL INTO :NEW.cve_venta FROM DUAL;
    END IF;
END;
/
CREATE TABLE venta_h (
    id_historico NUMBER NOT NULL, cve_venta NUMBER NOT NULL, fecha DATE NOT NULL,
    cve_anuncio NUMBER NOT NULL, cve_usuario NUMBER NOT NULL, modificado_por VARCHAR2(50 CHAR),
    modificado_en DATE, creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE venta_h ADD CONSTRAINT ck_venta_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_venta_h ON venta_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE venta_h ADD CONSTRAINT pk_venta_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE venta_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_venta_h
AFTER INSERT OR UPDATE OR DELETE ON venta FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO venta_h (
            id_historico, cve_venta, fecha, cve_anuncio, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            venta_h_seq.NEXTVAL, :NEW.cve_venta, :NEW.fecha, :NEW.cve_anuncio, :NEW.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO venta_h (
            id_historico, cve_venta, fecha, cve_anuncio, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            venta_h_seq.NEXTVAL, :NEW.cve_venta, :NEW.fecha, :NEW.cve_anuncio, :NEW.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO venta_h (
            id_historico, cve_venta, fecha, cve_anuncio, cve_usuario,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            venta_h_seq.NEXTVAL, :OLD.cve_venta, :OLD.fecha, :OLD.cve_anuncio, :OLD.cve_usuario,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 31. JUE_DES
CREATE TABLE jue_des_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_desarrollador NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_des_h ADD CONSTRAINT ck_jue_des_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_des_h ON jue_des_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_des_h ADD CONSTRAINT pk_jue_des_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_des_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_des_h
AFTER INSERT OR UPDATE OR DELETE ON jue_des FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_des_h (
            id_historico, cve_juego, cve_desarrollador,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_des_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_desarrollador,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_des_h (
            id_historico, cve_juego, cve_desarrollador,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_des_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_desarrollador,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_des_h (
            id_historico, cve_juego, cve_desarrollador,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_des_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_desarrollador,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 32. JUE_EDI
CREATE TABLE jue_edi_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_editor NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_edi_h ADD CONSTRAINT ck_jue_edi_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_edi_h ON jue_edi_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_edi_h ADD CONSTRAINT pk_jue_edi_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_edi_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_edi_h
AFTER INSERT OR UPDATE OR DELETE ON jue_edi FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_edi_h (
            id_historico, cve_juego, cve_editor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_edi_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_editor,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_edi_h (
            id_historico, cve_juego, cve_editor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_edi_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_editor,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_edi_h (
            id_historico, cve_juego, cve_editor,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_edi_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_editor,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 33. JUE_ETI
CREATE TABLE jue_eti_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_etiqueta NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_eti_h ADD CONSTRAINT ck_jue_eti_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_eti_h ON jue_eti_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_eti_h ADD CONSTRAINT pk_jue_eti_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_eti_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_eti_h
AFTER INSERT OR UPDATE OR DELETE ON jue_eti FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_eti_h (
            id_historico, cve_juego, cve_etiqueta,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_eti_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_etiqueta,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_eti_h (
            id_historico, cve_juego, cve_etiqueta,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_eti_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_etiqueta,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_eti_h (
            id_historico, cve_juego, cve_etiqueta,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_eti_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_etiqueta,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 34. JUE_GEN
CREATE TABLE jue_gen_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_genero NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_gen_h ADD CONSTRAINT ck_jue_gen_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_gen_h ON jue_gen_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_gen_h ADD CONSTRAINT pk_jue_gen_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_gen_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_gen_h
AFTER INSERT OR UPDATE OR DELETE ON jue_gen FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_gen_h (
            id_historico, cve_juego, cve_genero,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_gen_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_genero,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_gen_h (
            id_historico, cve_juego, cve_genero,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_gen_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_genero,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_gen_h (
            id_historico, cve_juego, cve_genero,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_gen_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_genero,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 35. JUE_IDI
CREATE TABLE jue_idi_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_idioma NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_idi_h ADD CONSTRAINT ck_jue_idi_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_idi_h ON jue_idi_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_idi_h ADD CONSTRAINT pk_jue_idi_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_idi_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_idi_h
AFTER INSERT OR UPDATE OR DELETE ON jue_idi FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_idi_h (
            id_historico, cve_juego, cve_idioma,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_idi_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_idioma,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_idi_h (
            id_historico, cve_juego, cve_idioma,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_idi_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_idioma,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_idi_h (
            id_historico, cve_juego, cve_idioma,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_idi_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_idioma,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 36. JUE_PAQ
CREATE TABLE jue_paq_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_paquete NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_paq_h ADD CONSTRAINT ck_jue_paq_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_paq_h ON jue_paq_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_paq_h ADD CONSTRAINT pk_jue_paq_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_paq_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_paq_h
AFTER INSERT OR UPDATE OR DELETE ON jue_paq FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_paq_h (
            id_historico, cve_juego, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_paq_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_paq_h (
            id_historico, cve_juego, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_paq_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_paq_h (
            id_historico, cve_juego, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_paq_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 37. JUE_SIS
CREATE TABLE jue_sis_h (
    id_historico NUMBER NOT NULL, cve_juego NUMBER NOT NULL, cve_sistema NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE jue_sis_h ADD CONSTRAINT ck_jue_sis_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_jue_sis_h ON jue_sis_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE jue_sis_h ADD CONSTRAINT pk_jue_sis_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE jue_sis_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_jue_sis_h
AFTER INSERT OR UPDATE OR DELETE ON jue_sis FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO jue_sis_h (
            id_historico, cve_juego, cve_sistema,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_sis_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_sistema,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO jue_sis_h (
            id_historico, cve_juego, cve_sistema,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_sis_h_seq.NEXTVAL, :NEW.cve_juego, :NEW.cve_sistema,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO jue_sis_h (
            id_historico, cve_juego, cve_sistema,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            jue_sis_h_seq.NEXTVAL, :OLD.cve_juego, :OLD.cve_sistema,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 38. DLC_PAQ
CREATE TABLE dlc_paq_h (
    id_historico NUMBER NOT NULL, cve_dlc NUMBER NOT NULL, cve_paquete NUMBER NOT NULL,
    modificado_por VARCHAR2(50 CHAR), modificado_en DATE, creado_por VARCHAR2(50 CHAR),
    creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE dlc_paq_h ADD CONSTRAINT ck_dlc_paq_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_dlc_paq_h ON dlc_paq_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE dlc_paq_h ADD CONSTRAINT pk_dlc_paq_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE dlc_paq_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_dlc_paq_h
AFTER INSERT OR UPDATE OR DELETE ON dlc_paq FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO dlc_paq_h (
            id_historico, cve_dlc, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_paq_h_seq.NEXTVAL, :NEW.cve_dlc, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO dlc_paq_h (
            id_historico, cve_dlc, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_paq_h_seq.NEXTVAL, :NEW.cve_dlc, :NEW.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO dlc_paq_h (
            id_historico, cve_dlc, cve_paquete,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            dlc_paq_h_seq.NEXTVAL, :OLD.cve_dlc, :OLD.cve_paquete,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/

-- 39. DET_INT
CREATE TABLE det_int_h (
    id_historico NUMBER NOT NULL, cve_intercambio NUMBER NOT NULL, cve_inventario NUMBER NOT NULL,
    lado CHAR(1 CHAR) NOT NULL, modificado_por VARCHAR2(50 CHAR), modificado_en DATE,
    creado_por VARCHAR2(50 CHAR), creado_en DATE, accion VARCHAR2(20 CHAR) NOT NULL
) TABLESPACE DATOS;
ALTER TABLE det_int_h ADD CONSTRAINT ck_det_int_h_id CHECK ( id_historico > 0 );
CREATE INDEX idx_det_int_h ON det_int_h ( id_historico ) TABLESPACE INDX;
ALTER TABLE det_int_h ADD CONSTRAINT pk_det_int_h PRIMARY KEY ( id_historico ) USING INDEX TABLESPACE INDX;
CREATE SEQUENCE det_int_h_seq START WITH 1 INCREMENT BY 1 NOCACHE ORDER;
CREATE OR REPLACE TRIGGER trg_det_int_h
AFTER INSERT OR UPDATE OR DELETE ON det_int FOR EACH ROW
BEGIN
    IF INSERTING THEN
    INSERT INTO det_int_h (
            id_historico, cve_intercambio, cve_inventario, lado,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_int_h_seq.NEXTVAL, :NEW.cve_intercambio, :NEW.cve_inventario, :NEW.lado,
            USER, SYSDATE, USER, SYSDATE, 'INSERT'
        );
    ELSIF UPDATING THEN
    INSERT INTO det_int_h (
            id_historico, cve_intercambio, cve_inventario, lado,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_int_h_seq.NEXTVAL, :NEW.cve_intercambio, :NEW.cve_inventario, :NEW.lado,
            USER, SYSDATE, USER, SYSDATE, 'UPDATE'
        );
    ELSIF DELETING THEN
    INSERT INTO det_int_h (
            id_historico, cve_intercambio, cve_inventario, lado,
            modificado_por, modificado_en, creado_por, creado_en, accion
        ) VALUES (
            det_int_h_seq.NEXTVAL, :OLD.cve_intercambio, :OLD.cve_inventario, :OLD.lado,
            USER, SYSDATE, USER, SYSDATE, 'DELETE'
        );
    END IF;
END;
/


-----------------------------------------
-- Inserciones antes de triggers 
-----------------------------------------


-- 1. PAIS (30 registros)
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (1, 'México', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (2, 'España', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (3, 'Estados Unidos', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (4, 'Canadá', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (5, 'Japón', 'Asia');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (6, 'Alemania', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (7, 'Francia', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (8, 'Reino Unido', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (9, 'Brasil', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (10, 'Corea del Sur', 'Asia');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (11, 'Argentina', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (12, 'Chile', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (13, 'Colombia', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (14, 'Perú', 'América');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (15, 'Italia', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (16, 'Portugal', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (17, 'Países Bajos', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (18, 'Suecia', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (19, 'Suiza', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (20, 'Polonia', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (21, 'Australia', 'Oceanía');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (22, 'Nueva Zelanda', 'Oceanía');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (23, 'India', 'Asia');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (24, 'China', 'Asia');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (25, 'Singapur', 'Asia');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (26, 'Noruega', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (27, 'Dinamarca', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (28, 'Finlandia', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (29, 'Bélgica', 'Europa');
INSERT INTO pais (cve_pais, nombre, region_global) VALUES (30, 'Irlanda', 'Europa');

-- 2. MONEDA (30 registros)
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (1, 'MXN', 'Peso Mexicano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (2, 'EUR', 'Euro');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (3, 'USD', 'Dólar Estadounidense');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (4, 'CAD', 'Dólar Canadiense');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (5, 'JPY', 'Yen Japonés');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (6, 'GBP', 'Libra Esterlina');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (7, 'BRL', 'Real Brasileño');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (8, 'KRW', 'Won Surcoreano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (9, 'CHF', 'Franco Suizo');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (10, 'AUD', 'Dólar Australiano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (11, 'ARS', 'Peso Argentino');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (12, 'CLP', 'Peso Chileno');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (13, 'COP', 'Peso Colombiano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (14, 'PEN', 'Sol Peruano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (15, 'SEK', 'Corona Sueca');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (16, 'NOK', 'Corona Noruega');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (17, 'DKK', 'Corona Danesa');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (18, 'PLN', 'Zloty Polaco');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (19, 'NZD', 'Dólar Neozelandés');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (20, 'INR', 'Rupia India');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (21, 'CNY', 'Yuan Chino');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (22, 'SGD', 'Dólar de Singapur');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (23, 'HKD', 'Dólar de Hong Kong');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (24, 'TWD', 'Nuevo Dólar Taiwanés');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (25, 'ZAR', 'Rand Sudafricano');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (26, 'TRY', 'Lira Turca');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (27, 'AED', 'Dírham de Emiratos');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (28, 'SAR', 'Riyal Saudí');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (29, 'ILS', 'Nuevo Séquel Israelí');
INSERT INTO moneda (cve_moneda, codigo, nombre) VALUES (30, 'THB', 'Baht Tailandés');

-- 3. TIPO_CAMBIO (30 registros)
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (1, 1.0000, 1);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (2, 20.7400, 2);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (3, 19.5000, 3);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (4, 14.2000, 4);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (5, 0.1300, 5);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (6, 24.8000, 6);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (7, 3.4500, 7);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (8, 0.0140, 8);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (9, 22.1000, 9);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (10, 12.8000, 10);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (11, 0.0195, 11);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (12, 0.0205, 12);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (13, 0.0046, 13);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (14, 5.2000, 14);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (15, 1.8200, 15);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (16, 1.7900, 16);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (17, 2.7800, 17);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (18, 4.8500, 18);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (19, 11.6000, 19);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (20, 0.2320, 20);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (21, 2.7100, 21);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (22, 14.5000, 22);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (23, 2.5000, 23);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (24, 0.6100, 24);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (25, 1.0800, 25);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (26, 0.5700, 26);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (27, 5.3100, 27);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (28, 5.2000, 28);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (29, 5.3500, 29);
INSERT INTO tipo_cambio (cve_tipo_cambio, factor_mxn, cve_moneda) VALUES (30, 0.5600, 30);

-- 4. PERSONA (30 registros)
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (1, 'Daniel', 'Salazar', 'Mendez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (2, 'Carlos', 'Gomez', 'Ruiz');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (3, 'Laura', 'Torres', 'Sanz');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (4, 'Marco', 'Delgado', 'Rios');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (5, 'Bruno', 'Pacheco', 'Soto');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (6, 'Hector', 'Ibarra', 'Luna');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (7, 'Sofia', 'Hernandez', 'Lara');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (8, 'Diego', 'Ramirez', 'Vargas');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (9, 'Elena', 'Morales', 'Pena');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (10, 'Mateo', 'Navarro', 'Castro');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (11, 'Valeria', 'Silva', 'Mendoza');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (12, 'Andres', 'Rojas', 'Ortega');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (13, 'Camila', 'Vega', 'Flores');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (14, 'Sebastian', 'Cruz', 'Reyes');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (15, 'Lucia', 'Conti', 'Rossi');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (16, 'Tiago', 'Almeida', 'Santos');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (17, 'Bram', 'De Vries', 'Bakker');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (18, 'Astrid', 'Lindqvist', 'Berg');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (19, 'Lukas', 'Keller', 'Weber');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (20, 'Kacper', 'Nowak', 'Kowalski');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (21, 'Liam', 'Murphy', 'Wilson');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (22, 'Chloe', 'Taylor', 'Brown');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (23, 'Aarav', 'Sharma', 'Patel');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (24, 'Wei', 'Chen', 'Wang');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (25, 'Ethan', 'Tan', 'Lim');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (26, 'Soren', 'Hansen', 'Larsen');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (27, 'Freja', 'Jensen', 'Nielsen');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (28, 'Mikko', 'Virtanen', 'Korhonen');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (29, 'Noah', 'Peeters', 'Janssens');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (30, 'Aoife', 'Byrne', 'Kelly');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (31, 'Alex', 'Rivera', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (32, 'Mariana', 'Lopez', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (33, 'Daniel', 'Garcia', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (34, 'Fernanda', 'Torres', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (35, 'Ricardo', 'Ruiz', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (36, 'Paola', 'Mendoza', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (37, 'Emiliano', 'Cruz', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (38, 'Regina', 'Flores', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (39, 'Santiago', 'Reyes', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (40, 'Natalia', 'Vargas', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (41, 'Rodrigo', 'Castro', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (42, 'Ximena', 'Ramos', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (43, 'Leonardo', 'Ortiz', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (44, 'Valentina', 'Silva', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (45, 'Gabriel', 'Romero', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (46, 'Andrea', 'Moreno', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (47, 'Adrian', 'Serrano', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (48, 'Claudia', 'Martin', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (49, 'Ryan', 'Miller', 'Lopez');
INSERT INTO persona (cve_persona, nombre, paterno, materno) VALUES (50, 'Emma', 'Wilson', 'Lopez');

-- 5. DESARROLLADOR (30 registros)
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (1, 'https://valvesoftware.com', 'Valve');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (2, 'https://riotgames.com', 'Riot Games');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (3, 'https://epicgames.com', 'Epic Games');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (4, 'https://cdprojektred.com', 'CD Projekt Red');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (5, 'https://ubisoft.com', 'Ubisoft');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (6, 'https://ea.com', 'Electronic Arts');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (7, 'https://nintendo.com', 'Nintendo');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (8, 'https://bethesda.net', 'Bethesda');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (9, 'https://capcom.com', 'Capcom');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (10, 'https://square-enix.com', 'Square Enix');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (11, 'https://fromsoftware.jp', 'FromSoftware');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (12, 'https://rockstargames.com', 'Rockstar Games');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (13, 'https://blizzard.com', 'Blizzard Entertainment');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (14, 'https://bungie.net', 'Bungie');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (15, 'https://larian.com', 'Larian Studios');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (16, 'https://remedygames.com', 'Remedy Entertainment');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (17, 'https://insomniac.games', 'Insomniac Games');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (18, 'https://naughtydog.com', 'Naughty Dog');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (19, 'https://santamonica.playstation.com', 'Santa Monica Studio');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (20, 'https://guerrilla-games.com', 'Guerrilla Games');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (21, 'https://kojimaproductions.jp', 'Kojima Productions');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (22, 'https://idsoftware.com', 'id Software');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (23, 'https://respawn.com', 'Respawn Entertainment');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (24, 'https://obsidian.net', 'Obsidian Entertainment');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (25, 'https://bioware.com', 'BioWare');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (26, 'https://sega.com', 'Sega Studios');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (27, 'https://konami.com', 'Konami Digital');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (28, 'https://bandainamcoent.com', 'Bandai Namco Studios');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (29, 'https://paradoxinteractive.com', 'Paradox Development');
INSERT INTO desarrollador (cve_desarrollador, sitio_web, nombre) VALUES (30, 'https://supergiantgames.com', 'Supergiant Games');

-- 6. EDITOR (30 registros)
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (1, 5000000.00, 'Valve Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (2, 8000000.00, 'Riot Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (3, 12000000.00, 'Epic Games Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (4, 4500000.00, 'CD Projekt');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (5, 7500000.00, 'Ubisoft Entertainment');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (6, 15000000.00, 'EA Sports');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (7, 20000000.00, 'Nintendo Media');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (8, 6000000.00, 'Bethesda Softworks');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (9, 3500000.00, 'Capcom USA');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (10, 9000000.00, 'Square Enix Europe');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (11, 11000000.00, 'Bandai Namco Entertainment');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (12, 25000000.00, 'Take-Two Interactive');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (13, 18000000.00, 'Activision Blizzard');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (14, 14000000.00, 'Sony Interactive');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (15, 4200000.00, 'Larian Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (16, 3800000.00, '505 Games');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (17, 6700000.00, 'PlayStation Studios');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (18, 9500000.00, 'SIE Worldwide');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (19, 8900000.00, 'SIE America');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (20, 7200000.00, 'SIE Europe');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (21, 5400000.00, 'Kojima Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (22, 13000000.00, 'ZeniMax Media');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (23, 16500000.00, 'Electronic Arts Global');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (24, 19000000.00, 'Xbox Game Studios');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (25, 11500000.00, 'EA Originals');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (26, 8400000.00, 'Sega Europe');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (27, 6100000.00, 'Konami Holdings');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (28, 7900000.00, 'Namco Bandai Partners');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (29, 4900000.00, 'Paradox Publishing');
INSERT INTO editor (cve_editor, presupuesto, nombre) VALUES (30, 2800000.00, 'Supergiant Indie');

-- 7. GENERO (30 registros)
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (1, 'Acción', 'Juegos de disparos, combate y reflejos rápidos');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (2, 'Aventura', 'Juegos de exploración e historia inmersiva');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (3, 'RPG', 'Juegos de rol con progresión de personajes y estadísticas');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (4, 'Estrategia', 'Juegos de táctica militar, gestión y planificación');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (5, 'Deportes', 'Simuladores deportivos de fútbol, carreras y baloncesto');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (6, 'Terror', 'Juegos de suspenso, horror psicológico y supervivencia');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (7, 'Simulación', 'Juegos de simulación de vida, vehículos y ciudades');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (8, 'Puzzle', 'Juegos de acertijos, ingenio y lógica');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (9, 'Lucha', 'Juegos de combate 1 contra 1 en arena');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (10, 'Carreras', 'Competiciones automovilísticas de velocidad y circuitos');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (11, 'Plataformas', 'Saltos de precisión y superación de obstáculos');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (12, 'Supervivencia', 'Recolección de recursos y gestión de entorno hostil');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (13, 'Sigilo', 'Infiltración táctica evitando detección enemiga');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (14, 'Mundo Abierto', 'Mapas extensos con libertad de exploración');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (15, 'MOBA', 'Batallas por equipos en arenas con líneas y torres');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (16, 'Battle Royale', 'Supervivencia masiva hasta el último jugador en pie');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (17, 'Cartas', 'Construcción de mazos y duelos por turnos');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (18, 'Ritmo', 'Sincronización musical y pulsaciones precisas');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (19, 'Construcción', 'Diseño de bases, ciudades e infraestructura');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (20, 'Ciencia Ficción', 'Ambientación futurista, espacial y tecnológica');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (21, 'Fantasía', 'Mundos mágicos, mitología y criaturas épicas');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (22, 'Cooperativo', 'Campañas diseñadas para jugar en escuadrón');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (23, 'Competitivo', 'Torneos y partidas clasificatorias de alto nivel');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (24, 'Arcade', 'Jugabilidad directa de partidas cortas y puntuación');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (25, 'Novela Visual', 'Narrativa interactiva con toma de decisiones');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (26, 'Táctico', 'Combate por escuadrones con posicionamiento estratégico');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (27, 'Exploración', 'Descubrimiento de secretos y cartografía');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (28, 'Sandbox', 'Creatividad libre sin objetivos lineales');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (29, 'Roguelike', 'Niveles procedurales con progresión por intentos');
INSERT INTO genero (cve_genero, nombre, descripcion) VALUES (30, 'Misterio', 'Investigación deductiva y resolución de enigmas');

-- 8. IDIOMA (30 registros)
INSERT INTO idioma (cve_idioma, nombre) VALUES (1, 'Español');
INSERT INTO idioma (cve_idioma, nombre) VALUES (2, 'Inglés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (3, 'Francés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (4, 'Alemán');
INSERT INTO idioma (cve_idioma, nombre) VALUES (5, 'Japonés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (6, 'Portugués');
INSERT INTO idioma (cve_idioma, nombre) VALUES (7, 'Italiano');
INSERT INTO idioma (cve_idioma, nombre) VALUES (8, 'Coreano');
INSERT INTO idioma (cve_idioma, nombre) VALUES (9, 'Ruso');
INSERT INTO idioma (cve_idioma, nombre) VALUES (10, 'Chino Mandarín');
INSERT INTO idioma (cve_idioma, nombre) VALUES (11, 'Polaco');
INSERT INTO idioma (cve_idioma, nombre) VALUES (12, 'Neerlandés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (13, 'Sueco');
INSERT INTO idioma (cve_idioma, nombre) VALUES (14, 'Noruego');
INSERT INTO idioma (cve_idioma, nombre) VALUES (15, 'Danés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (16, 'Finés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (17, 'Turco');
INSERT INTO idioma (cve_idioma, nombre) VALUES (18, 'Árabe');
INSERT INTO idioma (cve_idioma, nombre) VALUES (19, 'Hindi');
INSERT INTO idioma (cve_idioma, nombre) VALUES (20, 'Tailandés');
INSERT INTO idioma (cve_idioma, nombre) VALUES (21, 'Vietnamita');
INSERT INTO idioma (cve_idioma, nombre) VALUES (22, 'Indonesio');
INSERT INTO idioma (cve_idioma, nombre) VALUES (23, 'Checo');
INSERT INTO idioma (cve_idioma, nombre) VALUES (24, 'Húngaro');
INSERT INTO idioma (cve_idioma, nombre) VALUES (25, 'Rumano');
INSERT INTO idioma (cve_idioma, nombre) VALUES (26, 'Griego');
INSERT INTO idioma (cve_idioma, nombre) VALUES (27, 'Hebreo');
INSERT INTO idioma (cve_idioma, nombre) VALUES (28, 'Ucraniano');
INSERT INTO idioma (cve_idioma, nombre) VALUES (29, 'Catalán');
INSERT INTO idioma (cve_idioma, nombre) VALUES (30, 'Chino Tradicional');

-- 9. ETIQUETA (30 registros)
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (1, 'Multijugador', 'Modos de juego para múltiples usuarios en línea');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (2, 'Cooperativo', 'Modo cooperativo en equipo contra la máquina');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (3, 'Mundo Abierto', 'Exploración libre de mapas de gran extensión');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (4, 'Competitivo', 'Enfocado en ligas clasificatorias y ranking MMR');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (5, 'Casual', 'Partidas rápidas sin compromiso competitivo');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (6, 'VR Ready', 'Soporte completo para cascos de realidad virtual');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (7, 'Crossplay', 'Juego cruzado entre PC y consolas');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (8, 'Un Jugador', 'Experiencia narrativa individual en solitario');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (9, 'Pixel Art', 'Estética retro basada en sprites de píxeles');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (10, 'Banda Sonora', 'Incluye música original orquestada premiada');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (11, 'Soporte Control', 'Compatibilidad total con mandos y gamepads');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (12, 'Guardado Nube', 'Sincronización automática de partidas en la nube');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (13, 'Logros MeiMei', 'Sistema integrado de trofeos y desafíos');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (14, 'Mercado Activo', 'Permite intercambio y venta de objetos');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (15, 'Chat de Voz', 'Comunicación de audio integrada en escuadrón');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (16, 'Taller Mods', 'Soporte para contenido creado por la comunidad');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (17, 'Ray Tracing', 'Iluminación avanzada con trazado de rayos');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (18, 'Ultrawide', 'Soporte nativo para monitores panorámicos');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (19, 'Acceso Anticipado', 'Título en desarrollo activo con retroalimentación');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (20, 'Indie', 'Producción independiente de estudio pequeño');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (21, 'Difícil', 'Alta curva de aprendizaje y desafío exigente');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (22, 'Atmosférico', 'Ambientación sonora y visual inmersiva');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (23, 'Ciberpunk', 'Estética futurista de alta tecnología');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (24, 'Medieval', 'Ambientación histórica o fantástica de época');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (25, 'Espacial', 'Exploración y combate en el espacio exterior');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (26, 'Primera Persona', 'Perspectiva subjetiva desde los ojos del personaje');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (27, 'Tercera Persona', 'Cámara situada detrás del personaje');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (28, 'Por Turnos', 'Combate planificado en fases alternas');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (29, 'Tiempo Real', 'Acción continua sin pausas de turno');
INSERT INTO etiqueta (cve_etiqueta, nombre, descripcion) VALUES (30, 'eSports', 'Título oficial de ligas profesionales');

-- 10. SISTEMA (30 registros)
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (1, 'Windows 11', '64-bit Build 22000');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (2, 'Windows 10', '64-bit Versión 21H2');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (3, 'Ubuntu Linux', '22.04 LTS Kernel 5.15');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (4, 'macOS Sonoma', '14.0 Apple Silicon');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (5, 'SteamOS', '3.5 Arch Based');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (6, 'Debian Linux', '12 Bookworm 64-bit');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (7, 'Fedora Linux', '39 Workstation');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (8, 'Windows Server', '2022 Datacenter');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (9, 'macOS Ventura', '13.5 Intel/ARM');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (10, 'Arch Linux', 'Rolling Release x86_64');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (11, 'macOS Sequoia', '15.0 Apple Silicon');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (12, 'Ubuntu 24.04', '24.04 LTS Noble Numbat');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (13, 'Linux Mint', '21.3 Virginia 64-bit');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (14, 'Pop!_OS', '22.04 LTS NVIDIA');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (15, 'Manjaro Linux', '23.1 Vulcan x86_64');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (16, 'openSUSE Tumbleweed', 'Rolling Snapshot 2026');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (17, 'Red Hat Enterprise', '9.3 x86_64');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (18, 'Rocky Linux', '9.3 Blue Onyx');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (19, 'Windows 11 Pro', '23H2 Build 22631');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (20, 'Windows 10 LTSC', '21H2 Enterprise');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (21, 'macOS Monterey', '12.7 Universal');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (22, 'SteamOS Holo', '3.6 Deck Verified');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (23, 'Bazzite Linux', '40 Gaming Edition');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (24, 'Nobara Linux', '39 Official');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (25, 'Garuda Linux', 'Dragonized Gaming');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (26, 'EndeavourOS', 'Galileo Neo');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (27, 'Zorin OS', '17.1 Core 64-bit');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (28, 'Elementary OS', '7.1 Horus');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (29, 'Gentoo Linux', 'Profile 23.0');
INSERT INTO sistema (cve_sistema, nombre, version_minima) VALUES (30, 'NixOS', '24.05 Uakari');

-- 11. JUEGO (30 registros)
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (1, 'Half-Life 3', 'Juego de ciencia ficción y combate dimensional', DATE '2026-01-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (2, 'Portal Revolutions', 'Juego de puzzles de portales y física cuántica', DATE '2026-01-20', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (3, 'Counter-Strike 2', 'Shooter táctico competitivo 5 contra 5', DATE '2026-02-01', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (4, 'Dota 2 Reborn', 'Estrategia en arena de combate multijugador MOBA', DATE '2026-02-10', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (5, 'Cyberpunk Odyssey', 'RPG futurista en megalópolis distópica nocturna', DATE '2026-02-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (6, 'The Witcher Realm', 'Aventura fantástica medieval de brujos y monstruos', DATE '2026-03-01', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (7, 'Valorant Tactics', 'Shooter de héroes con habilidades y precisión', DATE '2026-03-10', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (8, 'League of Heroes', 'Batallas estratégicas de campeones por líneas', DATE '2026-03-20', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (9, 'Apex Champions', 'Battle royale frenético con movimiento fluido', DATE '2026-04-01', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (10, 'Starfield Extended', 'Exploración galáctica interestelar y naves espaciales', DATE '2026-04-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (11, 'Elden Ring Shadow', 'RPG de acción oscuro en tierras intermedias', DATE '2026-04-20', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (12, 'Grand Theft Online', 'Mundo abierto criminal con golpes cooperativos', DATE '2026-04-25', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (13, 'Overwatch Arena', 'Combate por equipos 5v5 con héroes futuristas', DATE '2026-05-01', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (14, 'Destiny Guardians', 'Shooter espacial cooperativo con incursiones', DATE '2026-05-05', 'GRATUITO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (15, 'Baldurs Gate III', 'Rol táctico por turnos basado en calabozos', DATE '2026-05-10', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (16, 'Alan Wake Night', 'Terror psicológico narrativo en bosque oscuro', DATE '2026-05-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (17, 'Spider-Man Morales', 'Aventura acrobática de superhéroes en ciudad', DATE '2026-05-20', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (18, 'The Last Survival', 'Supervivencia postapocalíptica narrativa', DATE '2026-05-25', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (19, 'God of Ragnarok', 'Acción mitológica nórdica de combate cuerpo a cuerpo', DATE '2026-06-01', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (20, 'Horizon Forbidden', 'Caza de máquinas en mundo postapocalíptico', DATE '2026-06-05', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (21, 'Death Stranding 2', 'Conexión de ciudades aisladas en entorno hostil', DATE '2026-06-10', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (22, 'Doom Eternal Dark', 'Shooter frenético contra hordas demoníacas', DATE '2026-06-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (23, 'Titanfall Frontier', 'Combate rápido de pilotos y titanes mecánicos', DATE '2026-06-20', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (24, 'Fallout New Vegas 2', 'Rol postnuclear con decisiones ramificadas', DATE '2026-06-25', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (25, 'Mass Effect Galaxy', 'Ópera espacial de rol y exploración estelar', DATE '2026-07-01', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (26, 'Persona Royal 6', 'RPG juvenil por turnos en Tokio moderno', DATE '2026-07-05', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (27, 'Silent Hill Remake', 'Horror de supervivencia en pueblo brumoso', DATE '2026-07-10', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (28, 'Tekken Arena 8', 'Torneo de lucha 3D competitivo', DATE '2026-07-15', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (29, 'Stellaris Galaxy', 'Gran estrategia espacial 4X en tiempo real', DATE '2026-07-20', 'PAGO');
INSERT INTO juego (cve_juego, nombre, descripcion, fecha, modalidad) VALUES (30, 'Hades Underworld', 'Roguelike de acción rápida en el inframundo', DATE '2026-07-25', 'PAGO');

-- 12. DLC (30 registros)
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (1, 'Half-Life 3: Episode 1', DATE '2026-05-01', 1);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (2, 'Portal: Test Chambers Pack', DATE '2026-05-10', 2);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (3, 'CS2: Operation Shattered', DATE '2026-05-15', 3);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (4, 'Dota 2: Compendium 2026', DATE '2026-06-01', 4);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (5, 'Cyberpunk: Phantom Liberty 2', DATE '2026-06-15', 5);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (6, 'The Witcher: Blood Legacy', DATE '2026-07-01', 6);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (7, 'Valorant: Battlepass Champions', DATE '2026-07-10', 7);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (8, 'League: Worlds Pass 2026', DATE '2026-08-01', 8);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (9, 'Apex: Season 24 Deluxe', DATE '2026-08-15', 9);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (10, 'Starfield: Shattered Space 2', DATE '2026-09-01', 10);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (11, 'Elden Ring: Erdtree Expansion', DATE '2026-09-05', 11);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (12, 'GTA Online: Heist Diamond', DATE '2026-09-10', 12);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (13, 'Overwatch: Invasion Missions', DATE '2026-09-15', 13);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (14, 'Destiny: Final Shape Raid', DATE '2026-09-20', 14);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (15, 'Baldurs Gate: Avernus Quest', DATE '2026-09-25', 15);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (16, 'Alan Wake: Lake House', DATE '2026-10-01', 16);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (17, 'Spider-Man: City Never Sleeps', DATE '2026-10-05', 17);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (18, 'The Last: Left Behind Remaster', DATE '2026-10-10', 18);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (19, 'God of Ragnarok: Valhalla', DATE '2026-10-15', 19);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (20, 'Horizon: Burning Shores', DATE '2026-10-20', 20);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (21, 'Death Stranding: Directors Pack', DATE '2026-10-25', 21);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (22, 'Doom: Ancient Gods Part 3', DATE '2026-11-01', 22);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (23, 'Titanfall: Monarch Reign', DATE '2026-11-05', 23);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (24, 'Fallout: Old World Blues 2', DATE '2026-11-10', 24);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (25, 'Mass Effect: Citadel Return', DATE '2026-11-15', 25);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (26, 'Persona 6: Velvet Trials', DATE '2026-11-20', 26);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (27, 'Silent Hill: Born From Wish', DATE '2026-11-25', 27);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (28, 'Tekken 8: Season Pass 2', DATE '2026-12-01', 28);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (29, 'Stellaris: Galactic Paragons', DATE '2026-12-05', 29);
INSERT INTO dlc (cve_dlc, nombre, fecha, cve_juego) VALUES (30, 'Hades: Olympus Expansion', DATE '2026-12-10', 30);

-- 13. PAQUETE (30 registros)
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (1, 'Half-Life 3 Complete Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (2, 'Valve Portal Pack Deluxe', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (3, 'Counter-Strike 2 Prime Status', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (4, 'Dota 2 Starter Bundle', 'GRATUITO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (5, 'Cyberpunk Definitive Bundle', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (6, 'The Witcher Epic Trilogy', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (7, 'Valorant Elite Agent Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (8, 'League of Legends All-Stars Pack', 'GRATUITO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (9, 'Apex Legends Champions Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (10, 'Starfield Premium Space Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (11, 'Elden Ring Collector Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (12, 'GTA Online Criminal Starter', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (13, 'Overwatch Hero Bundle', 'GRATUITO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (14, 'Destiny Legacy Collection', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (15, 'Baldurs Gate Deluxe Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (16, 'Alan Wake Complete Bundle', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (17, 'Spider-Man Ultimate Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (18, 'The Last Survival Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (19, 'God of Ragnarok Digital Deluxe', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (20, 'Horizon Complete Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (21, 'Death Stranding 2 Gold', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (22, 'Doom Slayer Anthology', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (23, 'Titanfall Ultimate Bundle', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (24, 'Fallout Mojave Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (25, 'Mass Effect Legendary Bundle', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (26, 'Persona 6 Phantom Edition', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (27, 'Silent Hill Deluxe Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (28, 'Tekken 8 Ultimate Fighters', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (29, 'Stellaris Ascension Pack', 'PAGO');
INSERT INTO paquete (cve_paquete, nombre, modalidad) VALUES (30, 'Hades Soundtrack Bundle', 'PAGO');

-- 14. OBJETO (30 registros)
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (1, 'Skin Legendaria Gravity Gun', 'S', 1);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (2, 'Portal Gun Dorada', 'S', 2);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (3, 'AWP Dragon Lore 2026', 'S', 3);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (4, 'Arcana Fantasma Inmortal', 'S', 4);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (5, 'Chaqueta Samurai Neón', 'N', 5);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (6, 'Espada de Plata de Kaer Morhen', 'N', 6);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (7, 'Vandal Prime V2', 'S', 7);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (8, 'Skin Prestigio Ahri 2026', 'N', 8);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (9, 'Heirloom Kunai Wraith Carmesí', 'S', 9);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (10, 'Traje Espacial Constellation Gold', 'N', 10);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (11, 'Espada Luna Oscura', 'S', 11);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (12, 'Deportivo Pegassi Zentorno', 'N', 12);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (13, 'Aspecto Mítico Genji Cibernético', 'S', 13);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (14, 'Cañón de Mano Gjallarhorn', 'N', 14);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (15, 'Dado Astral de Obsidiana', 'S', 15);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (16, 'Linterna de Luz Eterna', 'N', 16);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (17, 'Traje Simbionte Clásico', 'N', 17);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (18, 'Mochila de Superviviente', 'N', 18);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (19, 'Hacha Leviatán Rúnica', 'N', 19);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (20, 'Arco de Cazadora Nora', 'N', 20);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (21, 'Exoesqueleto Todo Terreno', 'N', 21);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (22, 'Armadura Pretor Carmesí', 'S', 22);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (23, 'Chasis Titán Vanguardia', 'S', 23);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (24, 'Armadura Ranger NCR', 'N', 24);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (25, 'Rifle N7 Valiant', 'N', 25);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (26, 'Máscara Fantasma Dorada', 'S', 26);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (27, 'Radio Portátil Estática', 'N', 27);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (28, 'Aura de Combate Eléctrica', 'S', 28);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (29, 'Emblema Imperial Estelar', 'S', 29);
INSERT INTO objeto (cve_objeto, nombre, negociable, cve_juego) VALUES (30, 'Lanza Eterna de Aquiles', 'N', 30);

-- 15. OFERTA (30 registros)
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (1, 'Rebajas de Primavera 2026', DATE '2026-03-01', DATE '2026-03-15');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (2, 'Especial Fin de Semana Valve', DATE '2026-03-20', DATE '2026-03-23');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (3, 'Festival de Acción MeiMei', DATE '2026-04-01', DATE '2026-04-07');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (4, 'Rebajas de Pascua 2026', DATE '2026-04-10', DATE '2026-04-20');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (5, 'Festival de RPG y Fantasía', DATE '2026-05-01', DATE '2026-05-10');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (6, 'Especial Lanzamiento Cyberpunk', DATE '2026-05-15', DATE '2026-05-25');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (7, 'Rebajas de Verano MeiMei', DATE '2026-06-20', DATE '2026-07-05');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (8, 'Festival de Shooters Competitivos', DATE '2026-07-15', DATE '2026-07-22');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (9, 'Festival de Juegos Indie', DATE '2026-08-01', DATE '2026-08-10');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (10, 'Rebajas de Regreso a Clases', DATE '2026-08-20', DATE '2026-08-31');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (11, 'Semana de Terror MeiMei', DATE '2026-10-25', DATE '2026-11-02');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (12, 'Rebajas de Otoño 2026', DATE '2026-11-20', DATE '2026-11-30');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (13, 'Rebajas de Invierno 2026', DATE '2026-12-18', DATE '2027-01-04');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (14, 'Festival de Estrategia Táctica', DATE '2026-09-05', DATE '2026-09-12');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (15, 'Especial Ciencia Ficción', DATE '2026-09-15', DATE '2026-09-22');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (16, 'Semana de Simulación y Deportes', DATE '2026-10-01', DATE '2026-10-08');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (17, 'Festival de Mundo Abierto', DATE '2026-10-10', DATE '2026-10-17');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (18, 'Especial Aniversario MeiMei', DATE '2026-11-05', DATE '2026-11-12');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (19, 'Fin de Semana de Lucha', DATE '2026-02-12', DATE '2026-02-15');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (20, 'Festival de Puzzles y Lógica', DATE '2026-02-20', DATE '2026-02-27');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (21, 'Especial Estudios Japoneses', DATE '2026-04-22', DATE '2026-04-29');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (22, 'Semana Cooperativa en Línea', DATE '2026-05-26', DATE '2026-06-02');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (23, 'Festival de Carreras y Velocidad', DATE '2026-06-08', DATE '2026-06-15');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (24, 'Especial Realidad Virtual', DATE '2026-07-24', DATE '2026-07-31');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (25, 'Semana de Supervivencia', DATE '2026-08-11', DATE '2026-08-18');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (26, 'Festival de Sigilo e Infiltración', DATE '2026-09-23', DATE '2026-09-30');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (27, 'Especial Juegos de Cartas', DATE '2026-10-18', DATE '2026-10-24');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (28, 'Semana de eSports Mundiales', DATE '2026-11-13', DATE '2026-11-19');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (29, 'Especial Roguelike y Mazmorras', DATE '2026-12-01', DATE '2026-12-08');
INSERT INTO oferta (cve_oferta, nombre, inicio, fin) VALUES (30, 'Ofertas Relámpago Año Nuevo', DATE '2026-12-28', DATE '2027-01-02');

-- 16. EMPLEADO (30 registros)
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (1, 'EMP-001', 'DBA Principal', 1);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (2, 'EMP-002', 'Auditor Financiero', 2);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (3, 'EMP-003', 'Líder de Soporte', 3);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (4, 'EMP-004', 'Gestor de Catálogos', 4);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (5, 'EMP-005', 'Ingeniero de Software', 5);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (6, 'EMP-006', 'Moderador de Comunidad', 6);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (7, 'EMP-007', 'Especialista en Seguridad', 7);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (8, 'EMP-008', 'Analista de Infraestructura', 8);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (9, 'EMP-009', 'Coordinador de Pagos', 9);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (10, 'EMP-010', 'Diseñador de Plataforma', 10);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (11, 'EMP-011', 'Arquitecto Cloud', 11);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (12, 'EMP-012', 'Ingeniero de Redes', 12);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (13, 'EMP-013', 'Especialista QA', 13);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (14, 'EMP-014', 'Analista de Datos', 14);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (15, 'EMP-015', 'Gestor de Operaciones', 15);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (16, 'EMP-016', 'Soporte Nivel 2', 16);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (17, 'EMP-017', 'Ingeniero DevOps', 17);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (18, 'EMP-018', 'Especialista Anti-Cheat', 18);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (19, 'EMP-019', 'Administrador Linux', 19);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (20, 'EMP-020', 'Desarrollador Backend', 20);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (21, 'EMP-021', 'Desarrollador Frontend', 21);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (22, 'EMP-022', 'Product Manager', 22);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (23, 'EMP-023', 'Analista de Riesgos', 23);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (24, 'EMP-024', 'Ingeniero de Grafos', 24);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (25, 'EMP-025', 'Especialista en UX', 25);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (26, 'EMP-026', 'Coordinador Regional', 26);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (27, 'EMP-027', 'Auditor de Licencias', 27);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (28, 'EMP-028', 'Especialista en Facturación', 28);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (29, 'EMP-029', 'Ingeniero de Telemetría', 29);
INSERT INTO empleado (cve_empleado, num_empleado, puesto, cve_persona) VALUES (30, 'EMP-030', 'Director Técnico', 30);

-- 17. USUARIO (30 registros)
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (1, 'DanSalazar', 'daniel@mail.com', DATE '2026-02-01', 1, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (2, 'CharlieMex', 'carlos@mail.com', DATE '2026-02-10', 2, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (3, 'LauraEsp', 'laura@mail.com', DATE '2026-03-01', 3, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (4, 'mdelgado', 'mdelgado@mail.com', DATE '2026-03-05', 4, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (5, 'BrunoP', 'bruno@mail.com', DATE '2026-03-10', 5, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (6, 'HectorIL', 'hector@mail.com', DATE '2026-03-12', 6, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (7, 'SofiMadrid', 'sofi@mail.com', DATE '2026-03-15', 7, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (8, 'DiegoUSA', 'diego@mail.com', DATE '2026-03-20', 8, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (9, 'ElenaQuebec', 'elena@mail.com', DATE '2026-03-25', 9, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (10, 'MateoTokyo', 'mateo@mail.com', DATE '2026-03-28', 10, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (11, 'ValeriaArg', 'valeria@mail.com', DATE '2026-04-01', 11, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (12, 'AndresChile', 'andres@mail.com', DATE '2026-04-02', 12, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (13, 'CamilaCol', 'camila@mail.com', DATE '2026-04-03', 13, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (14, 'SebasPeru', 'sebasp@mail.com', DATE '2026-04-04', 14, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (15, 'LuciaRoma', 'lucia@mail.com', DATE '2026-04-05', 15, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (16, 'TiagoLisboa', 'tiago@mail.com', DATE '2026-04-06', 16, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (17, 'BramNL', 'bram@mail.com', DATE '2026-04-07', 17, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (18, 'AstridSwe', 'astrid@mail.com', DATE '2026-04-08', 18, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (19, 'LukasSwiss', 'lukas@mail.com', DATE '2026-04-09', 19, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (20, 'KacperPol', 'kacper@mail.com', DATE '2026-04-10', 20, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (21, 'LiamAus', 'liam@mail.com', DATE '2026-04-11', 21, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (22, 'ChloeNZ', 'chloe@mail.com', DATE '2026-04-12', 22, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (23, 'AaravInd', 'aarav@mail.com', DATE '2026-04-13', 23, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (24, 'WeiBeijing', 'wei@mail.com', DATE '2026-04-14', 24, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (25, 'EthanSG', 'ethan@mail.com', DATE '2026-04-15', 25, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (26, 'SorenNor', 'soren@mail.com', DATE '2026-04-16', 26, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (27, 'FrejaDen', 'freja@mail.com', DATE '2026-04-17', 27, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (28, 'MikkoFin', 'mikko@mail.com', DATE '2026-04-18', 28, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (29, 'NoahBel', 'noah@mail.com', DATE '2026-04-19', 29, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (30, 'AoifeIre', 'aoife@mail.com', DATE '2026-04-20', 30, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (31, 'AlexRivera', 'usuario31@example.com', DATE '2026-11-12', 31, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (32, 'MarianaLopez', 'usuario32@example.com', DATE '2026-11-12', 32, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (33, 'DanielGarcia', 'usuario33@example.com', DATE '2026-11-12', 33, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (34, 'FernandaTorres', 'usuario34@example.com', DATE '2026-11-12', 34, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (35, 'RicardoRuiz', 'usuario35@example.com', DATE '2026-11-12', 35, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (36, 'PaolaMendoza', 'usuario36@example.com', DATE '2026-11-12', 36, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (37, 'EmilianoCruz', 'usuario37@example.com', DATE '2026-11-12', 37, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (38, 'ReginaFlores', 'usuario38@example.com', DATE '2026-11-12', 38, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (39, 'SantiagoReyes', 'usuario39@example.com', DATE '2026-11-12', 39, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (40, 'NataliaVargas', 'usuario40@example.com', DATE '2026-11-12', 40, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (41, 'RodrigoCastro', 'usuario41@example.com', DATE '2026-11-12', 41, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (42, 'XimenaRamos', 'usuario42@example.com', DATE '2026-11-12', 42, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (43, 'LeonardoOrtiz', 'usuario43@example.com', DATE '2026-11-12', 43, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (44, 'ValentinaSilva', 'usuario44@example.com', DATE '2026-11-12', 44, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (45, 'GabrielRomero', 'usuario45@example.com', DATE '2026-11-12', 45, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (46, 'AndreaMoreno', 'usuario46@example.com', DATE '2026-11-12', 46, 1);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (47, 'AdrianSerrano', 'usuario47@example.com', DATE '2026-11-12', 47, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (48, 'ClaudiaMartin', 'usuario48@example.com', DATE '2026-11-12', 48, 2);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (49, 'RyanMiller', 'usuario49@example.com', DATE '2026-11-12', 49, 3);
INSERT INTO usuario (cve_usuario, alias, email, fecha_alta, cve_persona, cve_pais) VALUES (50, 'EmmaWilson', 'usuario50@example.com', DATE '2026-11-12', 50, 3);

-- 18. CARTERA (30 registros)
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (1, 1500.00, 1, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (2, 800.00, 2, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (3, 200.00, 3, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (4, 2500.00, 4, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (5, 3100.00, 5, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (6, 1200.00, 6, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (7, 150.00, 7, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (8, 450.00, 8, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (9, 442.86, 9, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (10, 2000.00, 10, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (11, 500.00, 11, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (12, 631.58, 12, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (13, 571.43, 13, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (14, 1842.11, 14, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (15, 180.00, 15, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (16, 220.00, 16, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (17, 310.00, 17, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (18, 1727.27, 18, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (19, 8888.89, 19, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (20, 2926.83, 20, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (21, 335.48, 21, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (22, 282.35, 22, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (23, 1058.82, 23, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (24, 3055.56, 24, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (25, 288.89, 25, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (26, 1553.57, 26, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (27, 2084.51, 27, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (28, 260.00, 28, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (29, 195.00, 29, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (30, 340.00, 30, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (31, 1000, 31, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (32, 1000, 32, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (33, 1000, 33, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (34, 1000, 34, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (35, 1000, 35, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (36, 1000, 36, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (37, 1000, 37, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (38, 1000, 38, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (39, 1000, 39, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (40, 1000, 40, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (41, 1000, 41, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (42, 1000, 42, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (43, 1000, 43, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (44, 1000, 44, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (45, 1000, 45, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (46, 1000, 46, 1);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (47, 100, 47, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (48, 100, 48, 2);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (49, 100, 49, 3);
INSERT INTO cartera (cve_cartera, saldo, cve_usuario, cve_moneda) VALUES (50, 100, 50, 3);

-- 19. MOV_CARTERA (30 registros)
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (1, DATE '2026-03-01', 'RECARGA', 500.00, 'Depósito con tarjeta de crédito', 1);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (2, DATE '2026-03-02', 'COMPRA', 350.00, 'Compra en tienda de juegos', 1);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (3, DATE '2026-03-05', 'RECARGA', 800.00, 'Transferencia bancaria SPEI', 2);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (4, DATE '2026-03-06', 'VENTA_MERCADO', 200.00, 'Ingreso por venta de skin', 2);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (5, DATE '2026-03-10', 'RECARGA', 50.00, 'Recarga con PayPal', 3);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (6, DATE '2026-03-11', 'COMPRA', 30.00, 'Adquisición de pase de batalla', 3);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (7, DATE '2026-03-15', 'RECARGA', 1000.00, 'Abono de saldo mensual', 4);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (8, DATE '2026-03-16', 'COMPRA', 899.00, 'Compra de paquete Cyberpunk', 5);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (9, DATE '2026-03-18', 'VENTA_MERCADO', 120.00, 'Venta de artículo en mercado', 6);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (10, DATE '2026-03-20', 'RECARGA', 100.00, 'Depósito en cuenta', 7);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (11, DATE '2026-03-21', 'RECARGA', 250.00, 'Recarga tarjeta débito', 8);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (12, DATE '2026-03-22', 'RECARGA', 300.00, 'Abono bancario', 9);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (13, DATE '2026-03-23', 'RECARGA', 5000.00, 'Depósito en efectivo', 10);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (14, DATE '2026-03-24', 'RECARGA', 10000.00, 'Transferencia local', 11);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (15, DATE '2026-03-25', 'RECARGA', 15000.00, 'Recarga web', 12);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (16, DATE '2026-03-26', 'RECARGA', 50000.00, 'Abono electrónico', 13);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (17, DATE '2026-03-27', 'RECARGA', 150.00, 'Recarga con tarjeta', 14);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (18, DATE '2026-03-28', 'RECARGA', 90.00, 'Transferencia SEPA', 15);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (19, DATE '2026-03-29', 'RECARGA', 110.00, 'Recarga PayPal', 16);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (20, DATE '2026-03-30', 'RECARGA', 160.00, 'Depósito iDEAL', 17);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (21, DATE '2026-04-01', 'RECARGA', 450.00, 'Abono Swish', 18);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (22, DATE '2026-04-02', 'RECARGA', 200.00, 'Transferencia bancaria', 19);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (23, DATE '2026-04-03', 'RECARGA', 300.00, 'Recarga BLIK', 20);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (24, DATE '2026-04-04', 'RECARGA', 260.00, 'Depósito tarjeta', 21);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (25, DATE '2026-04-05', 'RECARGA', 240.00, 'Abono electrónico', 22);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (26, DATE '2026-04-06', 'RECARGA', 2200.00, 'Recarga UPI', 23);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (27, DATE '2026-04-07', 'RECARGA', 550.00, 'Abono digital', 24);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (28, DATE '2026-04-08', 'RECARGA', 195.00, 'Recarga PayNow', 25);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (29, DATE '2026-04-09', 'RECARGA', 435.00, 'Transferencia Vipps', 26);
INSERT INTO mov_cartera (cve_mov, fecha, tipo, importe, concepto, cve_cartera) VALUES (30, DATE '2026-04-10', 'RECARGA', 370.00, 'Recarga MobilePay', 27);

-- 20. INVENTARIO (30 registros; deja clave 11 libre para la prueba válida de España)
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (1, DATE '2026-03-05', 1, 1);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (2, DATE '2026-03-06', 2, 1);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (3, DATE '2026-03-07', 3, 2);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (4, DATE '2026-03-08', 4, 3);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (5, DATE '2026-03-09', 5, 4);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (6, DATE '2026-03-10', 6, 5);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (7, DATE '2026-03-11', 7, 7);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (8, DATE '2026-03-12', 8, 8);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (9, DATE '2026-03-13', 9, 9);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (10, DATE '2026-03-14', 10, 10);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (12, DATE '2026-03-15', 11, 11);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (13, DATE '2026-03-16', 12, 12);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (14, DATE '2026-03-17', 13, 13);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (15, DATE '2026-03-18', 14, 14);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (16, DATE '2026-03-19', 15, 15);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (17, DATE '2026-03-20', 16, 16);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (18, DATE '2026-03-21', 17, 17);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (19, DATE '2026-03-22', 18, 18);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (20, DATE '2026-03-23', 19, 19);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (21, DATE '2026-03-24', 20, 20);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (22, DATE '2026-03-25', 21, 21);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (23, DATE '2026-03-26', 22, 22);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (24, DATE '2026-03-27', 23, 23);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (25, DATE '2026-03-28', 24, 24);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (26, DATE '2026-03-29', 25, 25);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (27, DATE '2026-03-30', 26, 26);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (28, DATE '2026-03-31', 27, 27);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (29, DATE '2026-04-01', 28, 28);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (30, DATE '2026-04-02', 29, 29);
INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (31, DATE '2026-04-03', 30, 30);

-- 21. LICENCIA (30 registros)
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (1, DATE '2026-03-01', 'COMPRA', 'ACTIVA', 1, 1);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (2, DATE '2026-03-02', 'COMPRA', 'ACTIVA', 2, 2);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (3, DATE '2026-03-03', 'CLAVE', 'ACTIVA', 3, 3);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (4, DATE '2026-03-04', 'GRATUITO', 'ACTIVA', 4, 4);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (5, DATE '2026-03-05', 'COMPRA', 'ACTIVA', 5, 5);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (6, DATE '2026-03-06', 'REGALO', 'ACTIVA', 6, 6);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (7, DATE '2026-03-07', 'COMPRA', 'ACTIVA', 7, 7);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (8, DATE '2026-03-08', 'GRATUITO', 'ACTIVA', 8, 8);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (9, DATE '2026-03-09', 'COMPRA', 'ACTIVA', 9, 9);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (10, DATE '2026-03-10', 'COMPRA', 'REVOCADA', 10, 10);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (11, DATE '2026-03-11', 'COMPRA', 'ACTIVA', 11, 11);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (12, DATE '2026-03-12', 'COMPRA', 'ACTIVA', 12, 12);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (13, DATE '2026-03-13', 'GRATUITO', 'ACTIVA', 13, 13);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (14, DATE '2026-03-14', 'COMPRA', 'ACTIVA', 14, 14);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (15, DATE '2026-03-15', 'COMPRA', 'ACTIVA', 15, 15);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (16, DATE '2026-03-16', 'CLAVE', 'ACTIVA', 16, 16);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (17, DATE '2026-03-17', 'COMPRA', 'ACTIVA', 17, 17);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (18, DATE '2026-03-18', 'REGALO', 'ACTIVA', 18, 18);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (19, DATE '2026-03-19', 'COMPRA', 'ACTIVA', 19, 19);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (20, DATE '2026-03-20', 'COMPRA', 'ACTIVA', 20, 20);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (21, DATE '2026-03-21', 'COMPRA', 'ACTIVA', 21, 21);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (22, DATE '2026-03-22', 'COMPRA', 'ACTIVA', 22, 22);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (23, DATE '2026-03-23', 'CLAVE', 'ACTIVA', 23, 23);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (24, DATE '2026-03-24', 'COMPRA', 'ACTIVA', 24, 24);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (25, DATE '2026-03-25', 'COMPRA', 'ACTIVA', 25, 25);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (26, DATE '2026-03-26', 'REGALO', 'ACTIVA', 26, 26);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (27, DATE '2026-03-27', 'COMPRA', 'ACTIVA', 27, 27);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (28, DATE '2026-03-28', 'COMPRA', 'ACTIVA', 28, 28);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (29, DATE '2026-03-29', 'COMPRA', 'ACTIVA', 29, 29);
INSERT INTO licencia (cve_licencia, fecha, origen, estado, cve_usuario, cve_paquete) VALUES (30, DATE '2026-03-30', 'COMPRA', 'ACTIVA', 30, 30);

-- 22. PEDIDO (30 registros; deja claves 11 y 12 libres para las pruebas posteriores del script)
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (1, DATE '2026-03-15', 'PAGADO', 1, 1);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (2, DATE '2026-03-16', 'PAGADO', 1, 2);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (3, DATE '2026-03-17', 'PAGADO', 2, 3);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (4, DATE '2026-03-18', 'PAGADO', 1, 4);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (5, DATE '2026-03-19', 'PAGADO', 1, 5);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (6, DATE '2026-03-20', 'PAGADO', 2, 7);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (7, DATE '2026-03-21', 'PAGADO', 3, 8);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (8, DATE '2026-03-22', 'PENDIENTE', 5, 10);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (9, DATE '2026-03-23', 'CANCELADO', 1, 1);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (10, DATE '2026-03-24', 'PAGADO', 2, 3);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (13, DATE '2026-03-25', 'PAGADO', 11, 11);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (14, DATE '2026-03-26', 'PAGADO', 12, 12);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (15, DATE '2026-03-27', 'PAGADO', 13, 13);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (16, DATE '2026-03-28', 'PAGADO', 14, 14);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (17, DATE '2026-03-29', 'PAGADO', 2, 15);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (18, DATE '2026-03-30', 'PAGADO', 2, 16);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (19, DATE '2026-03-31', 'PAGADO', 2, 17);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (20, DATE '2026-04-01', 'PAGADO', 15, 18);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (21, DATE '2026-04-02', 'PAGADO', 9, 19);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (22, DATE '2026-04-03', 'PAGADO', 18, 20);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (23, DATE '2026-04-04', 'PAGADO', 10, 21);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (24, DATE '2026-04-05', 'PAGADO', 19, 22);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (25, DATE '2026-04-06', 'PAGADO', 20, 23);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (26, DATE '2026-04-07', 'PAGADO', 21, 24);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (27, DATE '2026-04-08', 'PAGADO', 22, 25);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (28, DATE '2026-04-09', 'PENDIENTE', 16, 26);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (29, DATE '2026-04-10', 'PAGADO', 17, 27);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (30, DATE '2026-04-11', 'PAGADO', 2, 28);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (31, DATE '2026-04-12', 'CANCELADO', 2, 29);
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (32, DATE '2026-04-13', 'PAGADO', 2, 30);

-- 23. DET_PEDIDO (30 registros)
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (1, 1200.00, 1, 1);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (2, 650.00, 2, 2);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (3, 45.00, 3, 3);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (4, 850.00, 4, 5);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (5, 950.00, 5, 6);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (6, 60.00, 6, 7);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (7, 70.00, 7, 9);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (8, 7500.00, 8, 10);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (9, 500.00, 9, 2);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (10, 35.00, 10, 1);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (11, 45000.00, 13, 11);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (12, 32000.00, 14, 12);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (13, 150000.00, 15, 13);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (14, 210.00, 16, 14);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (15, 59.99, 17, 15);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (16, 49.99, 18, 16);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (17, 69.99, 19, 17);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (18, 650.00, 20, 18);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (19, 75.00, 21, 19);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (20, 249.00, 22, 20);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (21, 95.00, 23, 21);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (22, 105.00, 24, 22);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (23, 3999.00, 25, 23);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (24, 348.00, 26, 24);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (25, 79.90, 27, 25);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (26, 699.00, 28, 26);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (27, 450.00, 29, 27);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (28, 69.99, 30, 28);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (29, 39.99, 31, 29);
INSERT INTO det_pedido (cve_det_pedido, importe, cve_pedido, cve_paquete) VALUES (30, 29.99, 32, 30);

-- 24. PAGO (30 registros)
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (1, DATE '2026-03-15', 1200.00, 'TARJETA', 'APROBADO', 1);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (2, DATE '2026-03-16', 650.00, 'CARTERA', 'APROBADO', 2);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (3, DATE '2026-03-17', 45.00, 'TARJETA', 'APROBADO', 3);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (4, DATE '2026-03-18', 850.00, 'TRANSFERENCIA', 'APROBADO', 4);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (5, DATE '2026-03-19', 950.00, 'TARJETA', 'APROBADO', 5);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (6, DATE '2026-03-20', 60.00, 'TARJETA', 'APROBADO', 6);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (7, DATE '2026-03-21', 70.00, 'CARTERA', 'APROBADO', 7);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (8, DATE '2026-03-22', 7500.00, 'TARJETA', 'RECHAZADO', 8);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (9, DATE '2026-03-23', 500.00, 'TRANSFERENCIA', 'RECHAZADO', 9);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (10, DATE '2026-03-24', 35.00, 'TARJETA', 'APROBADO', 10);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (11, DATE '2026-03-25', 45000.00, 'TARJETA', 'APROBADO', 13);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (12, DATE '2026-03-26', 32000.00, 'CARTERA', 'APROBADO', 14);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (13, DATE '2026-03-27', 150000.00, 'TRANSFERENCIA', 'APROBADO', 15);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (14, DATE '2026-03-28', 210.00, 'TARJETA', 'APROBADO', 16);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (15, DATE '2026-03-29', 59.99, 'CARTERA', 'APROBADO', 17);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (16, DATE '2026-03-30', 49.99, 'TARJETA', 'APROBADO', 18);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (17, DATE '2026-03-31', 69.99, 'TRANSFERENCIA', 'APROBADO', 19);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (18, DATE '2026-04-01', 650.00, 'TARJETA', 'APROBADO', 20);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (19, DATE '2026-04-02', 75.00, 'CARTERA', 'APROBADO', 21);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (20, DATE '2026-04-03', 249.00, 'TARJETA', 'APROBADO', 22);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (21, DATE '2026-04-04', 95.00, 'TRANSFERENCIA', 'APROBADO', 23);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (22, DATE '2026-04-05', 105.00, 'TARJETA', 'APROBADO', 24);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (23, DATE '2026-04-06', 3999.00, 'CARTERA', 'APROBADO', 25);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (24, DATE '2026-04-07', 348.00, 'TARJETA', 'APROBADO', 26);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (25, DATE '2026-04-08', 79.90, 'TRANSFERENCIA', 'APROBADO', 27);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (26, DATE '2026-04-09', 699.00, 'TARJETA', 'RECHAZADO', 28);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (27, DATE '2026-04-10', 450.00, 'CARTERA', 'APROBADO', 29);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (28, DATE '2026-04-11', 69.99, 'TARJETA', 'APROBADO', 30);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (29, DATE '2026-04-12', 39.99, 'TRANSFERENCIA', 'RECHAZADO', 31);
INSERT INTO pago (cve_pago, fecha, importe, medio, estado, cve_pedido) VALUES (30, DATE '2026-04-13', 29.99, 'TARJETA', 'APROBADO', 32);

-- 25. REEMBOLSO (30 registros)
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (1, DATE '2026-03-16', 200.00, 'Falla técnica de compatibilidad', 'APROBADO', 1);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (2, DATE '2026-03-18', 650.00, 'Compra duplicada por error', 'APROBADO', 2);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (3, DATE '2026-03-19', 15.00, 'Rendimiento deficiente en FPS', 'APROBADO', 3);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (4, DATE '2026-03-20', 100.00, 'Error en clave de producto', 'APROBADO', 4);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (5, DATE '2026-03-21', 50.00, 'Incompatibilidad de hardware', 'RECHAZADO', 5);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (6, DATE '2026-03-22', 60.00, 'Juego no inicia en sistema', 'APROBADO', 6);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (7, DATE '2026-03-23', 20.00, 'Cobro incorrecto de promoción', 'APROBADO', 7);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (8, DATE '2026-03-24', 500.00, 'Transacción rechazada previamente', 'RECHAZADO', 8);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (9, DATE '2026-03-25', 100.00, 'Cancelación de orden', 'RECHAZADO', 9);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (10, DATE '2026-03-26', 10.00, 'Descuento no aplicado', 'APROBADO', 10);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (11, DATE '2026-03-27', 5000.00, 'Ajuste de precio regional', 'APROBADO', 11);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (12, DATE '2026-03-28', 4000.00, 'Error en región de activación', 'APROBADO', 12);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (13, DATE '2026-03-29', 15000.00, 'Solicitud dentro de 2 horas', 'APROBADO', 13);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (14, DATE '2026-03-30', 30.00, 'Contenido adicional no entregado', 'APROBADO', 14);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (15, DATE '2026-03-31', 10.00, 'Falla en servidor de juego', 'RECHAZADO', 15);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (16, DATE '2026-04-01', 15.00, 'Compra accidental', 'APROBADO', 16);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (17, DATE '2026-04-02', 20.00, 'Requisito de sistema no cumplido', 'APROBADO', 17);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (18, DATE '2026-04-03', 65.00, 'Latencia elevada en región', 'APROBADO', 18);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (19, DATE '2026-04-04', 15.00, 'Error de idioma en paquete', 'APROBADO', 19);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (20, DATE '2026-04-05', 49.00, 'Duplicidad de licencia', 'APROBADO', 20);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (21, DATE '2026-04-06', 15.00, 'Ajuste promocional', 'RECHAZADO', 21);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (22, DATE '2026-04-07', 25.00, 'Devolución parcial', 'APROBADO', 22);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (23, DATE '2026-04-08', 500.00, 'Problema con tarjeta gráfica', 'APROBADO', 23);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (24, DATE '2026-04-09', 48.00, 'Reembolso a cartera', 'APROBADO', 24);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (25, DATE '2026-04-10', 19.90, 'Incompatibilidad de control', 'APROBADO', 25);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (26, DATE '2026-04-11', 100.00, 'Pago no procesado', 'RECHAZADO', 26);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (27, DATE '2026-04-12', 50.00, 'Error de cobro', 'APROBADO', 27);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (28, DATE '2026-04-13', 10.00, 'Descuento de temporada', 'APROBADO', 28);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (29, DATE '2026-04-14', 39.99, 'Orden cancelada', 'RECHAZADO', 29);
INSERT INTO reembolso (cve_reembolso, fecha, importe, motivo, estado, cve_pago) VALUES (30, DATE '2026-04-15', 9.99, 'Ajuste de saldo', 'APROBADO', 30);

-- 26. ANUNCIO (30 registros; deja claves 11 y 12 libres para las pruebas posteriores del script)
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (1, 350.00, DATE '2026-03-10', 'ACTIVO', 1, 1, 1);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (2, 500.00, DATE '2026-03-11', 'ACTIVO', 1, 2, 2);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (3, 45.00, DATE '2026-03-12', 'ACTIVO', 2, 3, 3);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (4, 750.00, DATE '2026-03-13', 'ACTIVO', 1, 4, 4);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (5, 890.00, DATE '2026-03-14', 'ACTIVO', 1, 5, 5);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (6, 120.00, DATE '2026-03-15', 'ACTIVO', 1, 6, 6);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (7, 30.00, DATE '2026-03-16', 'ACTIVO', 2, 7, 7);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (8, 25.00, DATE '2026-03-17', 'ACTIVO', 3, 8, 8);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (9, 450.00, DATE '2026-03-18', 'ACTIVO', 1, 9, 9);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (10, 1800.00, DATE '2026-03-19', 'VENDIDO', 1, 10, 10);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (13, 2500.00, DATE '2026-03-20', 'ACTIVO', 11, 11, 12);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (14, 1900.00, DATE '2026-03-21', 'ACTIVO', 12, 12, 13);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (15, 18000.00, DATE '2026-03-22', 'ACTIVO', 13, 13, 14);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (16, 45.00, DATE '2026-03-23', 'ACTIVO', 14, 14, 15);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (17, 22.00, DATE '2026-03-24', 'ACTIVO', 2, 15, 16);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (18, 19.00, DATE '2026-03-25', 'ACTIVO', 2, 16, 17);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (19, 34.00, DATE '2026-03-26', 'ACTIVO', 2, 17, 18);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (20, 150.00, DATE '2026-03-27', 'ACTIVO', 15, 18, 19);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (21, 28.00, DATE '2026-03-28', 'ACTIVO', 9, 19, 20);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (22, 85.00, DATE '2026-03-29', 'ACTIVO', 18, 20, 21);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (23, 40.00, DATE '2026-03-30', 'ACTIVO', 10, 21, 22);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (24, 52.00, DATE '2026-03-31', 'ACTIVO', 19, 22, 23);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (25, 650.00, DATE '2026-04-01', 'ACTIVO', 20, 23, 24);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (26, 120.00, DATE '2026-04-02', 'ACTIVO', 21, 24, 25);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (27, 38.00, DATE '2026-04-03', 'ACTIVO', 22, 25, 26);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (28, 140.00, DATE '2026-04-04', 'ACTIVO', 16, 26, 27);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (29, 95.00, DATE '2026-04-05', 'ACTIVO', 17, 27, 28);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (30, 18.00, DATE '2026-04-06', 'ACTIVO', 2, 28, 29);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (31, 24.00, DATE '2026-04-07', 'CANCELADO', 2, 29, 30);
INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (32, 31.00, DATE '2026-04-08', 'VENDIDO', 2, 30, 31);

-- 27. VENTA (30 registros)
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (1, DATE '2026-03-20', 1, 2);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (2, DATE '2026-03-21', 2, 1);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (3, DATE '2026-03-22', 3, 7);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (4, DATE '2026-03-23', 4, 5);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (5, DATE '2026-03-24', 5, 4);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (6, DATE '2026-03-25', 6, 8);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (7, DATE '2026-03-26', 7, 3);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (8, DATE '2026-03-27', 8, 9);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (9, DATE '2026-03-28', 9, 10);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (10, DATE '2026-03-29', 10, 1);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (11, DATE '2026-03-30', 13, 12);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (12, DATE '2026-03-31', 14, 11);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (13, DATE '2026-04-01', 15, 14);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (14, DATE '2026-04-02', 16, 13);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (15, DATE '2026-04-03', 17, 16);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (16, DATE '2026-04-04', 18, 15);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (17, DATE '2026-04-05', 19, 18);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (18, DATE '2026-04-06', 20, 17);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (19, DATE '2026-04-07', 21, 20);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (20, DATE '2026-04-08', 22, 19);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (21, DATE '2026-04-09', 23, 22);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (22, DATE '2026-04-10', 24, 21);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (23, DATE '2026-04-11', 25, 24);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (24, DATE '2026-04-12', 26, 23);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (25, DATE '2026-04-13', 27, 26);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (26, DATE '2026-04-14', 28, 25);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (27, DATE '2026-04-15', 29, 28);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (28, DATE '2026-04-16', 30, 27);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (29, DATE '2026-04-17', 31, 30);
INSERT INTO venta (cve_venta, fecha, cve_anuncio, cve_usuario) VALUES (30, DATE '2026-04-18', 32, 29);

-- 28. INTERCAMBIO (30 registros)
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (1, DATE '2026-03-15', 'ACEPTADO', 1, 2);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (2, DATE '2026-03-16', 'ACEPTADO', 2, 3);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (3, DATE '2026-03-17', 'PENDIENTE', 3, 4);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (4, DATE '2026-03-18', 'RECHAZADO', 4, 5);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (5, DATE '2026-03-19', 'ACEPTADO', 5, 6);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (6, DATE '2026-03-20', 'ACEPTADO', 6, 7);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (7, DATE '2026-03-21', 'PENDIENTE', 7, 8);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (8, DATE '2026-03-22', 'ACEPTADO', 8, 9);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (9, DATE '2026-03-23', 'RECHAZADO', 9, 10);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (10, DATE '2026-03-24', 'ACEPTADO', 10, 1);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (11, DATE '2026-03-25', 'ACEPTADO', 11, 12);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (12, DATE '2026-03-26', 'ACEPTADO', 12, 13);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (13, DATE '2026-03-27', 'PENDIENTE', 13, 14);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (14, DATE '2026-03-28', 'ACEPTADO', 14, 15);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (15, DATE '2026-03-29', 'ACEPTADO', 15, 16);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (16, DATE '2026-03-30', 'RECHAZADO', 16, 17);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (17, DATE '2026-03-31', 'ACEPTADO', 17, 18);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (18, DATE '2026-04-01', 'ACEPTADO', 18, 19);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (19, DATE '2026-04-02', 'PENDIENTE', 19, 20);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (20, DATE '2026-04-03', 'ACEPTADO', 20, 21);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (21, DATE '2026-04-04', 'ACEPTADO', 21, 22);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (22, DATE '2026-04-05', 'ACEPTADO', 22, 23);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (23, DATE '2026-04-06', 'RECHAZADO', 23, 24);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (24, DATE '2026-04-07', 'ACEPTADO', 24, 25);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (25, DATE '2026-04-08', 'ACEPTADO', 25, 26);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (26, DATE '2026-04-09', 'PENDIENTE', 26, 27);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (27, DATE '2026-04-10', 'ACEPTADO', 27, 28);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (28, DATE '2026-04-11', 'ACEPTADO', 28, 29);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (29, DATE '2026-04-12', 'ACEPTADO', 29, 30);
INSERT INTO intercambio (cve_intercambio, fecha, estado, cve_emisor, cve_receptor) VALUES (30, DATE '2026-04-13', 'ACEPTADO', 30, 1);

-- 29. DET_INT (30 registros)
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (1, 1, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (2, 2, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (3, 3, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (4, 4, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (5, 5, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (6, 6, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (7, 7, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (8, 8, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (9, 9, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (10, 10, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (11, 12, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (12, 13, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (13, 14, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (14, 15, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (15, 16, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (16, 17, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (17, 18, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (18, 19, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (19, 20, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (20, 21, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (21, 22, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (22, 23, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (23, 24, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (24, 25, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (25, 26, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (26, 27, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (27, 28, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (28, 29, 'R');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (29, 30, 'E');
INSERT INTO det_int (cve_intercambio, cve_inventario, lado) VALUES (30, 31, 'R');

-- 30. PRECIO (30 registros)
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (1, 1200.00, 1, 1, 1);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (2, 60.00, 2, 2, 1);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (3, 650.00, 1, 1, 2);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (4, 35.00, 2, 2, 2);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (5, 300.00, 1, 1, 3);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (6, 0.00, 1, 1, 4);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (7, 850.00, 1, 1, 5);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (8, 950.00, 1, 1, 6);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (9, 55.00, 2, 2, 7);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (10, 0.00, 1, 1, 8);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (11, 59.99, 3, 3, 9);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (12, 64.28, 3, 3, 10);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (13, 1199.00, 1, 1, 11);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (14, 599.00, 1, 1, 12);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (15, 0.00, 1, 1, 13);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (16, 499.00, 1, 1, 14);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (17, 1099.00, 1, 1, 15);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (18, 799.00, 1, 1, 16);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (19, 1299.00, 1, 1, 17);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (20, 899.00, 1, 1, 18);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (21, 1399.00, 1, 1, 19);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (22, 999.00, 1, 1, 20);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (23, 1249.00, 1, 1, 21);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (24, 749.00, 1, 1, 22);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (25, 449.00, 1, 1, 23);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (26, 399.00, 1, 1, 24);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (27, 849.00, 1, 1, 25);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (28, 1149.00, 1, 1, 26);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (29, 1049.00, 1, 1, 27);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (30, 1199.00, 1, 1, 28);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (31, 1157.89, 1, 1, 7);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (32, 1199.80, 1, 1, 9);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (33, 1285.57, 1, 1, 10);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (34, 899.00, 1, 1, 29);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (35, 199.00, 1, 1, 30);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (36, 14.25, 2, 2, 3);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (37, 0.00, 2, 2, 4);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (38, 40.38, 2, 2, 5);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (39, 45.13, 2, 2, 6);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (40, 0.00, 2, 2, 8);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (41, 56.99, 2, 2, 9);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (42, 61.06, 2, 2, 10);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (43, 56.95, 2, 2, 11);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (44, 28.45, 2, 2, 12);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (45, 0.00, 2, 2, 13);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (46, 23.70, 2, 2, 14);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (47, 52.20, 2, 2, 15);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (48, 37.95, 2, 2, 16);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (49, 61.70, 2, 2, 17);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (50, 42.70, 2, 2, 18);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (51, 66.45, 2, 2, 19);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (52, 47.45, 2, 2, 20);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (53, 59.33, 2, 2, 21);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (54, 35.58, 2, 2, 22);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (55, 21.33, 2, 2, 23);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (56, 18.95, 2, 2, 24);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (57, 40.33, 2, 2, 25);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (58, 54.58, 2, 2, 26);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (59, 49.83, 2, 2, 27);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (60, 56.95, 2, 2, 28);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (61, 42.70, 2, 2, 29);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (62, 9.45, 2, 2, 30);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (63, 60.00, 3, 3, 1);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (64, 32.50, 3, 3, 2);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (65, 15.00, 3, 3, 3);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (66, 0.00, 3, 3, 4);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (67, 42.50, 3, 3, 5);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (68, 47.50, 3, 3, 6);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (69, 57.89, 3, 3, 7);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (70, 0.00, 3, 3, 8);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (71, 59.95, 3, 3, 11);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (72, 29.95, 3, 3, 12);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (73, 0.00, 3, 3, 13);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (74, 24.95, 3, 3, 14);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (75, 54.95, 3, 3, 15);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (76, 39.95, 3, 3, 16);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (77, 64.95, 3, 3, 17);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (78, 44.95, 3, 3, 18);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (79, 69.95, 3, 3, 19);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (80, 49.95, 3, 3, 20);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (81, 62.45, 3, 3, 21);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (82, 37.45, 3, 3, 22);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (83, 22.45, 3, 3, 23);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (84, 19.95, 3, 3, 24);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (85, 42.45, 3, 3, 25);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (86, 57.45, 3, 3, 26);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (87, 52.45, 3, 3, 27);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (88, 59.95, 3, 3, 28);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (89, 44.95, 3, 3, 29);
INSERT INTO precio (cve_precio, importe, cve_pais, cve_moneda, cve_paquete) VALUES (90, 9.95, 3, 3, 30);






























-- 31. OFERTA_PAQ (30 registros)
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (1, 20.00, 1, 1);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (2, 15.00, 1, 2);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (3, 25.00, 2, 1);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (4, 30.00, 3, 3);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (5, 40.00, 4, 5);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (6, 50.00, 5, 6);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (7, 10.00, 6, 7);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (8, 20.00, 7, 9);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (9, 35.00, 8, 10);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (10, 15.00, 9, 2);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (11, 25.00, 10, 11);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (12, 30.00, 11, 12);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (13, 15.00, 12, 13);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (14, 45.00, 13, 14);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (15, 20.00, 14, 15);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (16, 35.00, 15, 16);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (17, 25.00, 16, 17);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (18, 50.00, 17, 18);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (19, 10.00, 18, 19);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (20, 40.00, 19, 20);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (21, 30.00, 20, 21);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (22, 60.00, 21, 22);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (23, 75.00, 22, 23);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (24, 50.00, 23, 24);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (25, 65.00, 24, 25);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (26, 20.00, 25, 26);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (27, 25.00, 26, 27);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (28, 30.00, 27, 28);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (29, 45.00, 28, 29);
INSERT INTO oferta_paq (cve_oferta_paq, porcentaje, cve_oferta, cve_paquete) VALUES (30, 50.00, 29, 30);

-- 32. JUE_DES (30 registros)
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (1, 1);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (2, 1);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (3, 1);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (4, 1);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (5, 4);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (6, 4);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (7, 2);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (8, 2);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (9, 6);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (10, 8);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (11, 11);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (12, 12);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (13, 13);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (14, 14);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (15, 15);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (16, 16);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (17, 17);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (18, 18);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (19, 19);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (20, 20);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (21, 21);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (22, 22);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (23, 23);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (24, 24);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (25, 25);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (26, 26);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (27, 27);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (28, 28);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (29, 29);
INSERT INTO jue_des (cve_juego, cve_desarrollador) VALUES (30, 30);

-- 33. JUE_EDI (30 registros)
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (1, 1);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (2, 1);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (3, 1);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (4, 1);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (5, 4);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (6, 4);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (7, 2);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (8, 2);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (9, 6);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (10, 8);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (11, 11);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (12, 12);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (13, 13);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (14, 14);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (15, 15);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (16, 16);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (17, 17);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (18, 18);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (19, 19);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (20, 20);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (21, 21);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (22, 22);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (23, 23);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (24, 24);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (25, 25);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (26, 26);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (27, 27);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (28, 28);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (29, 29);
INSERT INTO jue_edi (cve_juego, cve_editor) VALUES (30, 30);

-- 34. JUE_ETI (30 registros)
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (1, 1);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (2, 2);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (3, 4);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (4, 4);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (5, 3);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (6, 8);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (7, 4);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (8, 1);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (9, 7);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (10, 3);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (11, 21);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (12, 1);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (13, 30);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (14, 2);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (15, 28);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (16, 22);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (17, 11);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (18, 8);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (19, 27);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (20, 3);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (21, 25);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (22, 26);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (23, 1);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (24, 3);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (25, 25);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (26, 28);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (27, 22);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (28, 30);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (29, 29);
INSERT INTO jue_eti (cve_juego, cve_etiqueta) VALUES (30, 20);

-- 35. JUE_GEN (30 registros)
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (1, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (2, 8);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (3, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (4, 4);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (5, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (6, 2);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (7, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (8, 4);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (9, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (10, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (11, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (12, 14);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (13, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (14, 20);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (15, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (16, 6);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (17, 2);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (18, 12);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (19, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (20, 14);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (21, 2);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (22, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (23, 1);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (24, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (25, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (26, 3);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (27, 6);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (28, 9);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (29, 4);
INSERT INTO jue_gen (cve_juego, cve_genero) VALUES (30, 29);

-- 36. JUE_IDI (30 registros)
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (1, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (2, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (3, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (4, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (5, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (6, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (7, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (8, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (9, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (10, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (11, 5);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (12, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (13, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (14, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (15, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (16, 16);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (17, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (18, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (19, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (20, 12);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (21, 5);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (22, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (23, 1);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (24, 2);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (25, 3);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (26, 5);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (27, 5);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (28, 5);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (29, 13);
INSERT INTO jue_idi (cve_juego, cve_idioma) VALUES (30, 2);

-- 37. JUE_PAQ (30 registros)
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (1, 1);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (2, 2);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (3, 3);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (4, 4);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (5, 5);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (6, 6);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (7, 7);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (8, 8);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (9, 9);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (10, 10);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (11, 11);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (12, 12);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (13, 13);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (14, 14);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (15, 15);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (16, 16);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (17, 17);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (18, 18);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (19, 19);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (20, 20);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (21, 21);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (22, 22);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (23, 23);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (24, 24);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (25, 25);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (26, 26);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (27, 27);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (28, 28);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (29, 29);
INSERT INTO jue_paq (cve_juego, cve_paquete) VALUES (30, 30);

-- 38. JUE_SIS (30 registros)
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (1, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (2, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (3, 2);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (4, 3);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (5, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (6, 5);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (7, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (8, 2);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (9, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (10, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (11, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (12, 2);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (13, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (14, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (15, 4);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (16, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (17, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (18, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (19, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (20, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (21, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (22, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (23, 2);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (24, 2);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (25, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (26, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (27, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (28, 1);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (29, 3);
INSERT INTO jue_sis (cve_juego, cve_sistema) VALUES (30, 4);

-- 39. DLC_PAQ (30 registros)
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (1, 1);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (2, 2);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (3, 3);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (4, 4);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (5, 5);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (6, 6);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (7, 7);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (8, 8);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (9, 9);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (10, 10);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (11, 11);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (12, 12);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (13, 13);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (14, 14);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (15, 15);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (16, 16);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (17, 17);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (18, 18);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (19, 19);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (20, 20);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (21, 21);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (22, 22);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (23, 23);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (24, 24);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (25, 25);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (26, 26);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (27, 27);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (28, 28);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (29, 29);
INSERT INTO dlc_paq (cve_dlc, cve_paquete) VALUES (30, 30);

COMMIT;

-- Queries
-- Todos los problemas deben asegurar generar los resultados sin tuplas repetidas y el resultado debe ser una vista.
-- 1. Por desarrollador saber los juegos que ha generado. Desplegar nombre de desarrolador, sitio web, nombre del juego, nombre del genero y sistema.
-- 2. Por usuario número de anuncios, y saldo en la cartera. Desplegar: Nombre, patenro, materno, número total de anuncios puestos, total. del importe de los anuncios en Pesos y saldo en pesos
-- 3. Por usuario el balance de pedidos , pagos y reembolso. Desplegar: Alias del usuario, Nombre del país, total de pedidos, importe generado por los pagos en pesos y total del importe en reembolsos
-- 4. Balance de anuncios. Desplegar por Nombre de moneda, Mes, el número de anuncios puestos y el total de importes.
-- 5. Desplegar los usuarios que tienen anuncios pero no tiene pedidos. Desplegar: Nombre, paterno, materno, pais, cuantos anuncios tiene.

-- Problema de Lógica de Negocios.
-- 6. Cuando un usuario tenga pais España solo se le deben permitir crear pedidos y anuncios en Euros.


-- --------------------------------------------------------------
-- PROBLEMA 1
-- Álgebra Relacional:
--   R1 = desarrollador |><| jue_des |><| juego |><| jue_gen |><| genero |><| jue_sis |><| sistema
--   RESULTADO = π{d.nombre, d.sitio_web, j.nombre, g.nombre, s.nombre} (R1)
-- --------------------------------------------------------------
CREATE OR REPLACE VIEW v_desarrollador_juegos AS
SELECT DISTINCT
    d.nombre    AS Desarrollador, 
    d.sitio_web AS Sitio_web, 
    j.nombre    AS Juego, 
    g.nombre    AS Genero, 
    s.nombre    AS Sistema  
FROM desarrollador d
JOIN jue_des jd ON d.cve_desarrollador = jd.cve_desarrollador
JOIN juego j    ON jd.cve_juego = j.cve_juego
JOIN jue_gen jg ON j.cve_juego = jg.cve_juego
JOIN genero g   ON jg.cve_genero = g.cve_genero
JOIN jue_sis js ON j.cve_juego = js.cve_juego
JOIN sistema s  ON js.cve_sistema = s.cve_sistema;


-- PROBLEMA 2
-- Álgebra Relacional:
--   R_Anuncios = γ{cve_usuario}; COUNT(*) -> total_anuncios, SUM(importe * factor_mxn) -> importe_anuncios_mxn} (anuncio |><| tipo_cambio)
--   R_Cartera  = γ{cve_usuario}; SUM(saldo * factor_mxn) -> saldo_mxn} (cartera |><| tipo_cambio)
--   RESULTADO  = π{p.nombre, p.paterno, p.materno, total_anuncios, importe_anuncios_mxn, saldo_mxn} (persona |><| usuario ]><| R_Anuncios ]><| R_Cartera)
CREATE OR REPLACE VIEW v_usuario_anuncios_saldo AS 
SELECT p.nombre, 
       p.paterno, 
       p.materno, 
       NVL(an.total_anuncios, 0)       AS Total_Anuncios, 
       NVL(an.importe_anuncios_mxn, 0) AS Importe_Anuncios, 
       NVL(sa.saldo_mxn, 0)            AS Saldo
FROM persona p
JOIN usuario u ON p.cve_persona = u.cve_persona
LEFT JOIN (
    SELECT a.cve_usuario, 
           COUNT(*)                       AS total_anuncios, 
           SUM(a.importe * tc.factor_mxn) AS importe_anuncios_mxn
    FROM anuncio a
    LEFT JOIN tipo_cambio tc ON a.cve_moneda = tc.cve_moneda
    GROUP BY a.cve_usuario
) an ON u.cve_usuario = an.cve_usuario
LEFT JOIN (
    SELECT c.cve_usuario, 
           SUM(c.saldo * tc.factor_mxn) AS saldo_mxn
    FROM cartera c
    LEFT JOIN tipo_cambio tc ON c.cve_moneda = tc.cve_moneda
    GROUP BY c.cve_usuario
) sa ON u.cve_usuario = sa.cve_usuario;


-- PROBLEMA 3
-- Álgebra Relacional:
--   R_Ped = γ{cve_usuario; COUNT(*) -> total_pedidos} (pedido)
--   R_Pag = γ{p.cve_usuario; SUM(pa.importe * tc.factor_mxn) -> importe_pago_mxn} (pedido |><| pago |><| tipo_cambio)
--   R_Ree = γ{p.cve_usuario; SUM(r.importe * tc.factor_mxn) -> importe_reembolsos_mxn} (pedido |><| pago |><| reembolso |><| tipo_cambio)
--   RESULTADO = π{u.alias, pa.nombre, total_pedidos, importe_pago_mxn, importe_reembolsos_mxn} (usuario |><| pais ]><| R_Ped ]><| R_Pag ]><| R_Ree)
CREATE OR REPLACE VIEW v_usuario_balance_pedidos AS
SELECT u.alias AS Alias, 
       p.nombre                          AS Pais, 
       NVL(ped.total_pedidos, 0)         AS Total_Pedidos, 
       NVL(pag.importe_pago_mxn, 0)      AS Importe_Pagos, 
       NVL(re.importe_reembolsos_mxn, 0) AS Importe_Reembolsos
FROM usuario u
JOIN pais p ON u.cve_pais = p.cve_pais
LEFT JOIN ( 
    SELECT pe.cve_usuario, 
           COUNT(*) AS total_pedidos
    FROM pedido pe
    GROUP BY pe.cve_usuario
) ped ON u.cve_usuario = ped.cve_usuario
LEFT JOIN (
    SELECT pe.cve_usuario, 
           SUM (pa.importe * tc.factor_mxn) AS importe_pago_mxn
    FROM pedido pe
    JOIN pago pa ON pe.cve_pedido = pa.cve_pedido
    LEFT JOIN tipo_cambio tc ON pe.cve_moneda = tc.cve_moneda
    GROUP BY pe.cve_usuario
) pag ON u.cve_usuario = pag.cve_usuario
LEFT JOIN (
    SELECT pe.cve_usuario, 
           SUM (r.importe * tc.factor_mxn) AS importe_reembolsos_mxn
    FROM pedido pe
    JOIN pago pa ON pe.cve_pedido = pa.cve_pedido
    JOIN reembolso r ON pa.cve_pago = r.cve_pago
    LEFT JOIN tipo_cambio tc ON pe.cve_moneda = tc.cve_moneda
    GROUP BY pe.cve_usuario
) re ON u.cve_usuario = re.cve_usuario;


-- PROBLEMA 4
-- Álgebra Relacional:
--   RESULTADO = γ{m.nombre, TO_CHAR(a.fecha, 'YYYY-MM'); COUNT(*) -> total_anuncios, SUM(a.importe) -> total_importe} (anuncio |><| moneda)
CREATE OR REPLACE VIEW v_balance_anuncios AS
SELECT m.nombre                    AS moneda, 
       TO_CHAR(a.fecha, 'YYYY-MM') AS mes, 
       COUNT(*)                    AS total_anuncios, 
       SUM(a.importe)              AS total_importe
FROM anuncio a
JOIN moneda m ON m.cve_moneda = a.cve_moneda
GROUP BY m.nombre, TO_CHAR(a.fecha, 'YYYY-MM');

-- PROBLEMA 5: Vendedores Puros (Usuarios con anuncios pero sin pedidos)
-- Álgebra Relacional:
--   Usu_Con_Anuncio = π{cve_usuario} (anuncio)
--   Usu_Con_Pedido  = π{cve_usuario} (pedido)
--   Usu_Sin_Pedido  = Usu_Con_Anuncio - Usu_Con_Pedido
--   RESULTADO = γ{p.nombre, p.paterno, p.materno, pa.nombre; COUNT(a.cve_anuncio) -> total_anuncios} (Usu_Sin_Pedido |><| usuario |><| persona |><| pais |><| anuncio)
CREATE OR REPLACE VIEW v_usu_anuncios_sin_pedidos AS 
SELECT p.nombre, 
       p.paterno, 
       p.materno, 
       pa.nombre            AS Pais, 
       COUNT(a.cve_anuncio) AS Total_anuncios
FROM usuario u
JOIN persona p ON p.cve_persona = u.cve_persona
JOIN pais pa   ON pa.cve_pais   = u.cve_pais
JOIN anuncio a ON a.cve_usuario = u.cve_usuario
WHERE NOT EXISTS (
    SELECT 1 FROM pedido pe WHERE pe.cve_usuario = u.cve_usuario
)
GROUP BY u.cve_usuario, p.nombre, p.paterno, p.materno, pa.nombre;

-- 6. Lógica de Negocio
CREATE OR REPLACE TRIGGER trg_pedido_moneda_espana
BEFORE INSERT OR UPDATE OF cve_usuario, cve_moneda ON pedido
FOR EACH ROW
DECLARE
    v_pais   pais.nombre%TYPE;
    v_codigo moneda.codigo%TYPE;
BEGIN
    SELECT pa.nombre INTO v_pais
    FROM usuario u
    JOIN pais pa ON pa.cve_pais = u.cve_pais
    WHERE u.cve_usuario = :NEW.cve_usuario;

    IF UPPER(TRIM(v_pais)) IN ('ESPAÑA', 'ESPANA') THEN
        SELECT codigo INTO v_codigo
        FROM moneda
        WHERE cve_moneda = :NEW.cve_moneda;

        IF UPPER(TRIM(v_codigo)) <> 'EUR' THEN
            RAISE_APPLICATION_ERROR(-20001, 'Los usuarios de España solo pueden crear pedidos en Euros.');
        END IF;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_anuncio_moneda_espana
BEFORE INSERT OR UPDATE OF cve_usuario, cve_moneda ON anuncio
FOR EACH ROW
DECLARE
    v_pais   pais.nombre%TYPE;
    v_codigo moneda.codigo%TYPE;
BEGIN
    SELECT pa.nombre INTO v_pais
    FROM usuario u
    JOIN pais pa ON pa.cve_pais = u.cve_pais
    WHERE u.cve_usuario = :NEW.cve_usuario;

    IF UPPER(TRIM(v_pais)) IN ('ESPAÑA', 'ESPANA') THEN
        SELECT codigo INTO v_codigo
        FROM moneda
        WHERE cve_moneda = :NEW.cve_moneda;

        IF UPPER(TRIM(v_codigo)) <> 'EUR' THEN
            RAISE_APPLICATION_ERROR(-20002, 'Los usuarios de España solo pueden crear anuncios en Euros.');
        END IF;
    END IF;
END;
/

-- VALIDACIÓN OPCIONAL DE LOS TRIGGERS DE MONEDA PARA ESPAÑA
-- Las consultas están comentadas para no agregar resultados a la ejecución normal.
-- Usuario 3 = LauraEsp, país 2 = España, moneda 1 = MXN y moneda 2 = EUR.
-- Descomentar únicamente cuando se quiera presentar la demostración.

-- SELECT trigger_name, status
-- FROM user_triggers
-- WHERE trigger_name IN ('TRG_PEDIDO_MONEDA_ESPANA', 'TRG_ANUNCIO_MONEDA_ESPANA')
-- ORDER BY trigger_name;

-- SELECT u.cve_usuario, u.alias, pa.nombre AS pais
-- FROM usuario u
-- JOIN pais pa ON pa.cve_pais = u.cve_pais
-- WHERE u.cve_usuario = 3;

-- SELECT cve_moneda, codigo, nombre
-- FROM moneda
-- WHERE cve_moneda IN (1, 2)
-- ORDER BY cve_moneda;

-- 1. Despliegue vistas
SELECT * FROM v_desarrollador_juegos;
SELECT * FROM v_usuario_anuncios_saldo;
SELECT * FROM v_usuario_balance_pedidos;
SELECT * FROM v_balance_anuncios;
SELECT * FROM v_usu_anuncios_sin_pedidos;

-- 2. Pruebas exitosas DESPUÉS de compilar triggers:
-- Usuario 3 (LauraEsp - España) operando válidamente con EUR (cve_moneda = 2)
INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (11, SYSDATE, 'PENDIENTE', 2, 3);

INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto) VALUES (11, SYSDATE, 3, 1);

INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (11, 100.00, SYSDATE, 'ACTIVO', 2, 3, 11);

COMMIT;

-- VALIDACIÓN OPCIONAL DE LAS INSERCIONES VÁLIDAS Y SUS HISTÓRICOS
-- Los registros 11 fueron insertados después de compilar los triggers de negocio.

-- SELECT pe.cve_pedido, u.alias, pa.nombre AS pais, m.codigo AS moneda, pe.estado
-- FROM pedido pe
-- JOIN usuario u ON u.cve_usuario = pe.cve_usuario
-- JOIN pais pa ON pa.cve_pais = u.cve_pais
-- JOIN moneda m ON m.cve_moneda = pe.cve_moneda
-- WHERE pe.cve_pedido = 11;

-- SELECT a.cve_anuncio, u.alias, pa.nombre AS pais, m.codigo AS moneda,
--        a.importe, a.estado
-- FROM anuncio a
-- JOIN usuario u ON u.cve_usuario = a.cve_usuario
-- JOIN pais pa ON pa.cve_pais = u.cve_pais
-- JOIN moneda m ON m.cve_moneda = a.cve_moneda
-- WHERE a.cve_anuncio = 11;

-- Los triggers históricos registran INSERT, UPDATE y DELETE.

-- SELECT id_historico, cve_pedido, estado, cve_moneda, cve_usuario,
--        accion, creado_por, creado_en
-- FROM pedido_h
-- WHERE cve_pedido = 11
-- ORDER BY id_historico;

-- SELECT id_historico, cve_inventario, cve_usuario, cve_objeto,
--        accion, creado_por, creado_en
-- FROM inventario_h
-- WHERE cve_inventario = 11
-- ORDER BY id_historico;

-- SELECT id_historico, cve_anuncio, importe, cve_moneda, cve_usuario,
--        cve_inventario, accion, creado_por, creado_en
-- FROM anuncio_h
-- WHERE cve_anuncio = 11
-- ORDER BY id_historico;

-- 3. Verificación de actualización en vistas tras la inserción válida en EUR
SELECT * FROM v_usuario_balance_pedidos WHERE Alias = 'LauraEsp';
SELECT * FROM v_usuario_anuncios_saldo WHERE Nombre = 'Laura';

-- SELECT USER FROM DUAL;
-- 4. Casos de prueba de error controlado:
-- Descomentar una sentencia a la vez para verificar que Oracle bloquea con
-- ORA-20001 y ORA-20002 si España intenta usar MXN (cve_moneda = 1).
-- Las claves 12 están libres porque la carga y las pruebas válidas usan 1 a 11.

-- INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario) VALUES (12, SYSDATE, 'PENDIENTE', 1, 3);
-- INSERT INTO anuncio (cve_anuncio, importe, fecha, estado, cve_moneda, cve_usuario, cve_inventario) VALUES (12, 100.00, SYSDATE, 'ACTIVO', 1, 3, 11);

-- Después de ejecutar los rechazos, ambos conteos deben ser 0.
-- SELECT COUNT(*) AS pedidos_rechazados_almacenados
-- FROM pedido
-- WHERE cve_pedido = 12;

-- SELECT COUNT(*) AS anuncios_rechazados_almacenados
-- FROM anuncio
-- WHERE cve_anuncio = 12;

-- 5. Casos opcionales de rechazo durante UPDATE
-- Pedido 3 y anuncio 3 pertenecen al usuario español 3 y usan EUR.
-- Cada UPDATE debe rechazarse y conservar cve_moneda = 2.

-- SELECT cve_pedido, cve_usuario, cve_moneda
-- FROM pedido
-- WHERE cve_pedido = 3;

-- UPDATE pedido
-- SET cve_moneda = 1
-- WHERE cve_pedido = 3;

-- SELECT cve_anuncio, cve_usuario, cve_moneda
-- FROM anuncio
-- WHERE cve_anuncio = 3;

-- UPDATE anuncio
-- SET cve_moneda = 1
-- WHERE cve_anuncio = 3;

-- 6. Demostración opcional de autoincremento e histórico
-- La carga inicial usa claves explícitas del 1 al 10, por lo cual pais_seq no
-- avanza con esos INSERT. El bloque consume la secuencia hasta superar la clave
-- máxima antes de probar una inserción con clave NULL.
-- ROLLBACK elimina la fila y su histórico, pero no revierte las secuencias.

-- SAVEPOINT demo_autoincremento_historico;

-- DECLARE
--     v_maximo    NUMBER;
--     v_secuencia NUMBER;
-- BEGIN
--     SELECT NVL(MAX(cve_pais), 0) INTO v_maximo FROM pais;
--     LOOP
--         SELECT pais_seq.NEXTVAL INTO v_secuencia FROM dual;
--         EXIT WHEN v_secuencia > v_maximo;
--     END LOOP;
-- END;
-- /

-- INSERT INTO pais (cve_pais, nombre, region_global)
-- VALUES (NULL, 'PAIS_DEMO_AUTO', 'PRUEBA');

-- SELECT cve_pais, nombre, region_global
-- FROM pais
-- WHERE nombre = 'PAIS_DEMO_AUTO';

-- SELECT id_historico, cve_pais, nombre, accion, creado_por, creado_en
-- FROM pais_h
-- WHERE nombre = 'PAIS_DEMO_AUTO'
-- ORDER BY id_historico;

-- ROLLBACK TO demo_autoincremento_historico;

-- 7. Rechazos opcionales de restricciones representativas
-- Ejecutar una sentencia a la vez. Todas permanecen comentadas para que la
-- ejecución normal del script termine sin errores controlados intencionales.

-- PK_PEDIDO: cve_pedido = 1 ya existe. Resultado esperado: ORA-00001.
-- INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario)
-- VALUES (1, SYSDATE, 'PENDIENTE', 1, 1);

-- AK_MONEDA_CODIGO: MXN ya existe. La clave 999 evita confundirlo con la PK.
-- Resultado esperado: ORA-00001 en AK_MONEDA_CODIGO.
-- INSERT INTO moneda (cve_moneda, codigo, nombre)
-- VALUES (999, 'MXN', 'Moneda duplicada de prueba');

-- CK_PEDIDO_ESTADO: INVALIDO no pertenece al dominio permitido.
-- Resultado esperado: ORA-02290 en CK_PEDIDO_ESTADO.
-- INSERT INTO pedido (cve_pedido, fecha, estado, cve_moneda, cve_usuario)
-- VALUES (998, SYSDATE, 'INVALIDO', 1, 1);

-- FK_USUARIO_INVENTARIO: el usuario 999999 no existe.
-- Resultado esperado: ORA-02291 en FK_USUARIO_INVENTARIO.
-- INSERT INTO inventario (cve_inventario, fecha, cve_usuario, cve_objeto)
-- VALUES (999, SYSDATE, 999999, 1);

-- Ninguna de las filas rechazadas debe existir.
-- SELECT COUNT(*) AS pedidos_invalidos_almacenados FROM pedido WHERE cve_pedido = 998;
-- SELECT COUNT(*) AS monedas_duplicadas_almacenadas FROM moneda WHERE cve_moneda = 999;
-- SELECT COUNT(*) AS inventarios_invalidos_almacenados FROM inventario WHERE cve_inventario = 999;

-- 8. Validación opcional de objetos en el diccionario de Oracle

-- SELECT constraint_name, table_name, constraint_type, status, validated
-- FROM user_constraints
-- WHERE table_name IN ('PEDIDO', 'ANUNCIO', 'INVENTARIO', 'MONEDA')
-- ORDER BY table_name, constraint_type, constraint_name;

-- AK_MONEDA_CODIGO es un índice único; por eso se consulta en USER_INDEXES.
-- SELECT index_name, table_name, uniqueness, status
-- FROM user_indexes
-- WHERE index_name = 'AK_MONEDA_CODIGO';

-- Si no devuelve filas, los triggers indicados no tienen errores de compilación.
-- SELECT name, type, line, position, text
-- FROM user_errors
-- WHERE name IN ('TRG_PEDIDO_MONEDA_ESPANA', 'TRG_ANUNCIO_MONEDA_ESPANA',
--                'TRG_PAIS_BI', 'TRG_PAIS_H')
-- ORDER BY name, sequence;


-- Los permisos por usuario/rol del servidor académico se omitieron para ejecución portátil.
