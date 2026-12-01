<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%!
    // Escapa texto para evitar que se inyecte HTML/JS en la tabla
    private static String esc(Object o) {
        if (o == null) return "";
        return o.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String moduloActivo = "inventario";
    String tituloModulo = "INVENTARIO";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Master Motos</title>

<style>
:root {
    --fondo:#f4f1ed;
    --panel:#e6e1d9;
    --naranja:#df8b5d;
    --naranja-claro:#f2a36f;
    --oscuro:#303030;
    --borde:#d1cbc3;
    --blanco:#fff;
    --verde:#31845c;
    --rojo:#e34b3e;
}

* {
    box-sizing:border-box;
    margin:0;
    padding:0;
}

body {
    font-family:Arial,Helvetica,sans-serif;
    background:var(--fondo);
    color:var(--oscuro);
    min-height:100vh;
}

button,input {
    font:inherit;
}

button {
    cursor:pointer;
    border:none;
    border-radius:6px;
    padding:10px 18px;
    font-size:14px;
    font-weight:bold;
    transition:all .3s ease;
}

.oculto {
    display:none!important;
}

/* LOGIN Y REGISTRO */

.auth-page {
    min-height:100vh;
    display:flex;
    align-items:center;
    justify-content:center;
    padding:24px;
    background:#e8e2d9;
}

.auth-card {
    width:min(550px,100%);
    background:var(--naranja);
    padding:65px 54px 58px;
    border-radius:26px;
    box-shadow:0 18px 38px #0002;
}

.auth-icon {
    text-align:center;
    font-size:48px;
    margin-bottom:28px;
}

.brand {
    text-align:center;
    font-size:36px;
    letter-spacing:5px;
    font-weight:800;
    margin-bottom:42px;
}

.auth-card h2 {
    text-align:center;
    font-size:24px;
    margin:-18px 0 30px;
}

.campo {
    margin-bottom:20px;
}

.campo label {
    display:block;
    font-weight:700;
    margin-bottom:10px;
}

.campo input {
    width:100%;
    height:50px;
    padding:0 15px;
    border:1px solid #d5d0c9;
    border-radius:10px;
    background:#fff;
    outline:none;
}

.campo input:focus {
    border:2px solid var(--oscuro);
}

.auth-link {
    display:block;
    text-align:right;
    color:var(--oscuro);
    text-decoration:none;
    margin:10px 0 30px;
    font-size:15px;
}

.auth-button {
    width:100%;
    height:58px;
    background:var(--oscuro);
    color:white;
    font-weight:700;
    font-size:17px;
}

.auth-button:hover {
    background:#171717;
}

.auth-switch {
    text-align:center;
    margin-top:24px;
}

.auth-switch a {
    color:var(--oscuro);
    font-weight:bold;
}

/* APLICACION */

#app {
    min-height:100vh;
}

.sidebar {
    position:fixed;
    inset:0 auto 0 0;
    width:267px;
    background:var(--panel);
    display:flex;
    flex-direction:column;
    z-index:5;
}

.sidebar h2 {
    font-size:28px;
    text-align:center;
    padding:50px 8px 55px;
}

.nav a {
    display:block;
    text-align:center;
    padding:27px 12px;
    color:#242424;
    text-decoration:none;
    font-size:20px;
    font-weight:700;
}

.nav a:hover,
.nav a.activo {
    background:var(--naranja-claro);
}

.usuario {
    margin-top:auto;
    padding:30px 25px 52px;
    text-align:center;
    font-size:20px;
    font-weight:bold;
}

.main {
    margin-left:267px;
    padding:22px 5.2%;
    min-height:100vh;
}

.topbar {
    display:flex;
    align-items:center;
    justify-content:space-between;
    gap:20px;
    margin-bottom:55px;
}

.menu-btn {
    background:#f18a4c;
    color:white;
    font-size:30px;
    width:58px;
    height:62px;
}

.menu-btn:hover {
    background:#d97436;
}

.titulo {
    font-family:Georgia,serif;
    font-size:clamp(38px,5vw,66px);
    font-weight:400;
    text-align:center;
    flex:1;
}

/* FORMULARIOS */

.formulario-modulo {
    background:var(--panel);
    padding:30px;
    border:1px solid var(--borde);
    border-radius:12px;
    margin-bottom:35px;
}

.formulario-modulo h2 {
    text-align:center;
    margin-bottom:30px;
    font-size:22px;
}

.campos-formulario {
    display:grid;
    grid-template-columns:repeat(2,1fr);
    gap:20px;
}

.campos-formulario .campo {
    margin-bottom:5px;
}

