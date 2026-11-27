
const API_URL = "http://localhost:8080/api";

// NAVEGACION ENTRE SECCIONES
const botones = document.querySelectorAll(".nav-btn");
const secciones = document.querySelectorAll(".content-section");
const titulo = document.getElementById("page-title");

botones.forEach(boton => {
    boton.addEventListener("click", () => {

        const seccion = boton.dataset.section;

        botones.forEach(b => b.classList.remove("active"));
        boton.classList.add("active");

        secciones.forEach(s => s.classList.remove("active"));
        document.getElementById(seccion).classList.add("active");

        titulo.textContent = boton.textContent.trim();

        if (seccion === "clientes") {
            cargarClientes();
        }

        if (seccion === "vehiculos") {
            cargarVehiculos();
        }

        if (seccion === "mecanicos") {
            cargarMecanicos();
        }

        if (seccion === "servicios") {
            cargarServicios();
        }

        if (seccion === "repuestos") {
            cargarRepuestos();
        }

        if (seccion === "ordenes") {
            cargarOrdenes();
        }

        if (seccion === "pagos") {
            cargarPagos();
            cargarOrdenesParaPago();
        }
    });
});

// CONSULTAR DATOS PARA EL PANEL PRINCIPAL
async function cargarResumen() {
    try {
        const [clientes, vehiculos, mecanicos, ordenes] = await Promise.all([
            fetch(`${API_URL}/clientes`),
            fetch(`${API_URL}/vehiculos`),
            fetch(`${API_URL}/mecanicos`),
            fetch(`${API_URL}/ordenes`)
        ]);

        if (!clientes.ok || !vehiculos.ok ||
            !mecanicos.ok || !ordenes.ok) {
            throw new Error("No fue posible consultar los datos");
        }

        const datos = await Promise.all([
            clientes.json(),
            vehiculos.json(),
            mecanicos.json(),
            ordenes.json()
        ]);

        document.getElementById("total-clientes").textContent = datos[0].length;
        document.getElementById("total-vehiculos").textContent = datos[1].length;
        document.getElementById("total-mecanicos").textContent = datos[2].length;
        document.getElementById("total-ordenes").textContent = datos[3].length;

    } catch (error) {
        console.error("Error al cargar el resumen:", error);
    }
}

cargarResumen();

// CONSULTAR CLIENTES

async function cargarClientes() {
    try {
        const respuesta = await fetch(`${API_URL}/clientes`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar clientes");
        }

        const clientes = await respuesta.json();
        const tabla = document.getElementById("tabla-clientes");

        tabla.innerHTML = "";

        clientes.forEach(cliente => {
            tabla.innerHTML += `
                <tr>
                    <td>${cliente.id_cliente}</td>
                    <td>${cliente.nombre}</td>
                    <td>${cliente.apellido}</td>
                    <td>${cliente.documento}</td>
                    <td>${cliente.telefono}</td>
                    <td>${cliente.email}</td>
                    <td>
                        <button class="btn-edit"
                            onclick="editarCliente(${cliente.id_cliente})">
                            Editar
                        </button>

                        <button class="btn-delete"
                            onclick="eliminarCliente(${cliente.id_cliente})">
                            Eliminar
                        </button>
                    </td>
                </tr>
            `;
        });

    } catch (error) {
        console.error("Error al cargar clientes:", error);
        alert("No fue posible cargar los clientes");
    }
}


// MOSTRAR FORMULARIO DE CLIENTE
function mostrarFormularioCliente() {
    document.getElementById("formulario-cliente").style.display = "block";
}

// OCULTAR FORMULARIO DE CLIENTE
function ocultarFormularioCliente() {
    document.getElementById("formulario-cliente").style.display = "none";
    document.getElementById("form-cliente").reset();

    idClienteEditando = null;

    document.getElementById("titulo-form-cliente").textContent =
        "Registrar nuevo cliente";

    document.getElementById("btn-guardar-cliente").textContent =
        "Guardar cliente";
}

// REGISTRAR CLIENTE
document.getElementById("form-cliente").addEventListener("submit", async function (event) {

    event.preventDefault();

    const cliente = {
        nombre: document.getElementById("nombre").value.trim(),
        apellido: document.getElementById("apellido").value.trim(),
        documento: document.getElementById("documento").value.trim(),
        telefono: document.getElementById("telefono").value.trim(),
        email: document.getElementById("email").value.trim(),
        direccion: document.getElementById("direccion").value.trim()
    };

    try {
        const url = idClienteEditando
            ? `${API_URL}/clientes/${idClienteEditando}`
            : `${API_URL}/clientes`;

        const metodo = idClienteEditando ? "PUT" : "POST";

        const respuesta = await fetch(url, {
            method: metodo,
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(cliente)
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado || "No fue posible guardar el cliente");
        }

        alert(idClienteEditando
            ? "¡Cliente actualizado correctamente!"
            : "¡Cliente registrado correctamente!");

        idClienteEditando = null;

        document.getElementById("form-cliente").reset();
        document.getElementById("titulo-form-cliente").textContent =
            "Registrar nuevo cliente";
        document.getElementById("btn-guardar-cliente").textContent =
            "Guardar cliente";

        ocultarFormularioCliente();

        await cargarClientes();
        await cargarResumen();

    } catch (error) {
        console.error("Error al guardar cliente:", error);
        alert("Error: " + error.message);
    }

});


