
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
import java.time.LocalDate;

@RestController
@RequestMapping("/api/mecanicos")
public class MecanicoController {

    private final JdbcTemplate jdbcTemplate;

    public MecanicoController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1. CONSULTAR TODOS LOS MECANICOS
    @GetMapping
    public List<Map<String, Object>> listarMecanicos() {

        String sql = """
                SELECT id_mecanico, nombre, apellido, documento,
                       telefono, email, fecha_contratacion, estado
                FROM public.mecanicos
                ORDER BY id_mecanico
                """;

        return jdbcTemplate.queryForList(sql);
    }

    // 2. CONSULTAR MECANICO POR ID
    @GetMapping("/{id}")
    public Map<String, Object> buscarMecanico(@PathVariable int id) {

        String sql = """
                SELECT id_mecanico, nombre, apellido, documento,
                       telefono, email, fecha_contratacion, estado
                FROM public.mecanicos
                WHERE id_mecanico = ?
                """;

        List<Map<String, Object>> resultado = jdbcTemplate.queryForList(sql, id);

        if (resultado.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Mecanico no encontrado");
        }

        return resultado.get(0);
    }

    // 3. REGISTRAR MECANICO
    @PostMapping
    public Map<String, Object> registrarMecanico(@RequestBody Map<String, Object> mecanico) {

        String sql = """
                    INSERT INTO public.mecanicos
                    (nombre, apellido, documento, telefono, email,
                     fecha_contratacion, estado)
                    VALUES (?, ?, ?, ?, ?, ?, ?)
                    RETURNING id_mecanico, nombre, apellido, documento,
                              telefono, email, fecha_contratacion, estado
                """;

        LocalDate fecha = LocalDate.parse(
                mecanico.get("fecha_contratacion").toString());

        return jdbcTemplate.queryForMap(sql,
                mecanico.get("nombre"),
                mecanico.get("apellido"),
                mecanico.get("documento"),
                mecanico.get("telefono"),
                mecanico.get("email"),
                fecha,
                mecanico.get("estado"));
    }

    // 4. ACTUALIZAR MECANICO
    @PutMapping("/{id}")
    public Map<String, Object> actualizarMecanico(
            @PathVariable int id,
            @RequestBody Map<String, Object> mecanico) {

        String sql = """
                UPDATE public.mecanicos
                SET nombre = ?,
                    apellido = ?,
                    documento = ?,
                    telefono = ?,
                    email = ?,
                    fecha_contratacion = ?,
                    estado = ?
                WHERE id_mecanico = ?
                """;

        String fechaTexto = mecanico.get("fecha_contratacion").toString();

        LocalDate fecha = fechaTexto.length() > 10
                ? java.time.OffsetDateTime.parse(fechaTexto).toLocalDate()
                : LocalDate.parse(fechaTexto);

        int filasActualizadas = jdbcTemplate.update(
                sql,
                mecanico.get("nombre"),
                mecanico.get("apellido"),
                mecanico.get("documento"),
                mecanico.get("telefono"),
                mecanico.get("email"),
                fecha,
                mecanico.get("estado"),
                id);

        if (filasActualizadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Mecanico no encontrado");
        }

        String consulta = """
                SELECT id_mecanico, nombre, apellido, documento,
                       telefono, email, fecha_contratacion, estado
                FROM public.mecanicos
                WHERE id_mecanico = ?
                """;

        return jdbcTemplate.queryForMap(consulta, id);
    }

    // 5. ELIMINAR MECANICO
    @DeleteMapping("/{id}")
    public Map<String, String> eliminarMecanico(@PathVariable int id) {

        String sql = """
                DELETE FROM public.mecanicos
                WHERE id_mecanico = ?
                """;

        int filasEliminadas = jdbcTemplate.update(sql, id);

        if (filasEliminadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Mecanico no encontrado");
        }

        return Map.of("mensaje", "Mecanico eliminado correctamente");
    }
}
