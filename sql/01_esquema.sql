--
-- PostgreSQL database dump
--

\restrict UQDJeBKW7AfhdH4hM6dKGsO2h0CrmqbpYwkVcQSacdpbeGP4nL0MKl9WbpwYznR

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: clientes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clientes (
    id_cliente integer NOT NULL,
    nombre character varying(100) NOT NULL,
    apellido character varying(100) NOT NULL,
    documento character varying(20) NOT NULL,
    telefono character varying(20) NOT NULL,
    email character varying(100) NOT NULL,
    direccion character varying(150) NOT NULL
);


ALTER TABLE public.clientes OWNER TO postgres;

--
-- Name: clientes_id_cliente_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.clientes_id_cliente_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clientes_id_cliente_seq OWNER TO postgres;

--
-- Name: clientes_id_cliente_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.clientes_id_cliente_seq OWNED BY public.clientes.id_cliente;


--
-- Name: detalle_repuesto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle_repuesto (
    id_detalle_repuesto integer NOT NULL,
    id_orden integer NOT NULL,
    id_repuesto integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(12,2) NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    CONSTRAINT chk_subtotal_repuesto CHECK ((subtotal = ((cantidad)::numeric * precio_unitario))),
    CONSTRAINT detalle_repuesto_cantidad_check CHECK ((cantidad > 0)),
    CONSTRAINT detalle_repuesto_precio_unitario_check CHECK ((precio_unitario >= (0)::numeric))
);


ALTER TABLE public.detalle_repuesto OWNER TO postgres;

--
-- Name: detalle_repuesto_id_detalle_repuesto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.detalle_repuesto_id_detalle_repuesto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.detalle_repuesto_id_detalle_repuesto_seq OWNER TO postgres;

--
-- Name: detalle_repuesto_id_detalle_repuesto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.detalle_repuesto_id_detalle_repuesto_seq OWNED BY public.detalle_repuesto.id_detalle_repuesto;


--
-- Name: detalle_servicio; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle_servicio (
    id_detalle_servicio integer NOT NULL,
    id_orden integer NOT NULL,
    id_servicio integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(12,2) NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    CONSTRAINT chk_subtotal_servicio CHECK ((subtotal = ((cantidad)::numeric * precio_unitario))),
    CONSTRAINT detalle_servicio_cantidad_check CHECK ((cantidad > 0)),
    CONSTRAINT detalle_servicio_precio_unitario_check CHECK ((precio_unitario >= (0)::numeric))
);


ALTER TABLE public.detalle_servicio OWNER TO postgres;

--
-- Name: detalle_servicio_id_detalle_servicio_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.detalle_servicio_id_detalle_servicio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.detalle_servicio_id_detalle_servicio_seq OWNER TO postgres;

--
-- Name: detalle_servicio_id_detalle_servicio_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.detalle_servicio_id_detalle_servicio_seq OWNED BY public.detalle_servicio.id_detalle_servicio;


--
-- Name: especialidades; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.especialidades (
    id_especialidad integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(200) NOT NULL
);


ALTER TABLE public.especialidades OWNER TO postgres;

--
-- Name: especialidades_id_especialidad_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.especialidades_id_especialidad_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.especialidades_id_especialidad_seq OWNER TO postgres;

--
-- Name: especialidades_id_especialidad_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.especialidades_id_especialidad_seq OWNED BY public.especialidades.id_especialidad;


--
-- Name: mecanico_especialidad; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mecanico_especialidad (
    id_mecanico integer NOT NULL,
    id_especialidad integer NOT NULL
);


ALTER TABLE public.mecanico_especialidad OWNER TO postgres;