// IDENTIFICADOR DEL CLIENTE QUE SE ESTA EDITANDO
let idClienteEditando = null;

// CARGAR DATOS DEL CLIENTE EN EL FORMULARIO
async function editarCliente(id) {

    try {
        const respuesta = await fetch(`${API_URL}/clientes/${id}`);

        if (!respuesta.ok) {
            throw new Error("No se pudo consultar el cliente");
        }

        const cliente = await respuesta.json();

        idClienteEditando = id;

        document.getElementById("nombre").value = cliente.nombre;
        document.getElementById("apellido").value = cliente.apellido;
        document.getElementById("documento").value = cliente.documento;
        document.getElementById("telefono").value = cliente.telefono;
        document.getElementById("email").value = cliente.email;
        document.getElementById("direccion").value = cliente.direccion;

        document.getElementById("titulo-form-cliente").textContent =
            "Editar cliente";

        document.getElementById("btn-guardar-cliente").textContent =
            "Actualizar cliente";

        document.getElementById("formulario-cliente").style.display = "block";

        document.getElementById("formulario-cliente").scrollIntoView({
            behavior: "smooth"
        });

    } catch (error) {
        console.error(error);
        alert("No fue posible cargar los datos del cliente");
    }
}


async function eliminarCliente(id) {

    const confirmar = confirm(
        "¿Estás seguro de que deseas eliminar este cliente?"
    );

    if (!confirmar) {
        return;
    }

    try {
        const respuesta = await fetch(`${API_URL}/clientes/${id}`, {
            method: "DELETE"
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado || "No fue posible eliminar el cliente");
        }

        alert("¡Cliente eliminado correctamente!");

        await cargarClientes();
        await cargarResumen();

    } catch (error) {
        console.error("Error al eliminar cliente:", error);
        alert("No se pudo eliminar el cliente: " + error.message);
    }
}


// ==========================================
// GESTION DE VEHICULOS
// ==========================================

// Identificador del vehiculo que se esta editando
let idVehiculoEditando = null;


// CONSULTAR VEHICULOS
async function cargarVehiculos() {

    try {

        const respuesta = await fetch(`${API_URL}/vehiculos`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar vehículos");
        }

        const vehiculos = await respuesta.json();

        const tabla = document.getElementById("tabla-vehiculos");

        tabla.innerHTML = "";

        vehiculos.forEach(vehiculo => {

            tabla.innerHTML += `
                <tr>
                    <td>${vehiculo.id_vehiculo}</td>
                    <td>${vehiculo.id_cliente}</td>
                    <td>${vehiculo.placa}</td>
                    <td>${vehiculo.marca}</td>
                    <td>${vehiculo.modelo}</td>
                    <td>${vehiculo.anio}</td>
                    <td>${vehiculo.color}</td>
                    <td>${vehiculo.kilometraje}</td>

                    <td>
                        <button class="btn-edit"
                            onclick="editarVehiculo(${vehiculo.id_vehiculo})">
                            Editar
                        </button>

                        <button class="btn-delete"
                            onclick="eliminarVehiculo(${vehiculo.id_vehiculo})">
                            Eliminar
                        </button>
                    </td>
                </tr>
            `;
        });

    } catch (error) {

        console.error("Error al cargar vehículos:", error);

        alert("No fue posible cargar los vehículos");
    }
}


// MOSTRAR FORMULARIO
async function mostrarFormularioVehiculo() {

    await cargarListaClientes();

    document.getElementById("formulario-vehiculo").style.display = "block";

}


// OCULTAR FORMULARIO
function ocultarFormularioVehiculo() {

    document.getElementById("formulario-vehiculo").style.display = "none";

    document.getElementById("form-vehiculo").reset();

    idVehiculoEditando = null;

    document.getElementById("titulo-form-vehiculo").textContent =
        "Registrar nuevo vehículo";

    document.getElementById("btn-guardar-vehiculo").textContent =
        "Guardar vehículo";
}


// CARGAR CLIENTES EN LA LISTA DESPLEGABLE
async function cargarListaClientes() {

    try {

        const respuesta = await fetch(`${API_URL}/clientes`);

        if (!respuesta.ok) {
            throw new Error("No fue posible consultar los clientes");
        }

        const clientes = await respuesta.json();

        const selector = document.getElementById("id_cliente");

        selector.innerHTML = `
            <option value="">Selecciona un cliente</option>
        `;

        clientes.forEach(cliente => {

            selector.innerHTML += `
                <option value="${cliente.id_cliente}">
                    ${cliente.nombre} ${cliente.apellido}
                </option>
            `;
        });

    } catch (error) {

        console.error("Error al cargar clientes:", error);

        alert("No fue posible cargar la lista de clientes");
    }
}


