--
-- PostgreSQL database dump
--

\restrict mkhTqVrLSAx3bNJ1v0eS2JQ9yvC4drCI7MZVSvbMCfgDyF6bmP0DkgThKhzDER9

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

--
-- Data for Name: clientes; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.clientes (id_cliente, nombre, apellido, documento, telefono, email, direccion) VALUES (1, 'Carlos', 'Rodriguez', '1010101010', '3001112233', 'carlos@gmail.com', 'Calle 10 # 15-20');
INSERT INTO public.clientes (id_cliente, nombre, apellido, documento, telefono, email, direccion) VALUES (2, 'Laura', 'Martinez', '2020202020', '3012223344', 'laura@gmail.com', 'Carrera 20 # 30-40');
INSERT INTO public.clientes (id_cliente, nombre, apellido, documento, telefono, email, direccion) VALUES (3, 'Andres', 'Gomez', '3030303030', '3023334455', 'andres@gmail.com', 'Calle 50 # 12-10');
INSERT INTO public.clientes (id_cliente, nombre, apellido, documento, telefono, email, direccion) VALUES (4, 'Maria', 'Lopez', '4040404040', '3034445566', 'maria@gmail.com', 'Carrera 15 # 25-30');
INSERT INTO public.clientes (id_cliente, nombre, apellido, documento, telefono, email, direccion) VALUES (5, 'Juan', 'Perez', '5050505050', '3045556677', 'juan@gmail.com', 'Calle 80 # 10-15');


--
-- Data for Name: mecanicos; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.mecanicos (id_mecanico, nombre, apellido, documento, telefono, email, fecha_contratacion, estado) VALUES (1, 'Pedro', 'Ramirez', '6060606060', '3051112233', 'pedro@autogest.com', '2022-03-15', 'ACTIVO');
INSERT INTO public.mecanicos (id_mecanico, nombre, apellido, documento, telefono, email, fecha_contratacion, estado) VALUES (2, 'Santiago', 'Torres', '7070707070', '3062223344', 'santiago@autogest.com', '2021-06-10', 'ACTIVO');
INSERT INTO public.mecanicos (id_mecanico, nombre, apellido, documento, telefono, email, fecha_contratacion, estado) VALUES (4, 'Felipe', 'Moreno', '9090909090', '3084445566', 'felipe@autogest.com', '2020-08-05', 'INACTIVO');
INSERT INTO public.mecanicos (id_mecanico, nombre, apellido, documento, telefono, email, fecha_contratacion, estado) VALUES (3, 'Diego', 'Castro', '8080808080', '3073334455', 'diego@autogest.com', '2023-01-20', 'ACTIVO');


--
-- Data for Name: vehiculos; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (1, 1, 'ABC123', 'Chevrolet', 'Spark GT', 2019, 'Rojo', 45000);
INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (2, 1, 'DEF456', 'Renault', 'Logan', 2021, 'Gris', 30000);
INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (3, 2, 'GHI789', 'Mazda', 'Mazda 3', 2020, 'Blanco', 52000);
INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (4, 3, 'JKL321', 'Kia', 'Picanto', 2018, 'Negro', 68000);
INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (5, 4, 'MNO654', 'Toyota', 'Corolla', 2022, 'Azul', 25000);
INSERT INTO public.vehiculos (id_vehiculo, id_cliente, placa, marca, modelo, anio, color, kilometraje) VALUES (6, 5, 'PQR987', 'Nissan', 'March', 2017, 'Plateado', 85000);


--
-- Data for Name: ordenes_trabajo; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (1, 1, 1, '2026-11-18 08:00:00', NULL, 'El vehiculo presenta ruido en el motor', 'EN_PROCESO', 180000.00, 0.00);
INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (2, 2, 2, '2026-11-19 09:30:00', NULL, 'Fallas en el sistema electrico', 'PENDIENTE', 100000.00, 0.00);
INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (3, 3, 3, '2026-11-17 10:00:00', '2026-11-18 15:00:00', 'Desgaste en las pastillas de freno', 'FINALIZADA', 175000.00, 175000.00);
INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (4, 4, 1, '2026-11-16 08:30:00', '2026-11-16 13:00:00', 'Mantenimiento preventivo general', 'FINALIZADA', 155000.00, 155000.00);
INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (5, 5, 2, '2026-11-27 10:56:42.581602', '2026-11-27 11:29:21.971224', 'El motor presenta dificultades al encender y genera ruidos extraños', 'FINALIZADA', 170000.00, 170000.00);
INSERT INTO public.ordenes_trabajo (id_orden, id_vehiculo, id_mecanico, fecha_ingreso, fecha_finalizacion, descripcion_problema, estado, costo_estimado, costo_final) VALUES (6, 1, 1, '2026-11-27 13:10:04.95254', '2026-11-27 13:13:35.666179', 'cambio de pintura', 'FINALIZADA', 310000.00, 310000.00);


--
-- Data for Name: repuestos; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (3, 'Bateria', 'REP003', 'Bateria para vehiculo', 380000.00, 8, 3);
INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (4, 'Bujias', 'REP004', 'Juego de bujias para motor', 60000.00, 15, 5);
INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (5, 'Filtro de aire', 'REP005', 'Filtro de aire para motor', 35000.00, 3, 5);
INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (6, 'Correa de distribucion', 'REP006', 'Correa para sistema de distribucion', 150000.00, 10, 3);
INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (1, 'Filtro de aceite', 'REP001', 'Filtro de aceite para motor', 25000.00, 18, 5);
INSERT INTO public.repuestos (id_repuesto, nombre, referencia, descripcion, precio_unitario, stock, stock_minimo) VALUES (2, 'Pastillas de freno', 'REP002', 'Juego de pastillas delanteras', 95000.00, 10, 4);