--
-- Name: mecanicos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mecanicos (
    id_mecanico integer NOT NULL,
    nombre character varying(100) NOT NULL,
    apellido character varying(100) NOT NULL,
    documento character varying(20) NOT NULL,
    telefono character varying(20) NOT NULL,
    email character varying(100) NOT NULL,
    fecha_contratacion date NOT NULL,
    estado character varying(15) DEFAULT 'ACTIVO'::character varying NOT NULL,
    CONSTRAINT mecanicos_estado_check CHECK (((estado)::text = ANY ((ARRAY['ACTIVO'::character varying, 'INACTIVO'::character varying])::text[])))
);


ALTER TABLE public.mecanicos OWNER TO postgres;

--
-- Name: mecanicos_id_mecanico_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mecanicos_id_mecanico_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mecanicos_id_mecanico_seq OWNER TO postgres;

--
-- Name: mecanicos_id_mecanico_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mecanicos_id_mecanico_seq OWNED BY public.mecanicos.id_mecanico;


--
-- Name: ordenes_trabajo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ordenes_trabajo (
    id_orden integer NOT NULL,
    id_vehiculo integer NOT NULL,
    id_mecanico integer NOT NULL,
    fecha_ingreso timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_finalizacion timestamp without time zone,
    descripcion_problema character varying(500) NOT NULL,
    estado character varying(20) DEFAULT 'PENDIENTE'::character varying NOT NULL,
    costo_estimado numeric(12,2) DEFAULT 0 NOT NULL,
    costo_final numeric(12,2) DEFAULT 0 NOT NULL,
    CONSTRAINT chk_fecha_finalizacion CHECK (((fecha_finalizacion IS NULL) OR (fecha_finalizacion >= fecha_ingreso))),
    CONSTRAINT ordenes_trabajo_costo_estimado_check CHECK ((costo_estimado >= (0)::numeric)),
    CONSTRAINT ordenes_trabajo_costo_final_check CHECK ((costo_final >= (0)::numeric)),
    CONSTRAINT ordenes_trabajo_estado_check CHECK (((estado)::text = ANY ((ARRAY['PENDIENTE'::character varying, 'EN_PROCESO'::character varying, 'FINALIZADA'::character varying, 'CANCELADA'::character varying])::text[])))
);


ALTER TABLE public.ordenes_trabajo OWNER TO postgres;

--
-- Name: ordenes_trabajo_id_orden_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ordenes_trabajo_id_orden_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ordenes_trabajo_id_orden_seq OWNER TO postgres;

--
-- Name: ordenes_trabajo_id_orden_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ordenes_trabajo_id_orden_seq OWNED BY public.ordenes_trabajo.id_orden;


--
-- Name: pagos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pagos (
    id_pago integer NOT NULL,
    id_orden integer NOT NULL,
    fecha_pago timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    monto numeric(12,2) NOT NULL,
    metodo_pago character varying(20) NOT NULL,
    referencia character varying(100),
    CONSTRAINT pagos_metodo_pago_check CHECK (((metodo_pago)::text = ANY ((ARRAY['EFECTIVO'::character varying, 'TRANSFERENCIA'::character varying, 'TARJETA'::character varying])::text[]))),
    CONSTRAINT pagos_monto_check CHECK ((monto > (0)::numeric))
);


ALTER TABLE public.pagos OWNER TO postgres;

--
-- Name: pagos_id_pago_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pagos_id_pago_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pagos_id_pago_seq OWNER TO postgres;

--
-- Name: pagos_id_pago_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pagos_id_pago_seq OWNED BY public.pagos.id_pago;


--
-- Name: repuestos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.repuestos (
    id_repuesto integer NOT NULL,
    nombre character varying(100) NOT NULL,
    referencia character varying(50) NOT NULL,
    descripcion character varying(200) NOT NULL,
    precio_unitario numeric(12,2) NOT NULL,
    stock integer NOT NULL,
    stock_minimo integer NOT NULL,
    CONSTRAINT repuestos_precio_unitario_check CHECK ((precio_unitario >= (0)::numeric)),
    CONSTRAINT repuestos_stock_check CHECK ((stock >= 0)),
    CONSTRAINT repuestos_stock_minimo_check CHECK ((stock_minimo >= 0))
);