// REGISTRAR O ACTUALIZAR VEHICULO
document.getElementById("form-vehiculo").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const vehiculo = {

            id_cliente: Number(
                document.getElementById("id_cliente").value
            ),

            placa: document.getElementById("placa").value.trim(),

            marca: document.getElementById("marca").value.trim(),

            modelo: document.getElementById("modelo").value.trim(),

            anio: Number(document.getElementById("anio").value),

            color: document.getElementById("color").value.trim(),

            kilometraje: Number(
                document.getElementById("kilometraje").value
            )
        };

        try {

            const url = idVehiculoEditando
                ? `${API_URL}/vehiculos/${idVehiculoEditando}`
                : `${API_URL}/vehiculos`;

            const metodo = idVehiculoEditando ? "PUT" : "POST";

            const respuesta = await fetch(url, {

                method: metodo,

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(vehiculo)
            });

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(
                    resultado || "No fue posible guardar el vehículo"
                );
            }

            alert(
                idVehiculoEditando
                    ? "¡Vehículo actualizado correctamente!"
                    : "¡Vehículo registrado correctamente!"
            );

            ocultarFormularioVehiculo();

            await cargarVehiculos();

            await cargarResumen();

        } catch (error) {

            console.error("Error al guardar vehículo:", error);

            alert("Error: " + error.message);
        }
    }
);


// EDITAR VEHICULO
async function editarVehiculo(id) {

    try {

        const respuesta = await fetch(`${API_URL}/vehiculos/${id}`);

        if (!respuesta.ok) {
            throw new Error("No se pudo consultar el vehículo");
        }

        const vehiculo = await respuesta.json();

        await cargarListaClientes();

        idVehiculoEditando = id;

        document.getElementById("id_cliente").value =
            vehiculo.id_cliente;

        document.getElementById("placa").value =
            vehiculo.placa;

        document.getElementById("marca").value =
            vehiculo.marca;

        document.getElementById("modelo").value =
            vehiculo.modelo;

        document.getElementById("anio").value =
            vehiculo.anio;

        document.getElementById("color").value =
            vehiculo.color;

        document.getElementById("kilometraje").value =
            vehiculo.kilometraje;

        document.getElementById("titulo-form-vehiculo").textContent =
            "Editar vehículo";

        document.getElementById("btn-guardar-vehiculo").textContent =
            "Actualizar vehículo";

        document.getElementById("formulario-vehiculo").style.display =
            "block";

        document.getElementById("formulario-vehiculo").scrollIntoView({
            behavior: "smooth"
        });

    } catch (error) {

        console.error("Error al editar vehículo:", error);

        alert("No fue posible cargar los datos del vehículo");
    }
}


// ELIMINAR VEHICULO
async function eliminarVehiculo(id) {

    const confirmar = confirm(
        "¿Estás seguro de que deseas eliminar este vehículo?"
    );

    if (!confirmar) {
        return;
    }

    try {

        const respuesta = await fetch(`${API_URL}/vehiculos/${id}`, {
            method: "DELETE"
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(
                resultado || "No fue posible eliminar el vehículo"
            );
        }

        alert("¡Vehículo eliminado correctamente!");

        await cargarVehiculos();

        await cargarResumen();

    } catch (error) {

        console.error("Error al eliminar vehículo:", error);

        alert("No se pudo eliminar el vehículo: " + error.message);
    }
}


// ==========================================
// GESTION DE MECANICOS
// ==========================================

// Identificador del mecanico que se esta editando
let idMecanicoEditando = null;


// CONSULTAR MECANICOS
async function cargarMecanicos() {

    try {

        const respuesta = await fetch(`${API_URL}/mecanicos`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar mecánicos");
        }

        const mecanicos = await respuesta.json();

        const tabla = document.getElementById("tabla-mecanicos");

        tabla.innerHTML = "";

        mecanicos.forEach(mecanico => {

            tabla.innerHTML += `
                <tr>
                    <td>${mecanico.id_mecanico}</td>
                    <td>${mecanico.nombre}</td>
                    <td>${mecanico.apellido}</td>
                    <td>${mecanico.documento}</td>
                    <td>${mecanico.telefono}</td>
                    <td>${mecanico.email}</td>
                    <td>${String(mecanico.fecha_contratacion).substring(0, 10)}</td>
                    <td>${mecanico.estado}</td>

                    <td>
                        <button class="btn-edit"
                            onclick="editarMecanico(${mecanico.id_mecanico})">
                            Editar
                        </button>

                        <button class="btn-delete"
                            onclick="eliminarMecanico(${mecanico.id_mecanico})">
                            Eliminar
                        </button>
                    </td>
                </tr>
            `;

        });

    } catch (error) {

        console.error("Error al cargar mecánicos:", error);

        alert("No fue posible cargar los mecánicos");
    }
}


// MOSTRAR FORMULARIO
function mostrarFormularioMecanico() {

    document.getElementById("formulario-mecanico").style.display = "block";

}


// OCULTAR FORMULARIO
function ocultarFormularioMecanico() {

    document.getElementById("formulario-mecanico").style.display = "none";

    document.getElementById("form-mecanico").reset();

    idMecanicoEditando = null;

    document.getElementById("titulo-form-mecanico").textContent =
        "Registrar nuevo mecánico";

    document.getElementById("btn-guardar-mecanico").textContent =
        "Guardar mecánico";
}


// REGISTRAR O ACTUALIZAR MECANICO
document.getElementById("form-mecanico").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const mecanico = {

            nombre: document.getElementById("nombre-mecanico").value.trim(),

            apellido: document.getElementById("apellido-mecanico").value.trim(),

            documento: document.getElementById("documento-mecanico").value.trim(),

            telefono: document.getElementById("telefono-mecanico").value.trim(),

            email: document.getElementById("email-mecanico").value.trim(),

            fecha_contratacion: document.getElementById("fecha-contratacion").value,

            estado: document.getElementById("estado-mecanico").value
        };

        try {

            const url = idMecanicoEditando
                ? `${API_URL}/mecanicos/${idMecanicoEditando}`
                : `${API_URL}/mecanicos`;

            const metodo = idMecanicoEditando ? "PUT" : "POST";

            const respuesta = await fetch(url, {

                method: metodo,

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(mecanico)
            });

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(
                    resultado || "No fue posible guardar el mecánico"
                );
            }

            alert(
                idMecanicoEditando
                    ? "¡Mecánico actualizado correctamente!"
                    : "¡Mecánico registrado correctamente!"
            );

            ocultarFormularioMecanico();

            await cargarMecanicos();

            await cargarResumen();

        } catch (error) {

            console.error("Error al guardar mecánico:", error);

            alert("Error: " + error.message);
        }
    }
);


