
package com.autogest.controller;

import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/repuestos")
public class RepuestoController {

    private final JdbcTemplate jdbcTemplate;

    public RepuestoController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1. CONSULTAR TODOS LOS REPUESTOS
    @GetMapping
    public List<Map<String, Object>> listarRepuestos() {

        String sql = """
                SELECT id_repuesto, nombre, referencia,
                       descripcion, precio_unitario,
                       stock, stock_minimo
                FROM public.repuestos
                ORDER BY id_repuesto
                """;

        return jdbcTemplate.queryForList(sql);
    }

    // 2. CONSULTAR REPUESTO POR ID
    @GetMapping("/{id}")
    public Map<String, Object> buscarRepuesto(@PathVariable int id) {

        String sql = """
                SELECT id_repuesto, nombre, referencia,
                       descripcion, precio_unitario,
                       stock, stock_minimo
                FROM public.repuestos
                WHERE id_repuesto = ?
                """;

        List<Map<String, Object>> resultado = jdbcTemplate.queryForList(sql, id);

        if (resultado.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Repuesto no encontrado");
        }

        return resultado.get(0);
    }

    // 3. REGISTRAR REPUESTO
    @PostMapping
    public Map<String, Object> registrarRepuesto(
            @RequestBody Map<String, Object> repuesto) {

        String sql = """
                INSERT INTO public.repuestos
                (nombre, referencia, descripcion,
                 precio_unitario, stock, stock_minimo)
                VALUES (?, ?, ?, ?, ?, ?)
                RETURNING id_repuesto, nombre, referencia,
                          descripcion, precio_unitario,
                          stock, stock_minimo
                """;

        return jdbcTemplate.queryForMap(
                sql,
                repuesto.get("nombre"),
                repuesto.get("referencia"),
                repuesto.get("descripcion"),
                repuesto.get("precio_unitario"),
                repuesto.get("stock"),
                repuesto.get("stock_minimo"));
    }

    // 4. ACTUALIZAR REPUESTO
    @PutMapping("/{id}")
    public Map<String, Object> actualizarRepuesto(
            @PathVariable int id,
            @RequestBody Map<String, Object> repuesto) {

        String sql = """
                UPDATE public.repuestos
                SET nombre = ?,
                    referencia = ?,
                    descripcion = ?,
                    precio_unitario = ?,
                    stock = ?,
                    stock_minimo = ?
                WHERE id_repuesto = ?
                """;

        int filasActualizadas = jdbcTemplate.update(
                sql,
                repuesto.get("nombre"),
                repuesto.get("referencia"),
                repuesto.get("descripcion"),
                repuesto.get("precio_unitario"),
                repuesto.get("stock"),
                repuesto.get("stock_minimo"),
                id);

        if (filasActualizadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Repuesto no encontrado");
        }

        String consulta = """
                SELECT id_repuesto, nombre, referencia,
                       descripcion, precio_unitario,
                       stock, stock_minimo
                FROM public.repuestos
                WHERE id_repuesto = ?
                """;

        return jdbcTemplate.queryForMap(consulta, id);
    }

    // 5. ELIMINAR REPUESTO
    @DeleteMapping("/{id}")
    public Map<String, String> eliminarRepuesto(@PathVariable int id) {

        String sql = """
                DELETE FROM public.repuestos
                WHERE id_repuesto = ?
                """;

        int filasEliminadas = jdbcTemplate.update(sql, id);

        if (filasEliminadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Repuesto no encontrado");
        }

        return Map.of("mensaje", "Repuesto eliminado correctamente");
    }

    // R3: Subconsulta correlacionada que suma las cantidades de
    // repuestos utilizadas en las órdenes de trabajo.
    // Permite identificar los repuestos cuyo inventario está bajo.
    @GetMapping("/stock-bajo")
    public Object consultarStockBajo() {

        String sql = """
                SELECT
                    r.id_repuesto,
                    r.nombre,
                    r.referencia,
                    r.stock,
                    r.stock_minimo,
                    (
                        SELECT COALESCE(SUM(dr.cantidad), 0)
                        FROM detalle_repuesto dr
                        WHERE dr.id_repuesto = r.id_repuesto
                    ) AS total_utilizado
                FROM repuestos r
                WHERE r.stock <= r.stock_minimo
                ORDER BY r.stock ASC
                """;

        return jdbcTemplate.queryForList(sql);
    }

}