ALTER TABLE public.repuestos OWNER TO postgres;

--
-- Name: repuestos_id_repuesto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.repuestos_id_repuesto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.repuestos_id_repuesto_seq OWNER TO postgres;

--
-- Name: repuestos_id_repuesto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.repuestos_id_repuesto_seq OWNED BY public.repuestos.id_repuesto;


--
-- Name: servicios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.servicios (
    id_servicio integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(200) NOT NULL,
    precio_base numeric(12,2) NOT NULL,
    duracion_estimada integer NOT NULL,
    estado boolean DEFAULT true NOT NULL,
    CONSTRAINT servicios_duracion_estimada_check CHECK ((duracion_estimada > 0)),
    CONSTRAINT servicios_precio_base_check CHECK ((precio_base >= (0)::numeric))
);


ALTER TABLE public.servicios OWNER TO postgres;

--
-- Name: servicios_id_servicio_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.servicios_id_servicio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.servicios_id_servicio_seq OWNER TO postgres;

--
-- Name: servicios_id_servicio_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.servicios_id_servicio_seq OWNED BY public.servicios.id_servicio;


--
-- Name: vehiculos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vehiculos (
    id_vehiculo integer NOT NULL,
    id_cliente integer NOT NULL,
    placa character varying(10) NOT NULL,
    marca character varying(50) NOT NULL,
    modelo character varying(50) NOT NULL,
    anio smallint NOT NULL,
    color character varying(30) NOT NULL,
    kilometraje integer NOT NULL,
    CONSTRAINT vehiculos_anio_check CHECK ((anio > 1900)),
    CONSTRAINT vehiculos_kilometraje_check CHECK ((kilometraje >= 0))
);


ALTER TABLE public.vehiculos OWNER TO postgres;

--
-- Name: vehiculos_id_vehiculo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vehiculos_id_vehiculo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vehiculos_id_vehiculo_seq OWNER TO postgres;

--
-- Name: vehiculos_id_vehiculo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vehiculos_id_vehiculo_seq OWNED BY public.vehiculos.id_vehiculo;


--
-- Name: vista_historial_pagos; Type: VIEW; Schema: public; Owner: postgres
--
-- R4: Vista del historial de pagos.
-- Relaciona los pagos con las órdenes de trabajo,
-- los vehículos y los clientes correspondientes.
-- Se utiliza desde el endpoint GET /api/ordenes/historial-pagos.

CREATE VIEW public.vista_historial_pagos AS
 SELECT p.id_pago,
    p.fecha_pago,
    p.monto,
    p.metodo_pago,
    p.referencia,
    ot.id_orden,
    ot.estado AS estado_orden,
    v.placa,
    v.marca,
    v.modelo,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.apellido AS apellido_cliente
   FROM (((public.pagos p
     JOIN public.ordenes_trabajo ot ON ((p.id_orden = ot.id_orden)))
     JOIN public.vehiculos v ON ((ot.id_vehiculo = v.id_vehiculo)))
     JOIN public.clientes c ON ((v.id_cliente = c.id_cliente)));


ALTER VIEW public.vista_historial_pagos OWNER TO postgres;

--
-- Name: vista_ordenes_detalladas; Type: VIEW; Schema: public; Owner: postgres
--
-- R4: Vista de órdenes de trabajo detalladas.
-- Combina la información de las órdenes con los vehículos,
-- los clientes y los mecánicos relacionados.
-- Se utiliza desde el endpoint GET /api/ordenes/detalladas.

CREATE VIEW public.vista_ordenes_detalladas AS
 SELECT ot.id_orden,
    ot.fecha_ingreso,
    ot.fecha_finalizacion,
    ot.estado,
    ot.descripcion_problema,
    ot.costo_estimado,
    ot.costo_final,
    v.id_vehiculo,
    v.placa,
    v.marca,
    v.modelo,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.apellido AS apellido_cliente,
    m.id_mecanico,
    m.nombre AS nombre_mecanico,
    m.apellido AS apellido_mecanico
   FROM (((public.ordenes_trabajo ot
     JOIN public.vehiculos v ON ((ot.id_vehiculo = v.id_vehiculo)))
     JOIN public.clientes c ON ((v.id_cliente = c.id_cliente)))
     JOIN public.mecanicos m ON ((ot.id_mecanico = m.id_mecanico)));