// EDITAR MECANICO
async function editarMecanico(id) {

    try {

        const respuesta = await fetch(`${API_URL}/mecanicos/${id}`);

        if (!respuesta.ok) {
            throw new Error("No se pudo consultar el mecánico");
        }

        const mecanico = await respuesta.json();

        idMecanicoEditando = id;

        document.getElementById("nombre-mecanico").value =
            mecanico.nombre;

        document.getElementById("apellido-mecanico").value =
            mecanico.apellido;

        document.getElementById("documento-mecanico").value =
            mecanico.documento;

        document.getElementById("telefono-mecanico").value =
            mecanico.telefono;

        document.getElementById("email-mecanico").value =
            mecanico.email;

        document.getElementById("fecha-contratacion").value =
            String(mecanico.fecha_contratacion).substring(0, 10);

        document.getElementById("estado-mecanico").value =
            mecanico.estado;

        document.getElementById("titulo-form-mecanico").textContent =
            "Editar mecánico";

        document.getElementById("btn-guardar-mecanico").textContent =
            "Actualizar mecánico";

        document.getElementById("formulario-mecanico").style.display =
            "block";

        document.getElementById("formulario-mecanico").scrollIntoView({
            behavior: "smooth"
        });

    } catch (error) {

        console.error("Error al editar mecánico:", error);

        alert("No fue posible cargar los datos del mecánico");
    }
}


// ELIMINAR MECANICO
async function eliminarMecanico(id) {

    const confirmar = confirm(
        "¿Estás seguro de que deseas eliminar este mecánico?"
    );

    if (!confirmar) {
        return;
    }

    try {

        const respuesta = await fetch(`${API_URL}/mecanicos/${id}`, {
            method: "DELETE"
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(
                resultado || "No fue posible eliminar el mecánico"
            );
        }

        alert("¡Mecánico eliminado correctamente!");

        await cargarMecanicos();

        await cargarResumen();

    } catch (error) {

        console.error("Error al eliminar mecánico:", error);

        alert("No se pudo eliminar el mecánico: " + error.message);
    }
}


// ==========================================
// GESTION DE SERVICIOS
// ==========================================

// Identificador del servicio que se esta editando
let idServicioEditando = null;


// CONSULTAR SERVICIOS
async function cargarServicios() {

    try {

        const respuesta = await fetch(`${API_URL}/servicios`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar servicios");
        }

        const servicios = await respuesta.json();

        const tabla = document.getElementById("tabla-servicios");

        tabla.innerHTML = "";

        servicios.forEach(servicio => {

            tabla.innerHTML += `
                <tr>
                    <td>${servicio.id_servicio}</td>
                    <td>${servicio.nombre}</td>
                    <td>${servicio.descripcion}</td>
                    <td>$${Number(servicio.precio_base).toLocaleString("es-CO")}</td>
                    <td>${servicio.duracion_estimada}</td>
                    <td>${servicio.estado ? "ACTIVO" : "INACTIVO"}</td>

                    <td>
                        <button class="btn-edit"
                            onclick="editarServicio(${servicio.id_servicio})">
                            Editar
                        </button>

                        <button class="btn-delete"
                            onclick="eliminarServicio(${servicio.id_servicio})">
                            Eliminar
                        </button>
                    </td>
                </tr>
            `;

        });

    } catch (error) {

        console.error("Error al cargar servicios:", error);

        alert("No fue posible cargar los servicios");
    }
}


// MOSTRAR FORMULARIO
function mostrarFormularioServicio() {

    document.getElementById("formulario-servicio").style.display = "block";

}


// OCULTAR FORMULARIO
function ocultarFormularioServicio() {

    document.getElementById("formulario-servicio").style.display = "none";

    document.getElementById("form-servicio").reset();

    idServicioEditando = null;

    document.getElementById("titulo-form-servicio").textContent =
        "Registrar nuevo servicio";

    document.getElementById("btn-guardar-servicio").textContent =
        "Guardar servicio";
}


// REGISTRAR O ACTUALIZAR SERVICIO
document.getElementById("form-servicio").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const servicio = {

            nombre: document.getElementById("nombre-servicio").value.trim(),

            descripcion: document.getElementById("descripcion-servicio").value.trim(),

            precio_base: Number(document.getElementById("precio-base").value),

            duracion_estimada: Number(
                document.getElementById("duracion-estimada").value
            ),

            estado: document.getElementById("estado-servicio").value === "true"
        };

        try {

            const url = idServicioEditando
                ? `${API_URL}/servicios/${idServicioEditando}`
                : `${API_URL}/servicios`;

            const metodo = idServicioEditando ? "PUT" : "POST";

            const respuesta = await fetch(url, {

                method: metodo,

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(servicio)
            });

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(
                    resultado || "No fue posible guardar el servicio"
                );
            }

            alert(
                idServicioEditando
                    ? "¡Servicio actualizado correctamente!"
                    : "¡Servicio registrado correctamente!"
            );

            ocultarFormularioServicio();

            await cargarServicios();

        } catch (error) {

            console.error("Error al guardar servicio:", error);

            alert("Error: " + error.message);
        }
    }
);


