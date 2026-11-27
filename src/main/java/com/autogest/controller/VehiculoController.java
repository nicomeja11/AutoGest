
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
@RequestMapping("/api/vehiculos")
public class VehiculoController {

    private final JdbcTemplate jdbcTemplate;

    public VehiculoController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1. CONSULTAR TODOS LOS VEHICULOS
    @GetMapping
    public List<Map<String, Object>> listarVehiculos() {

        String sql = """
                SELECT id_vehiculo, id_cliente, placa, marca,
                       modelo, anio, color, kilometraje
                FROM public.vehiculos
                ORDER BY id_vehiculo
                """;

        return jdbcTemplate.queryForList(sql);
    }

    // 2. CONSULTAR VEHICULO POR ID
    @GetMapping("/{id}")
    public Map<String, Object> buscarVehiculo(@PathVariable int id) {

        String sql = """
                SELECT id_vehiculo, id_cliente, placa, marca,
                       modelo, anio, color, kilometraje
                FROM public.vehiculos
                WHERE id_vehiculo = ?
                """;

        List<Map<String, Object>> resultado = jdbcTemplate.queryForList(sql, id);

        if (resultado.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Vehiculo no encontrado");
        }

        return resultado.get(0);
    }

    // 3. REGISTRAR VEHICULO
    @PostMapping
    public Map<String, Object> registrarVehiculo(
            @RequestBody Map<String, Object> vehiculo) {

        String sql = """
                INSERT INTO public.vehiculos
                (id_cliente, placa, marca, modelo, anio, color, kilometraje)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                RETURNING id_vehiculo, id_cliente, placa, marca,
                          modelo, anio, color, kilometraje
                """;

        return jdbcTemplate.queryForMap(
                sql,
                vehiculo.get("id_cliente"),
                vehiculo.get("placa"),
                vehiculo.get("marca"),
                vehiculo.get("modelo"),
                vehiculo.get("anio"),
                vehiculo.get("color"),
                vehiculo.get("kilometraje"));
    }

    // 4. ACTUALIZAR VEHICULO
    @PutMapping("/{id}")
    public Map<String, Object> actualizarVehiculo(
            @PathVariable int id,
            @RequestBody Map<String, Object> vehiculo) {

        String sql = """
                UPDATE public.vehiculos
                SET id_cliente = ?,
                    placa = ?,
                    marca = ?,
                    modelo = ?,
                    anio = ?,
                    color = ?,
                    kilometraje = ?
                WHERE id_vehiculo = ?
                """;

        int filasActualizadas = jdbcTemplate.update(
                sql,
                vehiculo.get("id_cliente"),
                vehiculo.get("placa"),
                vehiculo.get("marca"),
                vehiculo.get("modelo"),
                vehiculo.get("anio"),
                vehiculo.get("color"),
                vehiculo.get("kilometraje"),
                id);

        if (filasActualizadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Vehiculo no encontrado");
        }

        String consulta = """
                SELECT id_vehiculo, id_cliente, placa, marca,
                       modelo, anio, color, kilometraje
                FROM public.vehiculos
                WHERE id_vehiculo = ?
                """;

        return jdbcTemplate.queryForMap(consulta, id);
    }

    // 5. ELIMINAR VEHICULO
    @DeleteMapping("/{id}")
    public Map<String, String> eliminarVehiculo(@PathVariable int id) {

        String sql = """
                DELETE FROM public.vehiculos
                WHERE id_vehiculo = ?
                """;

        int filasEliminadas = jdbcTemplate.update(sql, id);

        if (filasEliminadas == 0) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Vehiculo no encontrado");
        }

        return Map.of("mensaje", "Vehiculo eliminado correctamente");
    }

    // R3: Subconsulta correlacionada que cuenta las órdenes
    // de trabajo asociadas a cada vehículo del cliente consultado.
    // Permite obtener el número de órdenes sin realizar consultas
    // adicionales desde el frontend.
    @GetMapping("/cliente/{idCliente}/resumen")
    public Object consultarVehiculosCliente(
            @PathVariable int idCliente) {

        String sql = """
                SELECT
                    v.id_vehiculo,
                    v.placa,
                    v.marca,
                    v.modelo,
                    v.anio,
                    v.color,
                    v.kilometraje,
                    (
                        SELECT COUNT(*)
                        FROM ordenes_trabajo ot
                        WHERE ot.id_vehiculo = v.id_vehiculo
                    ) AS total_ordenes
                FROM vehiculos v
                WHERE v.id_cliente = ?
                ORDER BY v.id_vehiculo
                """;

        return jdbcTemplate.queryForList(sql, idCliente);
    }

}
