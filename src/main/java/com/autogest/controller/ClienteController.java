
package com.autogest.controller;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/clientes")
public class ClienteController {

        private final JdbcTemplate jdbcTemplate;

        public ClienteController(JdbcTemplate jdbcTemplate) {
                this.jdbcTemplate = jdbcTemplate;
        }

        // Consultar todos los clientes
        @GetMapping
        public List<Map<String, Object>> listarClientes() {

                String sql = """
                                SELECT id_cliente, nombre, apellido,
                                       documento, telefono, email, direccion
                                FROM public.clientes
                                ORDER BY id_cliente
                                """;

                return jdbcTemplate.queryForList(sql);
        }

        @GetMapping("/{id}")
        public Map<String, Object> buscarCliente(@PathVariable int id) {

                String sql = """
                                SELECT id_cliente, nombre, apellido,
                                       documento, telefono, email, direccion
                                FROM public.clientes
                                WHERE id_cliente = ?
                                """;

                List<Map<String, Object>> resultado = jdbcTemplate.queryForList(sql, id);

                if (resultado.isEmpty()) {
                        throw new org.springframework.web.server.ResponseStatusException(
                                        org.springframework.http.HttpStatus.NOT_FOUND,
                                        "Cliente no encontrado");
                }
                return resultado.get(0);
        }

        @PostMapping
        public Map<String, Object> registrarCliente(
                        @RequestBody Map<String, Object> cliente) {

                String sql = """
                                INSERT INTO public.clientes
                                (nombre, apellido, documento, telefono, email, direccion)
                                VALUES (?, ?, ?, ?, ?, ?)
                                RETURNING id_cliente, nombre, apellido,
                                          documento, telefono, email, direccion
                                """;

                return jdbcTemplate.queryForMap(
                                sql,
                                cliente.get("nombre"),
                                cliente.get("apellido"),
                                cliente.get("documento"),
                                cliente.get("telefono"),
                                cliente.get("email"),
                                cliente.get("direccion"));
        }

        @PutMapping("/{id}")
        public Map<String, Object> actualizarCliente(
                        @PathVariable int id,
                        @RequestBody Map<String, Object> cliente) {

                String sql = """
                                UPDATE public.clientes
                                SET nombre = ?,
                                    apellido = ?,
                                    documento = ?,
                                    telefono = ?,
                                    email = ?,
                                    direccion = ?
                                WHERE id_cliente = ?
                                """;

                int filasActualizadas = jdbcTemplate.update(
                                sql,
                                cliente.get("nombre"),
                                cliente.get("apellido"),
                                cliente.get("documento"),
                                cliente.get("telefono"),
                                cliente.get("email"),
                                cliente.get("direccion"),
                                id);

                if (filasActualizadas == 0) {
                        throw new org.springframework.web.server.ResponseStatusException(
                                        org.springframework.http.HttpStatus.NOT_FOUND,
                                        "Cliente no encontrado");
                }

                String consulta = """
                                SELECT id_cliente, nombre, apellido,
                                       documento, telefono, email, direccion
                                FROM public.clientes
                                WHERE id_cliente = ?
                                """;

                return jdbcTemplate.queryForMap(consulta, id);
        }

        @DeleteMapping("/{id}")
        public Map<String, String> eliminarCliente(@PathVariable int id) {

                String sql = """
                                DELETE FROM public.clientes
                                WHERE id_cliente = ?
                                """;

                int filasEliminadas = jdbcTemplate.update(sql, id);

                if (filasEliminadas == 0) {
                        throw new org.springframework.web.server.ResponseStatusException(
                                        org.springframework.http.HttpStatus.NOT_FOUND,
                                        "Cliente no encontrado");
                }

                return Map.of("mensaje", "Cliente eliminado correctamente");
        }

}