// EDITAR SERVICIO
async function editarServicio(id) {

    try {

        const respuesta = await fetch(`${API_URL}/servicios/${id}`);

        if (!respuesta.ok) {
            throw new Error("No se pudo consultar el servicio");
        }

        const servicio = await respuesta.json();

        idServicioEditando = id;

        document.getElementById("nombre-servicio").value =
            servicio.nombre;

        document.getElementById("descripcion-servicio").value =
            servicio.descripcion;

        document.getElementById("precio-base").value =
            servicio.precio_base;

        document.getElementById("duracion-estimada").value =
            servicio.duracion_estimada;

        document.getElementById("estado-servicio").value =
            String(servicio.estado);

        document.getElementById("titulo-form-servicio").textContent =
            "Editar servicio";

        document.getElementById("btn-guardar-servicio").textContent =
            "Actualizar servicio";

        document.getElementById("formulario-servicio").style.display =
            "block";

        document.getElementById("formulario-servicio").scrollIntoView({
            behavior: "smooth"
        });

    } catch (error) {

        console.error("Error al editar servicio:", error);

        alert("No fue posible cargar los datos del servicio");
    }
}


// ELIMINAR SERVICIO
async function eliminarServicio(id) {

    const confirmar = confirm(
        "¿Estás seguro de que deseas eliminar este servicio?"
    );

    if (!confirmar) {
        return;
    }

    try {

        const respuesta = await fetch(`${API_URL}/servicios/${id}`, {
            method: "DELETE"
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(
                resultado || "No fue posible eliminar el servicio"
            );
        }

        alert("¡Servicio eliminado correctamente!");

        await cargarServicios();

    } catch (error) {

        console.error("Error al eliminar servicio:", error);

        alert("No se pudo eliminar el servicio: " + error.message);
    }
}


// ==========================================
// GESTION DE REPUESTOS
// ==========================================

// Identificador del repuesto que se esta editando
let idRepuestoEditando = null;


// CONSULTAR REPUESTOS
async function cargarRepuestos() {

    try {

        const respuesta = await fetch(`${API_URL}/repuestos`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar repuestos");
        }

        const repuestos = await respuesta.json();

        const tabla = document.getElementById("tabla-repuestos");

        tabla.innerHTML = "";

        repuestos.forEach(repuesto => {

            const stockBajo = repuesto.stock <= repuesto.stock_minimo;

            tabla.innerHTML += `
                <tr>
                    <td>${repuesto.id_repuesto}</td>
                    <td>${repuesto.nombre}</td>
                    <td>${repuesto.referencia}</td>
                    <td>${repuesto.descripcion}</td>
                    <td>$${Number(repuesto.precio_unitario).toLocaleString("es-CO")}</td>
                    <td>${repuesto.stock}</td>
                    <td>${repuesto.stock_minimo}</td>

                    <td>
                        ${stockBajo
                    ? '<span class="stock-bajo">STOCK BAJO</span>'
                    : '<span class="stock-normal">DISPONIBLE</span>'
                }
                    </td>

                    <td>
                        <button class="btn-edit"
                            onclick="editarRepuesto(${repuesto.id_repuesto})">
                            Editar
                        </button>

                        <button class="btn-delete"
                            onclick="eliminarRepuesto(${repuesto.id_repuesto})">
                            Eliminar
                        </button>
                    </td>
                </tr>
            `;

        });

    } catch (error) {

        console.error("Error al cargar repuestos:", error);

        alert("No fue posible cargar los repuestos");
    }
}


// MOSTRAR FORMULARIO
function mostrarFormularioRepuesto() {

    document.getElementById("formulario-repuesto").style.display = "block";

}


// OCULTAR FORMULARIO
function ocultarFormularioRepuesto() {

    document.getElementById("formulario-repuesto").style.display = "none";

    document.getElementById("form-repuesto").reset();

    idRepuestoEditando = null;

    document.getElementById("titulo-form-repuesto").textContent =
        "Registrar nuevo repuesto";

    document.getElementById("btn-guardar-repuesto").textContent =
        "Guardar repuesto";
}


// REGISTRAR O ACTUALIZAR REPUESTO
document.getElementById("form-repuesto").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const repuesto = {

            nombre: document.getElementById("nombre-repuesto").value.trim(),

            referencia: document.getElementById("referencia-repuesto").value.trim(),

            descripcion: document.getElementById("descripcion-repuesto").value.trim(),

            precio_unitario: Number(
                document.getElementById("precio-unitario").value
            ),

            stock: Number(
                document.getElementById("stock-repuesto").value
            ),

            stock_minimo: Number(
                document.getElementById("stock-minimo").value
            )
        };

        try {

            const url = idRepuestoEditando
                ? `${API_URL}/repuestos/${idRepuestoEditando}`
                : `${API_URL}/repuestos`;

            const metodo = idRepuestoEditando ? "PUT" : "POST";

            const respuesta = await fetch(url, {

                method: metodo,

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(repuesto)
            });

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(
                    resultado || "No fue posible guardar el repuesto"
                );
            }

            alert(
                idRepuestoEditando
                    ? "¡Repuesto actualizado correctamente!"
                    : "¡Repuesto registrado correctamente!"
            );

            ocultarFormularioRepuesto();

            await cargarRepuestos();

        } catch (error) {

            console.error("Error al guardar repuesto:", error);

            alert("Error: " + error.message);
        }
    }
);


