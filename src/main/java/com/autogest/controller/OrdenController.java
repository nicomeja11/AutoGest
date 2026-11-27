
package com.autogest.controller;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import org.springframework.transaction.annotation.Transactional;
import java.util.Map;

@RestController
@RequestMapping("/api/ordenes")
public class OrdenController {

        private final JdbcTemplate jdbcTemplate;

        public OrdenController(JdbcTemplate jdbcTemplate) {
                this.jdbcTemplate = jdbcTemplate;
        }

        // CONSULTAR TODAS LAS ORDENES
        @GetMapping
        public Object listarOrdenes() {
                String sql = """
                                SELECT *
                                FROM ordenes_trabajo
                                ORDER BY id_orden
                                """;

                return jdbcTemplate.queryForList(sql);
        }

        // CONSULTAR UNA ORDEN POR ID
        @GetMapping("/{id}")
        public Object buscarOrden(@PathVariable int id) {
                String sql = """
                                SELECT *
                                FROM ordenes_trabajo
                                WHERE id_orden = ?
                                """;

                try {
                        return jdbcTemplate.queryForMap(sql, id);
                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.NOT_FOUND,
                                        "Orden no encontrada");
                }
        }

        // REGISTRAR UNA ORDEN DE TRABAJO
        @Transactional(rollbackFor = Exception.class)
        @PostMapping
        public Object registrarOrden(@RequestBody Map<String, Object> orden) {

                String sql = """
                                INSERT INTO ordenes_trabajo
                                (id_vehiculo, id_mecanico, descripcion_problema)
                                VALUES (?, ?, ?)
                                RETURNING *
                                """;

                try {
                        return jdbcTemplate.queryForMap(
                                        sql,
                                        orden.get("id_vehiculo"),
                                        orden.get("id_mecanico"),
                                        orden.get("descripcion_problema"));
                } catch (org.springframework.dao.DataIntegrityViolationException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "No se pudo registrar la orden. Verifica que el vehículo y el mecánico existan.");
                }
        }

        // AGREGAR UN SERVICIO A UNA ORDEN
        @Transactional(rollbackFor = Exception.class)
        @PostMapping("/{id}/servicios")
        public Object agregarServicio(
                        @PathVariable int id,
                        @RequestBody Map<String, Object> detalle) {

                Integer idServicio = Integer.valueOf(
                                detalle.get("id_servicio").toString());

                Integer cantidad = Integer.valueOf(
                                detalle.get("cantidad").toString());

                if (cantidad <= 0) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "La cantidad debe ser mayor que cero");
                }

                String sql = """
                                INSERT INTO detalle_servicio
                                (id_orden, id_servicio, cantidad, precio_unitario, subtotal)
                                SELECT ?, id_servicio, ?, precio_base, precio_base * ?
                                FROM servicios
                                WHERE id_servicio = ? AND estado = TRUE
                                RETURNING *
                                """;

                try {
                        Object resultado = jdbcTemplate.queryForMap(
                                        sql, id, cantidad, cantidad, idServicio);

                        String actualizarCosto = """
                                        UPDATE ordenes_trabajo
                                        SET costo_estimado = (
                                            SELECT COALESCE(SUM(subtotal), 0)
                                            FROM detalle_servicio
                                            WHERE id_orden = ?
                                        ) + (
                                            SELECT COALESCE(SUM(subtotal), 0)
                                            FROM detalle_repuesto
                                            WHERE id_orden = ?
                                        )
                                        WHERE id_orden = ?
                                        """;

                        jdbcTemplate.update(
                                        actualizarCosto, id, id, id);

                        return resultado;

                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.NOT_FOUND,
                                        "La orden o el servicio no existe, o el servicio está inactivo");
                } catch (org.springframework.dao.DataIntegrityViolationException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "No se pudo agregar el servicio. Verifica que no esté repetido en la orden.");
                }

        }

        // AGREGAR UN REPUESTO A UNA ORDEN
        @Transactional(rollbackFor = Exception.class)
        @PostMapping("/{id}/repuestos")
        public Object agregarRepuesto(
                        @PathVariable int id,
                        @RequestBody Map<String, Object> detalle) {

                Integer idRepuesto = Integer.valueOf(
                                detalle.get("id_repuesto").toString());

                Integer cantidad = Integer.valueOf(
                                detalle.get("cantidad").toString());

                if (cantidad <= 0) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "La cantidad debe ser mayor que cero");
                }

                try {
                        // Consultar y bloquear el repuesto para evitar
                        // que dos operaciones descuenten el mismo stock.
                        String consultarStock = """
                                        SELECT stock
                                        FROM repuestos
                                        WHERE id_repuesto = ?
                                        FOR UPDATE
                                        """;

                        Integer stock = jdbcTemplate.queryForObject(
                                        consultarStock,
                                        Integer.class,
                                        idRepuesto);

                        if (stock == null || stock < cantidad) {
                                throw new ResponseStatusException(
                                                HttpStatus.BAD_REQUEST,
                                                "Stock insuficiente");
                        }

                        String insertar = """
                                        INSERT INTO detalle_repuesto
                                        (id_orden, id_repuesto, cantidad, precio_unitario, subtotal)
                                        SELECT ?, id_repuesto, ?, precio_unitario,
                                               precio_unitario * ?
                                        FROM repuestos
                                        WHERE id_repuesto = ?
                                        RETURNING *
                                        """;

                        Object resultado = jdbcTemplate.queryForMap(
                                        insertar, id, cantidad, cantidad, idRepuesto);

                        String descontar = """
                                        UPDATE repuestos
                                        SET stock = stock - ?
                                        WHERE id_repuesto = ?
                                        """;

                        jdbcTemplate.update(descontar, cantidad, idRepuesto);

                        String actualizarCosto = """
                                        UPDATE ordenes_trabajo
                                        SET costo_estimado = (
                                            SELECT COALESCE(SUM(subtotal), 0)
                                            FROM detalle_servicio
                                            WHERE id_orden = ?
                                        ) + (
                                            SELECT COALESCE(SUM(subtotal), 0)
                                            FROM detalle_repuesto
                                            WHERE id_orden = ?
                                        )
                                        WHERE id_orden = ?
                                        """;

                        jdbcTemplate.update(
                                        actualizarCosto, id, id, id);

                        return resultado;

                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.NOT_FOUND,
                                        "El repuesto no existe");
                } catch (org.springframework.dao.DataIntegrityViolationException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "No se pudo agregar el repuesto. Verifica que no esté repetido en la orden.");
                }

        }

        // FINALIZAR UNA ORDEN DE TRABAJO
        @Transactional(rollbackFor = Exception.class)
        @PutMapping("/{id}/finalizar")
        public Object finalizarOrden(@PathVariable int id) {

                String verificar = """
                                SELECT estado
                                FROM ordenes_trabajo
                                WHERE id_orden = ?
                                """;

                String estado;

                try {
                        estado = jdbcTemplate.queryForObject(
                                        verificar,
                                        String.class,
                                        id);
                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.NOT_FOUND,
                                        "La orden no existe");
                }

                if (!"EN_PROCESO".equals(estado)) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "Solo se pueden finalizar órdenes que estén EN_PROCESO");
                }

                String actualizar = """
                                UPDATE ordenes_trabajo
                                SET estado = 'FINALIZADA',
                                    fecha_finalizacion = CURRENT_TIMESTAMP,
                                    costo_final = (
                                        SELECT
                                            COALESCE((
                                                SELECT SUM(subtotal)
                                                FROM detalle_servicio
                                                WHERE id_orden = ?
                                            ), 0)
                                            +
                                            COALESCE((
                                                SELECT SUM(subtotal)
                                                FROM detalle_repuesto
                                                WHERE id_orden = ?
                                            ), 0)
                                    ),
                                    costo_estimado = (
                                        SELECT
                                            COALESCE((
                                                SELECT SUM(subtotal)
                                                FROM detalle_servicio
                                                WHERE id_orden = ?
                                            ), 0)
                                            +
                                            COALESCE((
                                                SELECT SUM(subtotal)
                                                FROM detalle_repuesto
                                                WHERE id_orden = ?
                                            ), 0)
                                    )
                                WHERE id_orden = ?
                                RETURNING *
                                """;

                return jdbcTemplate.queryForMap(
                                actualizar,
                                id, id, id, id, id);

        }

        // INICIAR UNA ORDEN DE TRABAJO
        @Transactional(rollbackFor = Exception.class)
        @PutMapping("/{id}/iniciar")
        public Object iniciarOrden(@PathVariable int id) {

                String sql = """
                                UPDATE ordenes_trabajo
                                SET estado = 'EN_PROCESO'
                                WHERE id_orden = ?
                                  AND estado = 'PENDIENTE'
                                RETURNING *
                                """;

                try {
                        return jdbcTemplate.queryForMap(sql, id);
                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "La orden no existe o no está en estado PENDIENTE");
                }
        }

        // REGISTRAR EL PAGO COMPLETO DE UNA ORDEN
        @Transactional(rollbackFor = Exception.class)
        @PostMapping("/{id}/pago")
        public Object registrarPago(
                        @PathVariable int id,
                        @RequestBody Map<String, Object> pago) {

                String metodoPago = pago.get("metodo_pago").toString();

                String referencia = pago.get("referencia") == null
                                ? null
                                : pago.get("referencia").toString();

                String consultar = """
                                SELECT estado, costo_final
                                FROM ordenes_trabajo
                                WHERE id_orden = ?
                                """;

                Map<String, Object> orden;

                try {
                        orden = jdbcTemplate.queryForMap(consultar, id);
                } catch (org.springframework.dao.EmptyResultDataAccessException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.NOT_FOUND,
                                        "La orden no existe");
                }

                if (!"FINALIZADA".equals(orden.get("estado"))) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "La orden debe estar FINALIZADA para recibir el pago");
                }

                java.math.BigDecimal costoFinal = (java.math.BigDecimal) orden.get("costo_final");

                if (costoFinal == null || costoFinal.compareTo(
                                java.math.BigDecimal.ZERO) <= 0) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "El costo final debe ser mayor que cero");
                }

                String sql = """
                                INSERT INTO pagos
                                (id_orden, monto, metodo_pago, referencia)
                                VALUES (?, ?, ?, ?)
                                RETURNING *
                                """;

                try {
                        return jdbcTemplate.queryForMap(
                                        sql, id, costoFinal, metodoPago, referencia);
                } catch (org.springframework.dao.DataIntegrityViolationException e) {
                        throw new ResponseStatusException(
                                        HttpStatus.BAD_REQUEST,
                                        "No se pudo registrar el pago. Verifica que la orden no tenga un pago registrado y que el método sea válido.");
                }
        }

        // CONSULTAR ORDENES DETALLADAS MEDIANTE UNA VISTA
        @GetMapping("/detalladas")
        public Object consultarOrdenesDetalladas() {

                String sql = """
                                SELECT *
                                FROM vista_ordenes_detalladas
                                ORDER BY id_orden
                                """;

                return jdbcTemplate.queryForList(sql);
        }

        // CONSULTAR HISTORIAL DE PAGOS MEDIANTE UNA VISTA
        @GetMapping("/historial-pagos")
        public Object consultarHistorialPagos() {

                String sql = """
                                SELECT *
                                FROM vista_historial_pagos
                                ORDER BY fecha_pago DESC
                                """;

                return jdbcTemplate.queryForList(sql);
        }

}