--
-- Data for Name: detalle_repuesto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (1, 1, 1, 1, 25000.00, 25000.00);
INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (2, 3, 2, 1, 95000.00, 95000.00);
INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (3, 4, 1, 1, 25000.00, 25000.00);
INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (4, 4, 5, 1, 35000.00, 35000.00);
INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (5, 5, 1, 2, 25000.00, 50000.00);
INSERT INTO public.detalle_repuesto (id_detalle_repuesto, id_orden, id_repuesto, cantidad, precio_unitario, subtotal) VALUES (6, 6, 2, 2, 95000.00, 190000.00);


--
-- Data for Name: servicios; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.servicios (id_servicio, nombre, descripcion, precio_base, duracion_estimada, estado) VALUES (1, 'Cambio de aceite', 'Cambio de aceite y revision basica', 120000.00, 60, true);
INSERT INTO public.servicios (id_servicio, nombre, descripcion, precio_base, duracion_estimada, estado) VALUES (3, 'Diagnostico electrico', 'Revision del sistema electrico', 100000.00, 60, true);
INSERT INTO public.servicios (id_servicio, nombre, descripcion, precio_base, duracion_estimada, estado) VALUES (5, 'Reparacion de motor', 'Servicio de diagnostico y reparacion de motor', 350000.00, 240, true);
INSERT INTO public.servicios (id_servicio, nombre, descripcion, precio_base, duracion_estimada, estado) VALUES (6, 'Revision general de prueba', 'Revision general del vehiculo', 95000.00, 90, true);
INSERT INTO public.servicios (id_servicio, nombre, descripcion, precio_base, duracion_estimada, estado) VALUES (2, 'Revision de frenos', 'Inspeccion del sistema de frenos', 80000.00, 45, true);


--
-- Data for Name: detalle_servicio; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (1, 1, 1, 1, 120000.00, 120000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (2, 1, 3, 1, 100000.00, 100000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (3, 2, 3, 1, 100000.00, 100000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (4, 3, 2, 1, 80000.00, 80000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (5, 4, 1, 1, 120000.00, 120000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (6, 5, 1, 1, 120000.00, 120000.00);
INSERT INTO public.detalle_servicio (id_detalle_servicio, id_orden, id_servicio, cantidad, precio_unitario, subtotal) VALUES (8, 6, 1, 1, 120000.00, 120000.00);


--
-- Data for Name: especialidades; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.especialidades (id_especialidad, nombre, descripcion) VALUES (1, 'Mecanica general', 'Diagnostico y reparacion general de vehiculos');
INSERT INTO public.especialidades (id_especialidad, nombre, descripcion) VALUES (2, 'Electricidad automotriz', 'Revision de sistemas electricos');
INSERT INTO public.especialidades (id_especialidad, nombre, descripcion) VALUES (3, 'Frenos', 'Mantenimiento y reparacion de frenos');
INSERT INTO public.especialidades (id_especialidad, nombre, descripcion) VALUES (4, 'Motor', 'Diagnostico y reparacion de motores');


--
-- Data for Name: mecanico_especialidad; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (1, 1);
INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (1, 3);
INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (2, 2);
INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (2, 4);
INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (3, 1);
INSERT INTO public.mecanico_especialidad (id_mecanico, id_especialidad) VALUES (4, 3);


--
-- Data for Name: pagos; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.pagos (id_pago, id_orden, fecha_pago, monto, metodo_pago, referencia) VALUES (1, 3, '2026-11-18 15:30:00', 175000.00, 'TRANSFERENCIA', 'TRX-001');
INSERT INTO public.pagos (id_pago, id_orden, fecha_pago, monto, metodo_pago, referencia) VALUES (2, 4, '2026-11-16 13:30:00', 155000.00, 'EFECTIVO', NULL);
INSERT INTO public.pagos (id_pago, id_orden, fecha_pago, monto, metodo_pago, referencia) VALUES (3, 5, '2026-11-27 11:31:59.936553', 170000.00, 'EFECTIVO', NULL);


--
-- Name: clientes_id_cliente_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.clientes_id_cliente_seq', 7, true);


--
-- Name: detalle_repuesto_id_detalle_repuesto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.detalle_repuesto_id_detalle_repuesto_seq', 6, true);


--
-- Name: detalle_servicio_id_detalle_servicio_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.detalle_servicio_id_detalle_servicio_seq', 8, true);


--
-- Name: especialidades_id_especialidad_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.especialidades_id_especialidad_seq', 4, true);


--
-- Name: mecanicos_id_mecanico_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mecanicos_id_mecanico_seq', 11, true);


--
-- Name: ordenes_trabajo_id_orden_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ordenes_trabajo_id_orden_seq', 6, true);


--
-- Name: pagos_id_pago_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pagos_id_pago_seq', 4, true);


--
-- Name: repuestos_id_repuesto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.repuestos_id_repuesto_seq', 7, true);


--
-- Name: servicios_id_servicio_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.servicios_id_servicio_seq', 7, true);


--
-- Name: vehiculos_id_vehiculo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vehiculos_id_vehiculo_seq', 9, true);


--
-- PostgreSQL database dump complete
--

\unrestrict mkhTqVrLSAx3bNJ1v0eS2JQ9yvC4drCI7MZVSvbMCfgDyF6bmP0DkgThKhzDER9