// EDITAR REPUESTO
async function editarRepuesto(id) {

    try {

        const respuesta = await fetch(`${API_URL}/repuestos/${id}`);

        if (!respuesta.ok) {
            throw new Error("No se pudo consultar el repuesto");
        }

        const repuesto = await respuesta.json();

        idRepuestoEditando = id;

        document.getElementById("nombre-repuesto").value =
            repuesto.nombre;

        document.getElementById("referencia-repuesto").value =
            repuesto.referencia;

        document.getElementById("descripcion-repuesto").value =
            repuesto.descripcion;

        document.getElementById("precio-unitario").value =
            repuesto.precio_unitario;

        document.getElementById("stock-repuesto").value =
            repuesto.stock;

        document.getElementById("stock-minimo").value =
            repuesto.stock_minimo;

        document.getElementById("titulo-form-repuesto").textContent =
            "Editar repuesto";

        document.getElementById("btn-guardar-repuesto").textContent =
            "Actualizar repuesto";

        document.getElementById("formulario-repuesto").style.display =
            "block";

        document.getElementById("formulario-repuesto").scrollIntoView({
            behavior: "smooth"
        });

    } catch (error) {

        console.error("Error al editar repuesto:", error);

        alert("No fue posible cargar los datos del repuesto");
    }
}


// ELIMINAR REPUESTO
async function eliminarRepuesto(id) {

    const confirmar = confirm(
        "¿Estás seguro de que deseas eliminar este repuesto?"
    );

    if (!confirmar) {
        return;
    }

    try {

        const respuesta = await fetch(`${API_URL}/repuestos/${id}`, {
            method: "DELETE"
        });

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(
                resultado || "No fue posible eliminar el repuesto"
            );
        }

        alert("¡Repuesto eliminado correctamente!");

        await cargarRepuestos();

    } catch (error) {

        console.error("Error al eliminar repuesto:", error);

        alert("No se pudo eliminar el repuesto: " + error.message);
    }
}


// ==========================================
// GESTION DE ORDENES DE TRABAJO
// ==========================================


// CONSULTAR ORDENES
async function cargarOrdenes() {

    try {

        const respuesta = await fetch(`${API_URL}/ordenes`);

        if (!respuesta.ok) {
            throw new Error("Error al consultar las órdenes");
        }

        const ordenes = await respuesta.json();

        const tabla = document.getElementById("tabla-ordenes");

        tabla.innerHTML = "";

        ordenes.forEach(orden => {

            tabla.innerHTML += `
                <tr>
                    <td>${orden.id_orden}</td>
                    <td>${orden.id_vehiculo}</td>
                    <td>${orden.id_mecanico}</td>
                    <td>${String(orden.fecha_ingreso).replace("T", " ").substring(0, 16)}</td>
                    <td>${orden.estado}</td>
                    <td>$${Number(orden.costo_estimado).toLocaleString("es-CO")}</td>
                    <td>$${Number(orden.costo_final).toLocaleString("es-CO")}</td>

                    <td>
                        <button class="btn-edit"
                            onclick="verDetalleOrden(${orden.id_orden})">
                            Gestionar
                        </button>
                    </td>
                </tr>
            `;

        });

    } catch (error) {

        console.error("Error al cargar órdenes:", error);

        alert("No fue posible cargar las órdenes");
    }
}


// MOSTRAR FORMULARIO
async function mostrarFormularioOrden() {

    await cargarVehiculosOrden();
    await cargarMecanicosOrden();

    document.getElementById("formulario-orden").style.display = "block";

}


// OCULTAR FORMULARIO
function ocultarFormularioOrden() {

    document.getElementById("formulario-orden").style.display = "none";

    document.getElementById("form-orden").reset();
}


// CARGAR VEHICULOS EN EL SELECTOR
async function cargarVehiculosOrden() {

    const respuesta = await fetch(`${API_URL}/vehiculos`);

    if (!respuesta.ok) {
        throw new Error("No fue posible consultar los vehículos");
    }

    const vehiculos = await respuesta.json();

    const selector = document.getElementById("vehiculo-orden");

    selector.innerHTML = `
        <option value="">Selecciona un vehículo</option>
    `;

    vehiculos.forEach(vehiculo => {

        selector.innerHTML += `
            <option value="${vehiculo.id_vehiculo}">
                ${vehiculo.placa} - ${vehiculo.marca} ${vehiculo.modelo}
            </option>
        `;

    });
}