.campos-formulario .campo input {
    height:48px;
    background:white;
}

.acciones-formulario {
    display:flex;
    justify-content:center;
    gap:15px;
    margin-top:30px;
}

.btn-guardar {
    background:#f18a4c;
    color:white;
}

.btn-guardar:hover {
    background:#d97436;
    transform:translateY(-2px);
    box-shadow:0 4px 10px #0003;
}

.btn-limpiar {
    background:#e0e0e0;
    color:#333;
}

.btn-limpiar:hover {
    background:#c5c5c5;
}

.btn-editar {
    background:#2196f3;
    color:white;
}

.btn-eliminar {
    background:#e53935;
    color:white;
}

.mensaje-error {
    background:#fdecea;
    color:#b3261e;
    border:1px solid #f5c2be;
    border-radius:8px;
    padding:14px 18px;
    margin-bottom:25px;
    font-weight:bold;
    text-align:center;
}

/* TABLAS */

.tabla-inventario {
    margin-top:40px;
}

.tabla-inventario h2 {
    margin-bottom:20px;
    font-size:22px;
}

.tabla-contenedor {
    width:100%;
    overflow-x:auto;
}

table {
    width:100%;
    border-collapse:collapse;
    background:white;
    min-width:750px;
}

th,td {
    border:1px solid var(--borde);
    padding:14px 12px;
    text-align:center;
}

th {
    background:#e6e1d9;
    font-weight:700;
}

td {
    height:48px;
}

.estado {
    margin-top:26px;
    text-align:right;
    color:var(--verde);
    font-weight:bold;
}

/* MENU CERRADO */

.menu-cerrado .sidebar {
    width:82px;
}

.menu-cerrado .sidebar h2 {
    font-size:0;
    padding:30px 0;
}

.menu-cerrado .sidebar h2:after {
    content:"MM";
    font-size:20px;
}

.menu-cerrado .nav a {
    font-size:0;
    padding:25px 0;
}

.menu-cerrado .nav a:after {
    content:"•";
    font-size:25px;
}

.menu-cerrado .usuario {
    font-size:0;
    padding:25px 0;
}

.menu-cerrado .main {
    margin-left:82px;
}

@media(max-width:850px) {
    .sidebar {
        width:205px;
    }

    .sidebar h2 {
        font-size:22px;
        padding:35px 5px;
    }

    .main {
        margin-left:205px;
        padding:18px 3%;
    }

    .nav a {
        font-size:16px;
    }

    .topbar {
        flex-wrap:wrap;
        margin-bottom:35px;
    }

    .titulo {
        order:2;
        flex-basis:100%;
    }
}

@media(max-width:600px) {
    .sidebar {
        position:relative;
        width:100%;
        height:auto;
        inset:auto;
    }

    .sidebar h2 {
        padding:18px;
        margin:0;
    }

    .nav {
        display:flex;
        overflow-x:auto;
    }

    .nav a {
        padding:14px 18px;
        white-space:nowrap;
    }

    .usuario {
        display:none;
    }

    .main {
        margin:0;
        padding:18px 14px;
    }

    .menu-btn {
        width:45px;
        height:48px;
        font-size:23px;
    }

    .topbar {
        margin-bottom:28px;
    }

    .auth-card {
        padding:45px 25px;
    }

    .brand {
        font-size:27px;
        letter-spacing:3px;
    }

    .campos-formulario {
        grid-template-columns:1fr;
    }
}

/* RESUMEN DE STOCK, BUSCADOR Y ETIQUETAS DE ESTADO */

.resumen {
    display:flex;
    gap:20px;
    margin-bottom:30px;
    flex-wrap:wrap;
}

.tarjeta {
    flex:1;
    min-width:180px;
    padding:20px;
    border-radius:12px;
    background:var(--panel);
    border:1px solid var(--borde);
    text-align:center;
}

.tarjeta h3 {
    font-size:15px;
    margin-bottom:10px;
}

.tarjeta p {
    font-size:30px;
    font-weight:bold;
}

