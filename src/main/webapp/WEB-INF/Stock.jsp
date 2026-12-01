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
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> productos =
        (List<Map<String, Object>>) request.getAttribute("productos");

    if (productos == null) {
        response.sendRedirect(request.getContextPath() + "/stock");
        return;
    }

    int agotados = 0;
    int stockBajo = 0;
    int disponibles = 0;

    for (Map<String, Object> p : productos) {
        int c = ((Number) p.get("cantidad")).intValue();
        if (c == 0) {
            agotados++;
        } else if (c <= 5) {
            stockBajo++;
        } else {
            disponibles++;
        }
    }

    String moduloActivo = "stock";
    String tituloModulo = "STOCK";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock - Master Motos</title>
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

<div id="app">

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


        <div class="resumen">

            <div class="tarjeta agotado">
                <h3>PRODUCTOS AGOTADOS</h3>
                <p><%= agotados %></p>
            </div>

            <div class="tarjeta bajo">
                <h3>STOCK BAJO</h3>
                <p><%= stockBajo %></p>
            </div>

            <div class="tarjeta disponible">
                <h3>DISPONIBLES</h3>
                <p><%= disponibles %></p>
            </div>

        </div>

        <div class="tabla-inventario" style="margin-top:0">

            <h2>INVENTARIO DE REPUESTOS</h2>

            <input type="text" id="buscador" class="buscador"
                   placeholder="Buscar en la tabla...">

            <div class="tabla-contenedor">

                <table id="tablaStock">

                    <thead>
                        <tr>
                            <th>Código</th>
                            <th>Nombre</th>
                            <th>Modelo</th>
                            <th>Cantidad</th>
                            <th>Marca</th>
                            <th>Proveedor</th>
                            <th>Estado</th>
                        </tr>
                    </thead>

                    <tbody>

                    <%
                        if (!productos.isEmpty()) {
                            for (Map<String, Object> producto : productos) {

                                int cantidad = ((Number) producto.get("cantidad")).intValue();
                                String estado;
                                String clase;

                                if (cantidad == 0) {
                                    estado = "AGOTADO";
                                    clase = "badge-agotado";
                                } else if (cantidad <= 5) {
                                    estado = "STOCK BAJO";
                                    clase = "badge-bajo";
                                } else {
                                    estado = "DISPONIBLE";
                                    clase = "badge-disponible";
                                }
                    %>
                        <tr>
                            <td><%= esc(producto.get("codigo")) %></td>
                            <td><%= esc(producto.get("nombre")) %></td>
                            <td><%= esc(producto.get("modelo")) %></td>
                            <td><%= cantidad %></td>
                            <td><%= esc(producto.get("marca")) %></td>
                            <td><%= esc(producto.get("proveedor")) %></td>
                            <td><span class="badge <%= clase %>"><%= estado %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr>
                            <td colspan="7">No hay productos registrados en el inventario.</td>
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
    document.getElementById("buscador").addEventListener("keyup", function () {
        const filtro = this.value.toLowerCase();
        document.querySelectorAll("#tablaStock tbody tr").forEach(function (fila) {
            fila.style.display = fila.textContent.toLowerCase().includes(filtro) ? "" : "none";
        });
    });
</script>

</body>
</html>
