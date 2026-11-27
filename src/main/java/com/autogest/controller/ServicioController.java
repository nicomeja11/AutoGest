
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
@RequestMapping("/api/servicios")
public class ServicioController {

    private final JdbcTemplate jdbcTemplate;

    public ServicioController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1. CONSULTAR TODOS LOS SERVICIOS
    @GetMapping
    public List<Map<String, Object>> listarServicios() {

        String sql = """
                SELECT id_servicio, nombre, descripcion,
                       precio_base, duracion_estimada, estado
                FROM public.servicios
                ORDER BY id_servicio
                """;

        return jdbcTemplate.queryForList(sql);
    }

    // 2. CONSULTAR SERVICIO POR ID
    @GetMapping("/{id}")
    public Map<String, Object> buscarServicio(@PathVariable int id) {

        String sql = """
                SELECT id_servicio, nombre, descripcion,
                       precio_base, duracion_estimada, estado
                FROM public.servicios
                WHERE id_servicio = ?
                """;

        List<Map<String, Object>> resultado = jdbcTemplate.queryForList(sql, id);

        if (resultado.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Servicio no encontrado");
        }

        return resultado.get(0);
    }

    // 3. REGISTRAR SERVICIO
    @PostMapping
    public Map<String, Object> registrarServicio(
            @RequestBody Map<String, Object> servicio) {

        String sql = """
                INSERT INTO public.servicios
                (nombre, descripcion, precio_base,
                 duracion_estimada, estado)
                VALUES (?, ?, ?, ?, ?)
                RETURNING id_servicio, nombre, descripcion,
                          precio_base, duracion_estimada, estado
                """;

        return jdbcTemplate.queryForMap(
                sql,
                servicio.get("nombre"),
                servicio.get("descripcion"),
                servicio.get("precio_base"),
                servicio.get("duracion_estimada"),
                servicio.get("estado"));
    }

    // 4. ACTUALIZAR SERVICIO
    @PutMapping("/{id}")
    public Map<String, Object> actualizarServicio(
            @PathVariable int id,
            @RequestBody Map<String, Object> servicio) {

        String sql = """
                UPDATE public.servicios
                SET nombre = ?,
                    descripcion = ?,
                    precio_base = ?,
                    duracion_estimada = ?,
                    estado = ?
                WHERE id_servicio = ?
                """;

        int filasActualizadas = jdbcTemplate.update(
                sql,
                servicio.get("nombre"),
                servicio.get("descripcion"),
                servicio.get("precio_base"),
                servicio.get("duracion_estimada"),
                servicio.get("estado"),
                id);

        if (filasActualizadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Servicio no encontrado");
        }

        String consulta = """
                SELECT id_servicio, nombre, descripcion,
                       precio_base, duracion_estimada, estado
                FROM public.servicios
                WHERE id_servicio = ?
                """;

        return jdbcTemplate.queryForMap(consulta, id);
    }

    // 5. ELIMINAR SERVICIO
    @DeleteMapping("/{id}")
    public Map<String, String> eliminarServicio(@PathVariable int id) {

        String sql = """
                DELETE FROM public.servicios
                WHERE id_servicio = ?
                """;

        int filasEliminadas = jdbcTemplate.update(sql, id);

        if (filasEliminadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Servicio no encontrado");
        }

        return Map.of("mensaje", "Servicio eliminado correctamente");
    }
}