ALTER VIEW public.vista_ordenes_detalladas OWNER TO postgres;

--
-- Name: clientes id_cliente; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clientes ALTER COLUMN id_cliente SET DEFAULT nextval('public.clientes_id_cliente_seq'::regclass);


--
-- Name: detalle_repuesto id_detalle_repuesto; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_repuesto ALTER COLUMN id_detalle_repuesto SET DEFAULT nextval('public.detalle_repuesto_id_detalle_repuesto_seq'::regclass);


--
-- Name: detalle_servicio id_detalle_servicio; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_servicio ALTER COLUMN id_detalle_servicio SET DEFAULT nextval('public.detalle_servicio_id_detalle_servicio_seq'::regclass);


--
-- Name: especialidades id_especialidad; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.especialidades ALTER COLUMN id_especialidad SET DEFAULT nextval('public.especialidades_id_especialidad_seq'::regclass);


--
-- Name: mecanicos id_mecanico; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanicos ALTER COLUMN id_mecanico SET DEFAULT nextval('public.mecanicos_id_mecanico_seq'::regclass);


--
-- Name: ordenes_trabajo id_orden; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordenes_trabajo ALTER COLUMN id_orden SET DEFAULT nextval('public.ordenes_trabajo_id_orden_seq'::regclass);


--
-- Name: pagos id_pago; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos ALTER COLUMN id_pago SET DEFAULT nextval('public.pagos_id_pago_seq'::regclass);


--
-- Name: repuestos id_repuesto; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.repuestos ALTER COLUMN id_repuesto SET DEFAULT nextval('public.repuestos_id_repuesto_seq'::regclass);


--
-- Name: servicios id_servicio; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios ALTER COLUMN id_servicio SET DEFAULT nextval('public.servicios_id_servicio_seq'::regclass);


--
-- Name: vehiculos id_vehiculo; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos ALTER COLUMN id_vehiculo SET DEFAULT nextval('public.vehiculos_id_vehiculo_seq'::regclass);


--
-- Name: clientes clientes_documento_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT clientes_documento_key UNIQUE (documento);


--
-- Name: clientes clientes_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT clientes_email_key UNIQUE (email);


--
-- Name: clientes clientes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT clientes_pkey PRIMARY KEY (id_cliente);


--
-- Name: detalle_repuesto detalle_repuesto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_repuesto
    ADD CONSTRAINT detalle_repuesto_pkey PRIMARY KEY (id_detalle_repuesto);


--
-- Name: detalle_servicio detalle_servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_servicio
    ADD CONSTRAINT detalle_servicio_pkey PRIMARY KEY (id_detalle_servicio);


--
-- Name: especialidades especialidades_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.especialidades
    ADD CONSTRAINT especialidades_nombre_key UNIQUE (nombre);


--
-- Name: especialidades especialidades_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.especialidades
    ADD CONSTRAINT especialidades_pkey PRIMARY KEY (id_especialidad);


--
-- Name: mecanicos mecanicos_documento_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanicos
    ADD CONSTRAINT mecanicos_documento_key UNIQUE (documento);


--
-- Name: mecanicos mecanicos_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanicos
    ADD CONSTRAINT mecanicos_email_key UNIQUE (email);


--
-- Name: mecanicos mecanicos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanicos
    ADD CONSTRAINT mecanicos_pkey PRIMARY KEY (id_mecanico);


--
-- Name: ordenes_trabajo ordenes_trabajo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordenes_trabajo
    ADD CONSTRAINT ordenes_trabajo_pkey PRIMARY KEY (id_orden);


