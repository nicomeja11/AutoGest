# AutoGest - Sistema de Gestión de Taller Automotriz

## 1. Descripción del proyecto

AutoGest es un sistema de información desarrollado para gestionar las operaciones principales de un taller automotriz. Permite administrar clientes, vehículos, mecánicos, servicios, repuestos, órdenes de trabajo y pagos.

El sistema busca facilitar el seguimiento de las reparaciones, controlar el inventario de repuestos, calcular los costos de los trabajos y registrar los pagos realizados por los clientes.

### Objetivo general

Desarrollar un sistema que permita administrar de manera organizada los procesos de un taller automotriz mediante una aplicación web conectada a una base de datos PostgreSQL.

## 2. Integrante

- **Nombre:** Nicolás Melo Jaimes
- **Carrera:** Ingeniería de Sistemas

## 3. Tecnologías utilizadas

- **Lenguaje de programación:** Java 21.
- **Framework backend:** Spring Boot.
- **Gestor de base de datos:** PostgreSQL 18.
- **Acceso a datos:** JDBC.
- **Frontend:** HTML, CSS y JavaScript.
- **Herramientas:** pgAdmin, Maven y Git.
- **Control de versiones:** GitHub.

## 4. Requisitos previos

Para ejecutar el proyecto se necesita:

- Java JDK 21.
- PostgreSQL 18 o compatible.
- pgAdmin (opcional, para administrar la base de datos).
- Git.
- Maven Wrapper incluido en el proyecto.

## 5. Instalación y ejecución

### 5.1 Clonar el repositorio

```bash
git clone https://github.com/nicomeja11/AutoGest.git
cd AutoGest
```

### 5.2 Crear la base de datos

Desde PostgreSQL o pgAdmin, crear una base de datos llamada:

```sql
CREATE DATABASE autogest;
```

### 5.3 Ejecutar los scripts SQL

Dentro de la carpeta `sql` se encuentran los scripts necesarios para configurar la base de datos.

Ejecutar los archivos en el siguiente orden:

1. `sql/01_esquema.sql`: crea las tablas, restricciones, relaciones y vistas de la base de datos.
2. `sql/02_datos.sql`: inserta los datos de prueba.

Los scripts deben ejecutarse sobre la base de datos vacía `autogest`.

### 5.4 Configurar la conexión

El archivo de configuración se encuentra en:

`src/main/resources/application.properties`

La contraseña de PostgreSQL se configura mediante la variable de entorno `DB_PASSWORD`.

En PowerShell se puede establecer así:

```powershell
$env:DB_PASSWORD="postgres"
```

Se debe utilizar la contraseña local del usuario de PostgreSQL. No se debe publicar esta contraseña en GitHub.

También se debe verificar que la configuración de conexión corresponda al servidor PostgreSQL instalado.

### 5.5 Ejecutar el proyecto

Desde la carpeta principal del proyecto, ejecutar:

En Windows:

```powershell
.\mvnw.cmd spring-boot:run
```

Una vez iniciado el servidor, ingresar desde el navegador a:

http://localhost:8080

## 6. Estructura del proyecto

```text
AutoGest/
│
├── docs/
│   └── diagrama_er.png
│
├── sql/
│   ├── 01_esquema.sql
│   └── 02_datos.sql
│
├── src/
│   └── main/
│       ├── java/
│       │   └── ... controladores y clases del backend
│       │
│       └── resources/
│           ├── static/
│           │   ├── index.html
│           │   ├── styles.css
│           │   └── app.js
│           │
│           └── application.properties
│
├── .gitignore
├── mvnw
├── mvnw.cmd
├── pom.xml
└── README.md
```

## 7. Diagrama entidad-relación

El siguiente diagrama representa la estructura de la base de datos de AutoGest, incluyendo las entidades, atributos, claves primarias, claves foráneas y relaciones.

![Diagrama entidad-relación de AutoGest](docs/diagrama_er.png)

## 8. Modelo de base de datos

La base de datos está compuesta por 11 tablas:

| Tabla | Descripción |
|---|---|
| clientes | Almacena la información de los clientes. |
| vehiculos | Registra los vehículos pertenecientes a los clientes. |
| mecanicos | Contiene la información de los mecánicos. |
| especialidades | Registra las especialidades disponibles. |
| mecanico_especialidad | Relaciona los mecánicos con sus especialidades. |
| servicios | Almacena los servicios ofrecidos por el taller. |
| repuestos | Administra el inventario de repuestos. |
| ordenes_trabajo | Registra las órdenes de reparación. |
| detalle_servicio | Registra los servicios asociados a cada orden. |
| detalle_repuesto | Registra los repuestos utilizados en cada orden. |
| pagos | Almacena los pagos de las órdenes finalizadas. |

## 9. Funcionalidades principales (CRUD)

El sistema implementa operaciones CRUD completas para las siguientes entidades:

- Clientes.
- Vehículos.
- Mecánicos.
- Servicios.
- Repuestos.

Cada entidad permite:

- Consultar todos los registros.
- Consultar un registro por su identificador.
- Crear registros.
- Actualizar registros.
- Eliminar registros.

## 10. Funcionalidades específicas del sistema (R5)

Además de las operaciones CRUD, AutoGest implementa las siguientes funcionalidades propias del dominio de un taller automotriz.

### 10.1 Crear órdenes de trabajo

Permite registrar una nueva orden de trabajo asociando un vehículo con un mecánico y almacenando la descripción del problema reportado.

- **Endpoint:** `POST /api/ordenes`
- **Tablas consultadas:** `vehiculos`, `mecanicos`.
- **Tabla modificada:** `ordenes_trabajo`.

### 10.2 Agregar servicios a una orden

Permite asociar servicios disponibles a una orden de trabajo, calcular sus subtotales y actualizar el costo estimado de la reparación.

- **Endpoint:** `POST /api/ordenes/{id}/servicios`
- **Tablas consultadas:** `servicios`, `ordenes_trabajo`.
- **Tablas modificadas:** `detalle_servicio`, `ordenes_trabajo`.

### 10.3 Agregar repuestos a una orden y controlar inventario

Permite agregar repuestos a una orden de trabajo, verificar que exista suficiente inventario, descontar las unidades utilizadas y actualizar el costo estimado.

- **Endpoint:** `POST /api/ordenes/{id}/repuestos`
- **Tablas consultadas:** `repuestos`, `ordenes_trabajo`.
- **Tablas modificadas:** `detalle_repuesto`, `repuestos`, `ordenes_trabajo`.

### 10.4 Iniciar y finalizar reparaciones

Permite cambiar el estado de una orden de trabajo. Al iniciar, pasa de PENDIENTE a EN_PROCESO. Al finalizar, se registra la fecha de finalización y se calcula el costo final de la reparación.

- **Endpoint para iniciar:** `PUT /api/ordenes/{id}/iniciar`
- **Endpoint para finalizar:** `PUT /api/ordenes/{id}/finalizar`
- **Tabla modificada:** `ordenes_trabajo`.
- **Tablas consultadas:** `detalle_servicio`, `detalle_repuesto`.

### 10.5 Registrar el pago completo de una orden

Permite registrar el pago total de una orden finalizada. El sistema obtiene el valor directamente del costo final de la orden y evita registrar más de un pago para la misma orden.

- **Endpoint:** `POST /api/ordenes/{id}/pago`
- **Tabla consultada:** `ordenes_trabajo`.
- **Tabla modificada:** `pagos`.

## 11. Endpoints de la API

La API REST permite la comunicación entre el frontend y el backend.

### 11.1 Clientes

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/clientes` | Consultar todos los clientes. |
| GET | `/api/clientes/{id}` | Consultar un cliente por ID. |
| POST | `/api/clientes` | Registrar un cliente. |
| PUT | `/api/clientes/{id}` | Actualizar un cliente. |
| DELETE | `/api/clientes/{id}` | Eliminar un cliente. |

### 11.2 Vehículos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/vehiculos` | Consultar todos los vehículos. |
| GET | `/api/vehiculos/{id}` | Consultar un vehículo por ID. |
| POST | `/api/vehiculos` | Registrar un vehículo. |
| PUT | `/api/vehiculos/{id}` | Actualizar un vehículo. |
| DELETE | `/api/vehiculos/{id}` | Eliminar un vehículo. |
| GET | `/api/vehiculos/cliente/{idCliente}/resumen` | Consultar vehículos de un cliente con el resumen de sus órdenes. |