.tarjeta.agotado p { color:var(--rojo); }
.tarjeta.bajo p { color:#b96b2e; }
.tarjeta.disponible p { color:var(--verde); }

.buscador {
    width:100%;
    max-width:350px;
    height:46px;
    padding:0 15px;
    border:1px solid #d5d0c9;
    border-radius:10px;
    background:#fff;
    margin-bottom:15px;
    outline:none;
}

.buscador:focus {
    border:2px solid var(--oscuro);
}

.badge {
    display:inline-block;
    padding:6px 12px;
    border-radius:20px;
    font-size:12px;
    font-weight:bold;
}

.badge-agotado { background:#ffe1de; color:#e34b3e; }
.badge-bajo { background:#fff0df; color:#b96b2e; }
.badge-disponible { background:#dff3e7; color:#31845c; }

.tabla-contenedor table.angosta { min-width:560px; }
</style>

</head>

<body>

<!-- INICIO DE SESIÓN -->

<section id="login" class="auth-page">

    <div class="auth-card">

        <div class="auth-icon">🔧</div>
        <div class="brand">MASTER MOTOS</div>

        <form id="formLogin">

            <div class="campo">
                <label for="loginCorreo">Correo electrónico</label>
                <input id="loginCorreo"
                       type="email"
                       placeholder="nombre@correo.com"
                       required>
            </div>

            <div class="campo">
                <label for="loginClave">Contraseña</label>
                <input id="loginClave"
                       type="password"
                       placeholder="Ingresa tu contraseña"
                       required>
            </div>

            <a class="auth-link" href="#" id="recuperar">
                ¿Olvidaste tu contraseña?
            </a>

            <button class="auth-button" type="submit">
                INICIAR SESIÓN
            </button>

        </form>

        <p class="auth-switch">
            ¿No tienes cuenta?
            <a href="#" id="irRegistro">Regístrate</a>
        </p>

    </div>
</section>

<!-- REGISTRO DE USUARIO -->

<section id="registro" class="auth-page oculto">

    <div class="auth-card">

        <div class="auth-icon">🔧</div>
        <div class="brand">MASTER MOTOS</div>

        <h2>REGISTRO DE USUARIO</h2>

        <form id="formRegistro">

            <div class="campo">
                <label for="regNombre">Nombre completo</label>
                <input id="regNombre"
                       type="text"
                       placeholder="Ingresa tu nombre completo"
                       required>
            </div>

            <div class="campo">
                <label for="regCorreo">Correo electrónico</label>
                <input id="regCorreo"
                       type="email"
                       placeholder="nombre@correo.com"
                       required>
            </div>

            <div class="campo">
                <label for="regTelefono">Número de teléfono</label>
                <input id="regTelefono"
                       type="tel"
                       placeholder="Número de teléfono"
                       required>
            </div>

            <div class="campo">
                <label for="regClave">Contraseña</label>
                <input id="regClave"
                       type="password"
                       minlength="6"
                       placeholder="Crea una contraseña"
                       required>
            </div>

            <button class="auth-button" type="submit">
                REGISTRAR USUARIO
            </button>

        </form>

        <p class="auth-switch">
            ¿Ya tienes cuenta?
            <a href="#" id="irLogin">Inicia sesión</a>
        </p>

    </div>
</section>

<!-- APLICACION: MODULO INVENTARIO -->

<div id="app" class="oculto">

<%-- Menu lateral y encabezado compartidos por todos los modulos.
     La pagina que lo incluye debe definir antes: moduloActivo y tituloModulo --%>
    <aside class="sidebar">

        <h2>MASTER MOTOS</h2>

        <nav class="nav">
            <a href="<%= request.getContextPath() %>/inventario"
               class="<%= "inventario".equals(moduloActivo) ? "activo" : "" %>">INVENTARIO</a>

            <a href="<%= request.getContextPath() %>/proveedores"
               class="<%= "proveedores".equals(moduloActivo) ? "activo" : "" %>">PROVEEDORES</a>

            <a href="<%= request.getContextPath() %>/ventas"
               class="<%= "ventas".equals(moduloActivo) ? "activo" : "" %>">VENTAS</a>

            <a href="<%= request.getContextPath() %>/stock"
               class="<%= "stock".equals(moduloActivo) ? "activo" : "" %>">STOCK</a>
        </nav>

        <div class="usuario">USUARIO</div>

    </aside>

    <main class="main">

        <header class="topbar">
            <button class="menu-btn" id="menuBtn" type="button">&#9776;</button>
            <h1 class="titulo"><%= tituloModulo %></h1>
        </header>


        <%
            String errorInventario = (String) request.getAttribute("error");
            if (errorInventario != null && !errorInventario.isEmpty()) {
        %>
        <div class="mensaje-error"><%= esc(errorInventario) %></div>
        <% } %>

            <form id="formInventario"
                  class="formulario-modulo"
                  action="${pageContext.request.contextPath}/inventario"
                  method="POST">

                <input type="hidden" name="accion" value="guardar">

                <h2>REGISTRAR PRODUCTO</h2>

                <div class="campos-formulario">

                    <div class="campo">
                        <label for="productoCodigo">Código</label>
                        <input type="number"
                               id="productoCodigo"
                               name="codigo"
                               placeholder="Código del producto"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoNombre">Nombre</label>
                        <input type="text"
                               id="productoNombre"
                               name="nombre"
                               placeholder="Nombre del producto"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoModelo">Modelo</label>
                        <input type="text"
                               id="productoModelo"
                               name="modelo"
                               placeholder="Modelo de la moto"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoCantidad">Cantidad</label>
                        <input type="number"
                               id="productoCantidad"
                               name="cantidad"
                               min="0"
                               placeholder="Cantidad disponible"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoMarca">Marca</label>
                        <input type="text"
                               id="productoMarca"
                               name="marca"
                               placeholder="Marca del producto"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoProveedor">Proveedor</label>
                        <input type="text"
                               id="productoProveedor"
                               name="proveedor"
                               placeholder="Nombre del proveedor"
                               required>
                    </div>

                    <div class="campo">
                        <label for="productoPrecio">Precio</label>
                        <input type="number"
                               id="productoPrecio"
                               name="precio"
                               min="0"
                               step="0.01"
                               placeholder="Precio del producto"
                               required>
                    </div>

                </div>

                <div class="acciones-formulario">

                    <button class="btn-guardar" type="submit">
                        GUARDAR PRODUCTO
                    </button>

                    <button class="btn-limpiar" type="reset">
                        LIMPIAR
                    </button>

                </div>

            </form>

        <!-- TABLA DE INVENTARIO -->

        <div class="tabla-inventario">

            <h2>PRODUCTOS REGISTRADOS</h2>

            <div class="tabla-contenedor">

                <table>

                    <thead>
                        <tr>
                            <th>Código</th>
                            <th>Nombre</th>
                            <th>Modelo</th>
                            <th>Cantidad</th>
                            <th>Marca</th>
                            <th>Proveedor</th>
                            <th>Precio</th>
                        </tr>
                    </thead>

                    <tbody>

                        <%
                            @SuppressWarnings("unchecked")
                            List<Map<String, Object>> productos =
                                (List<Map<String, Object>>) request.getAttribute("productos");

                            if (productos != null && !productos.isEmpty()) {
                                for (Map<String, Object> producto : productos) {
                        %>

                        <tr>
                            <td><%= esc(producto.get("codigo")) %></td>
                            <td><%= esc(producto.get("nombre")) %></td>
                            <td><%= esc(producto.get("modelo")) %></td>
                            <td><%= esc(producto.get("cantidad")) %></td>
                            <td><%= esc(producto.get("marca")) %></td>
                            <td><%= esc(producto.get("proveedor")) %></td>
                            <td><%= esc(producto.get("precio")) %></td>
                        </tr>

                        <%
                                }
                            } else {
                        %>

                        <tr>
                            <td colspan="7">No hay productos registrados.</td>
                        </tr>

                        <% } %>

                    </tbody>

                </table>

            </div>

        </div>

    </main>
</div>

<script>
    // Abrir y cerrar el menu lateral
    document.getElementById('menuBtn').addEventListener('click', function () {
        document.body.classList.toggle('menu-cerrado');
    });
</script>


<script>

const login = document.getElementById('login');
const registro = document.getElementById('registro');
const app = document.getElementById('app');

document.getElementById('irRegistro').addEventListener('click', e => {
    e.preventDefault();
    login.classList.add('oculto');
    registro.classList.remove('oculto');
});

document.getElementById('irLogin').addEventListener('click', e => {
    e.preventDefault();
    registro.classList.add('oculto');
    login.classList.remove('oculto');
});

// Iniciar sesión (prototipo): pasa por el servlet para cargar el inventario desde MySQL
document.getElementById('formLogin').addEventListener('submit', e => {
    e.preventDefault();
    window.location.href = '<%= request.getContextPath() %>/inventario';
});

// Registro de usuario (prototipo)
document.getElementById('formRegistro').addEventListener('submit', e => {
    e.preventDefault();
    alert('Usuario registrado correctamente (prototipo).');
    registro.classList.add('oculto');
    login.classList.remove('oculto');
});

document.getElementById('recuperar').addEventListener('click', e => {
    e.preventDefault();
    alert('Contacta al administrador para recuperar tu contraseña.');
});

<% if (request.getAttribute("productos") != null) { %>
// La página llegó desde el servlet: mostrar directamente la aplicación
login.classList.add('oculto');
registro.classList.add('oculto');
app.classList.remove('oculto');
<% } %>

</script>

</body>
</html>