--
-- Name: pagos pagos_id_orden_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos
    ADD CONSTRAINT pagos_id_orden_key UNIQUE (id_orden);


--
-- Name: pagos pagos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos
    ADD CONSTRAINT pagos_pkey PRIMARY KEY (id_pago);


--
-- Name: mecanico_especialidad pk_mecanico_especialidad; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanico_especialidad
    ADD CONSTRAINT pk_mecanico_especialidad PRIMARY KEY (id_mecanico, id_especialidad);


--
-- Name: repuestos repuestos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.repuestos
    ADD CONSTRAINT repuestos_pkey PRIMARY KEY (id_repuesto);


--
-- Name: repuestos repuestos_referencia_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.repuestos
    ADD CONSTRAINT repuestos_referencia_key UNIQUE (referencia);


--
-- Name: servicios servicios_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_nombre_key UNIQUE (nombre);


--
-- Name: servicios servicios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_pkey PRIMARY KEY (id_servicio);


--
-- Name: detalle_repuesto uq_orden_repuesto; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_repuesto
    ADD CONSTRAINT uq_orden_repuesto UNIQUE (id_orden, id_repuesto);


--
-- Name: detalle_servicio uq_orden_servicio; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_servicio
    ADD CONSTRAINT uq_orden_servicio UNIQUE (id_orden, id_servicio);


--
-- Name: vehiculos vehiculos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos
    ADD CONSTRAINT vehiculos_pkey PRIMARY KEY (id_vehiculo);


--
-- Name: vehiculos vehiculos_placa_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos
    ADD CONSTRAINT vehiculos_placa_key UNIQUE (placa);


--
-- Name: detalle_repuesto fk_dr_ordenes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_repuesto
    ADD CONSTRAINT fk_dr_ordenes FOREIGN KEY (id_orden) REFERENCES public.ordenes_trabajo(id_orden) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_repuesto fk_dr_repuestos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_repuesto
    ADD CONSTRAINT fk_dr_repuestos FOREIGN KEY (id_repuesto) REFERENCES public.repuestos(id_repuesto) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_servicio fk_ds_ordenes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_servicio
    ADD CONSTRAINT fk_ds_ordenes FOREIGN KEY (id_orden) REFERENCES public.ordenes_trabajo(id_orden) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_servicio fk_ds_servicios; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_servicio
    ADD CONSTRAINT fk_ds_servicios FOREIGN KEY (id_servicio) REFERENCES public.servicios(id_servicio) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: mecanico_especialidad fk_me_especialidades; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanico_especialidad
    ADD CONSTRAINT fk_me_especialidades FOREIGN KEY (id_especialidad) REFERENCES public.especialidades(id_especialidad) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: mecanico_especialidad fk_me_mecanicos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanico_especialidad
    ADD CONSTRAINT fk_me_mecanicos FOREIGN KEY (id_mecanico) REFERENCES public.mecanicos(id_mecanico) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ordenes_trabajo fk_ordenes_mecanicos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordenes_trabajo
    ADD CONSTRAINT fk_ordenes_mecanicos FOREIGN KEY (id_mecanico) REFERENCES public.mecanicos(id_mecanico) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: ordenes_trabajo fk_ordenes_vehiculos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordenes_trabajo
    ADD CONSTRAINT fk_ordenes_vehiculos FOREIGN KEY (id_vehiculo) REFERENCES public.vehiculos(id_vehiculo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pagos fk_pagos_ordenes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos
    ADD CONSTRAINT fk_pagos_ordenes FOREIGN KEY (id_orden) REFERENCES public.ordenes_trabajo(id_orden) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: vehiculos fk_vehiculos_clientes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos
    ADD CONSTRAINT fk_vehiculos_clientes FOREIGN KEY (id_cliente) REFERENCES public.clientes(id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict UQDJeBKW7AfhdH4hM6dKGsO2h0CrmqbpYwkVcQSacdpbeGP4nL0MKl9WbpwYznR