### 11.3 Mecánicos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/mecanicos` | Consultar todos los mecánicos. |
| GET | `/api/mecanicos/{id}` | Consultar un mecánico por ID. |
| POST | `/api/mecanicos` | Registrar un mecánico. |
| PUT | `/api/mecanicos/{id}` | Actualizar un mecánico. |
| DELETE | `/api/mecanicos/{id}` | Eliminar un mecánico. |

### 11.4 Servicios

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/servicios` | Consultar todos los servicios. |
| GET | `/api/servicios/{id}` | Consultar un servicio por ID. |
| POST | `/api/servicios` | Registrar un servicio. |
| PUT | `/api/servicios/{id}` | Actualizar un servicio. |
| DELETE | `/api/servicios/{id}` | Eliminar un servicio. |

### 11.5 Repuestos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/repuestos` | Consultar todos los repuestos. |
| GET | `/api/repuestos/{id}` | Consultar un repuesto por ID. |
| POST | `/api/repuestos` | Registrar un repuesto. |
| PUT | `/api/repuestos/{id}` | Actualizar un repuesto. |
| DELETE | `/api/repuestos/{id}` | Eliminar un repuesto. |
| GET | `/api/repuestos/stock-bajo` | Consultar repuestos con inventario bajo. |

### 11.6 Órdenes de trabajo

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/ordenes` | Consultar todas las órdenes. |
| GET | `/api/ordenes/{id}` | Consultar una orden por ID. |
| POST | `/api/ordenes` | Crear una orden de trabajo. |
| POST | `/api/ordenes/{id}/servicios` | Agregar un servicio a una orden. |
| POST | `/api/ordenes/{id}/repuestos` | Agregar un repuesto a una orden. |
| PUT | `/api/ordenes/{id}/iniciar` | Iniciar una reparación. |
| PUT | `/api/ordenes/{id}/finalizar` | Finalizar una reparación. |
| POST | `/api/ordenes/{id}/pago` | Registrar el pago completo de una orden. |
| GET | `/api/ordenes/detalladas` | Consultar órdenes mediante una vista. |
| GET | `/api/ordenes/historial-pagos` | Consultar el historial de pagos mediante una vista. |

## 12. Consultas con subconsultas (R3)

El sistema implementa dos endpoints que utilizan subconsultas en PostgreSQL:

1. **Resumen de vehículos por cliente:** `/api/vehiculos/cliente/{idCliente}/resumen`. Utiliza una subconsulta para contar las órdenes de trabajo asociadas a cada vehículo.
2. **Repuestos con stock bajo:** `/api/repuestos/stock-bajo`. Utiliza una subconsulta para calcular las cantidades utilizadas de cada repuesto.

## 13. Vistas de PostgreSQL (R4)

Se implementaron dos vistas para facilitar la consulta de información relacionada.

### 13.1 vista_ordenes_detalladas

Relaciona las órdenes de trabajo con los vehículos, clientes y mecánicos.

- **Endpoint:** `GET /api/ordenes/detalladas`.
- **Tablas utilizadas:** `ordenes_trabajo`, `vehiculos`, `clientes`, `mecanicos`.

### 13.2 vista_historial_pagos

Relaciona los pagos con las órdenes de trabajo, vehículos y clientes.

- **Endpoint:** `GET /api/ordenes/historial-pagos`.
- **Tablas utilizadas:** `pagos`, `ordenes_trabajo`, `vehiculos`, `clientes`.

## 14. Interfaz de usuario

AutoGest cuenta con una interfaz web desarrollada con HTML, CSS y JavaScript, conectada a la API REST.

Desde la interfaz se pueden administrar:

- Clientes.
- Vehículos.
- Mecánicos.
- Servicios.
- Repuestos.
- Órdenes de trabajo.
- Pagos.

También permite visualizar información general del taller, registrar reparaciones y mostrar mensajes de respuesta cuando ocurre un error en las operaciones.

## 15. Manejo de transacciones y consistencia

El sistema utiliza transacciones para proteger operaciones que modifican varias tablas relacionadas.

Por ejemplo, al agregar repuestos a una orden se verifica el inventario y se descuenta la cantidad utilizada. Si ocurre un error durante la operación, los cambios se revierten para evitar inconsistencias.

También se controla que una orden no reciba más de un pago y que el pago corresponda al costo final de la reparación.

## 16. Repositorio

El código fuente y los archivos del proyecto se encuentran disponibles en GitHub:

https://github.com/nicomeja11/AutoGest

---

**Proyecto académico - Bases de Datos - 2026-3**