// CARGAR MECANICOS EN EL SELECTOR
async function cargarMecanicosOrden() {

    const respuesta = await fetch(`${API_URL}/mecanicos`);

    if (!respuesta.ok) {
        throw new Error("No fue posible consultar los mecánicos");
    }

    const mecanicos = await respuesta.json();

    const selector = document.getElementById("mecanico-orden");

    selector.innerHTML = `
        <option value="">Selecciona un mecánico</option>
    `;

    mecanicos
        .filter(mecanico => mecanico.estado === "ACTIVO")
        .forEach(mecanico => {

            selector.innerHTML += `
                <option value="${mecanico.id_mecanico}">
                    ${mecanico.nombre} ${mecanico.apellido}
                </option>
            `;

        });
}


// REGISTRAR ORDEN
document.getElementById("form-orden").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const orden = {

            id_vehiculo: Number(
                document.getElementById("vehiculo-orden").value
            ),

            id_mecanico: Number(
                document.getElementById("mecanico-orden").value
            ),

            descripcion_problema: document
                .getElementById("descripcion-problema")
                .value.trim()
        };

        try {

            const respuesta = await fetch(`${API_URL}/ordenes`, {

                method: "POST",

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(orden)
            });

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(
                    resultado || "No fue posible registrar la orden"
                );
            }

            alert("¡Orden de trabajo registrada correctamente!");

            ocultarFormularioOrden();

            await cargarOrdenes();
            await cargarResumen();

        } catch (error) {

            console.error("Error al registrar orden:", error);

            alert("Error: " + error.message);
        }
    }
);



// ==========================================
// GESTION DE UNA ORDEN
// ==========================================

let ordenActual = null;


// ABRIR GESTION DE ORDEN
async function verDetalleOrden(id) {

    ordenActual = id;

    document.getElementById("numero-orden-gestion").textContent = id;

    document.getElementById("gestion-orden").style.display = "block";

    await cargarServiciosOrden();
    await cargarRepuestosOrden();

    await consultarEstadoOrden();

}


// CONSULTAR ESTADO DE LA ORDEN
async function consultarEstadoOrden() {

    const respuesta = await fetch(`${API_URL}/ordenes/${ordenActual}`);

    if (!respuesta.ok) {
        alert("No fue posible consultar la orden");
        return;
    }

    const orden = await respuesta.json();

    document.getElementById("estado-orden-gestion").textContent =
        orden.estado;

    document.getElementById("btn-iniciar-orden").style.display =
        orden.estado === "PENDIENTE" ? "inline-block" : "none";

    document.getElementById("btn-finalizar-orden").style.display =
        orden.estado === "EN_PROCESO" ? "inline-block" : "none";

}


// CARGAR SERVICIOS
async function cargarServiciosOrden() {

    const respuesta = await fetch(`${API_URL}/servicios`);

    if (!respuesta.ok) {
        alert("No fue posible consultar los servicios");
        return;
    }

    const servicios = await respuesta.json();

    const selector = document.getElementById("servicio-orden");

    selector.innerHTML = `
        <option value="">Selecciona un servicio</option>
    `;

    servicios
        .filter(servicio => servicio.estado === true)
        .forEach(servicio => {

            selector.innerHTML += `
                <option value="${servicio.id_servicio}">
                    ${servicio.nombre} - $${Number(servicio.precio_base).toLocaleString("es-CO")}
                </option>
            `;

        });

}


// CARGAR REPUESTOS
async function cargarRepuestosOrden() {

    const respuesta = await fetch(`${API_URL}/repuestos`);

    if (!respuesta.ok) {
        alert("No fue posible consultar los repuestos");
        return;
    }

    const repuestos = await respuesta.json();

    const selector = document.getElementById("repuesto-orden");

    selector.innerHTML = `
        <option value="">Selecciona un repuesto</option>
    `;

    repuestos
        .filter(repuesto => repuesto.stock > 0)
        .forEach(repuesto => {

            selector.innerHTML += `
                <option value="${repuesto.id_repuesto}">
                    ${repuesto.nombre} - Stock: ${repuesto.stock}
                </option>
            `;

        });

}


// AGREGAR SERVICIO A LA ORDEN
async function agregarServicioOrden() {

    const idServicio = document.getElementById("servicio-orden").value;

    const cantidad = Number(
        document.getElementById("cantidad-servicio").value
    );

    if (!idServicio || cantidad < 1 || !Number.isInteger(cantidad)) {
        alert("Selecciona un servicio e ingresa una cantidad válida");
        return;
    }

    try {

        const respuesta = await fetch(
            `${API_URL}/ordenes/${ordenActual}/servicios`,
            {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    id_servicio: Number(idServicio),
                    cantidad: cantidad
                })
            }
        );

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado);
        }

        alert("Servicio agregado correctamente");

        document.getElementById("cantidad-servicio").value = 1;

        await cargarOrdenes();

    } catch (error) {

        alert("Error: " + error.message);

    }

}


// AGREGAR REPUESTO A LA ORDEN
async function agregarRepuestoOrden() {

    const idRepuesto = document.getElementById("repuesto-orden").value;

    const cantidad = Number(
        document.getElementById("cantidad-repuesto").value
    );

    if (!idRepuesto || cantidad < 1 || !Number.isInteger(cantidad)) {
        alert("Selecciona un repuesto e ingresa una cantidad válida");
        return;
    }

    try {

        const respuesta = await fetch(
            `${API_URL}/ordenes/${ordenActual}/repuestos`,
            {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    id_repuesto: Number(idRepuesto),
                    cantidad: cantidad
                })
            }
        );

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado);
        }

        alert("Repuesto agregado correctamente");

        document.getElementById("cantidad-repuesto").value = 1;

        await cargarRepuestosOrden();
        await cargarOrdenes();

    } catch (error) {

        alert("Error: " + error.message);

    }

}


