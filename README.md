
# AutoGest - Sistema de Gestión de Taller Automotriz

## 1. Descripción del proyecto

AutoGest es un sistema de información diseñado para administrar las operaciones de un taller automotriz. Permite gestionar clientes, vehículos, mecánicos, especialidades, servicios, repuestos, órdenes de trabajo y pagos.

El sistema facilita el seguimiento de las reparaciones, el control del inventario de repuestos y el registro de los pagos realizados por los clientes.

## 2. Tecnologías utilizadas

- Java 21
- Spring Boot
- Spring JDBC (JdbcTemplate)
- PostgreSQL 18
- HTML
- CSS
- JavaScript
- Maven
- Git y GitHub

## 3. Funcionalidades principales

- Gestión de clientes.
- Gestión de vehículos.
- Gestión de mecánicos.
- Gestión de servicios.
- Gestión de repuestos e inventario.
- Registro y seguimiento de órdenes de trabajo.
- Adición de servicios y repuestos a las órdenes.
- Inicio y finalización de reparaciones.
- Registro de pagos completos.
- Consulta del historial de pagos.
- Consulta de información mediante vistas y subconsultas SQL.

## 4. Estructura del proyecto

```text
AutoGest/
├── sql/
│   ├── 01_esquema.sql
│   └── 02_datos.sql
├── src/
│   ├── main/
│   │   ├── java/com/autogest/
│   │   │   ├── controller/
│   │   │   └── AutogestApplication.java
│   │   └── resources/
│   │       ├── static/
│   │       └── application.properties
│   └── test/
├── pom.xml
├── mvnw
├── mvnw.cmd
├── .gitignore
└── README.md
```

## 5. Requisitos para ejecutar el proyecto

- Java JDK 21.
- PostgreSQL 18.
- Base de datos PostgreSQL llamada `autogest`.
- Maven Wrapper incluido en el proyecto.

## 6. Instalación y configuración

### 6.1 Crear la base de datos

Crear una base de datos llamada `autogest` en PostgreSQL.

### 6.2 Ejecutar los scripts SQL

Ejecutar los archivos en el siguiente orden:

1. `sql/01_esquema.sql`
2. `sql/02_datos.sql`

### 6.3 Configurar la conexión

Configurar las propiedades de conexión en:

`src/main/resources/application.properties`

La contraseña de PostgreSQL debe suministrarse mediante la variable de entorno `DB_PASSWORD`.

### 6.4 Ejecutar la aplicación

Desde la carpeta principal del proyecto, ejecutar:

```bash
./mvnw spring-boot:run
```

En Windows PowerShell:

```powershell
.\mvnw.cmd spring-boot:run
```

La aplicación estará disponible en:

http://localhost:8080

## 7. API REST

La aplicación dispone de endpoints REST para gestionar las entidades principales del sistema.

| Recurso | Endpoint |
|---|---|
| Clientes | `/api/clientes` |
| Vehículos | `/api/vehiculos` |
| Mecánicos | `/api/mecanicos` |
| Servicios | `/api/servicios` |
| Repuestos | `/api/repuestos` |
| Órdenes | `/api/ordenes` |
| Órdenes detalladas | `/api/ordenes/detalladas` |
| Historial de pagos | `/api/ordenes/historial-pagos` |

## 8. Autor

Proyecto académico desarrollado para la asignatura Bases de Datos.

## 9. Repositorio

https://github.com/nicomeja11/AutoGest