// INICIAR REPARACION
async function iniciarOrden() {

    if (!confirm("¿Deseas iniciar esta reparación?")) {
        return;
    }

    try {

        const respuesta = await fetch(
            `${API_URL}/ordenes/${ordenActual}/iniciar`,
            {
                method: "PUT"
            }
        );

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado);
        }

        alert("La reparación ha comenzado");

        await consultarEstadoOrden();
        await cargarOrdenes();

    } catch (error) {

        alert("Error: " + error.message);

    }

}


// FINALIZAR REPARACION
async function finalizarOrden() {

    if (!confirm("¿Estás seguro de finalizar esta reparación?")) {
        return;
    }

    try {

        const respuesta = await fetch(
            `${API_URL}/ordenes/${ordenActual}/finalizar`,
            {
                method: "PUT"
            }
        );

        const resultado = await respuesta.text();

        if (!respuesta.ok) {
            throw new Error(resultado);
        }

        alert("Reparación finalizada correctamente");

        await consultarEstadoOrden();
        await cargarOrdenes();

    } catch (error) {

        alert("Error: " + error.message);

    }

}


// CERRAR GESTION
function cerrarGestionOrden() {

    document.getElementById("gestion-orden").style.display = "none";

    ordenActual = null;

}



// ==========================================
// MODULO DE PAGOS
// ==========================================


// CONSULTAR ORDENES DISPONIBLES PARA PAGO
async function cargarOrdenesParaPago() {

    try {

        const respuestaOrdenes = await fetch(`${API_URL}/ordenes`);

        if (!respuestaOrdenes.ok) {
            throw new Error("Error al consultar las órdenes");
        }

        const ordenes = await respuestaOrdenes.json();

        const respuestaPagos = await fetch(
            `${API_URL}/ordenes/historial-pagos`
        );

        if (!respuestaPagos.ok) {
            throw new Error("Error al consultar los pagos");
        }

        const pagos = await respuestaPagos.json();

        const ordenesPagadas = pagos.map(pago => pago.id_orden);

        const selector = document.getElementById("orden-pago");

        selector.innerHTML = `
            <option value="">Selecciona una orden</option>
        `;

        ordenes
            .filter(orden =>
                orden.estado === "FINALIZADA" &&
                !ordenesPagadas.includes(orden.id_orden)
            )
            .forEach(orden => {

                selector.innerHTML += `
                    <option value="${orden.id_orden}">
                        Orden #${orden.id_orden} -
                        $${Number(orden.costo_final).toLocaleString("es-CO")}
                    </option>
                `;

            });

    } catch (error) {

        console.error(error);

        alert("No fue posible cargar las órdenes para pago");

    }

}


// CONSULTAR HISTORIAL DE PAGOS
async function cargarPagos() {

    try {

        const respuesta = await fetch(
            `${API_URL}/ordenes/historial-pagos`
        );

        if (!respuesta.ok) {
            throw new Error("Error al consultar el historial");
        }

        const pagos = await respuesta.json();

        const tabla = document.getElementById("tabla-pagos");

        tabla.innerHTML = "";

        pagos.forEach(pago => {

            tabla.innerHTML += `
                <tr>
                    <td>${pago.id_pago}</td>
                    <td>${pago.id_orden}</td>
                    <td>${pago.nombre_cliente} ${pago.apellido_cliente}</td>
                    <td>${pago.placa} - ${pago.marca} ${pago.modelo}</td>
                    <td>${new Date(pago.fecha_pago).toLocaleString("es-CO")}</td>
                    <td>$${Number(pago.monto).toLocaleString("es-CO")}</td>
                    <td>${pago.metodo_pago}</td>
                    <td>${pago.referencia ?? "-"}</td>
                </tr>
            `;

        });

        if (pagos.length === 0) {
            tabla.innerHTML = `
                <tr>
                    <td colspan="8">No hay pagos registrados</td>
                </tr>
            `;
        }

    } catch (error) {

        console.error("Error al cargar pagos:", error);

        alert("No fue posible cargar el historial de pagos");

    }

}


// REGISTRAR PAGO COMPLETO
document.getElementById("form-pago").addEventListener(
    "submit",
    async function (event) {

        event.preventDefault();

        const idOrden = document.getElementById("orden-pago").value;

        const metodo = document.getElementById("metodo-pago").value;

        const referencia = document.getElementById("referencia-pago").value.trim();

        if (!idOrden || !metodo) {
            alert("Selecciona una orden y un método de pago");
            return;
        }

        const pago = {
            metodo_pago: metodo,
            referencia: referencia || null
        };

        try {

            const respuesta = await fetch(
                `${API_URL}/ordenes/${idOrden}/pago`,
                {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json"
                    },
                    body: JSON.stringify(pago)
                }
            );

            const resultado = await respuesta.text();

            if (!respuesta.ok) {
                throw new Error(resultado);
            }

            alert("¡Pago registrado correctamente!");

            document.getElementById("form-pago").reset();

            await cargarPagos();
            await cargarOrdenesParaPago();

        } catch (error) {

            alert("Error: " + error.message);

        }

    }
);
