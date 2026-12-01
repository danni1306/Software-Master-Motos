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
    // Si abren esta página directamente (sin pasar por el servlet),
    // los datos no existen: se redirige al servlet para cargarlos.
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> ventas =
        (List<Map<String, Object>>) request.getAttribute("ventas");

    if (ventas == null) {
        response.sendRedirect(request.getContextPath() + "/ventas");
        return;
    }

    String errorVenta = (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ventas - Master Motos</title>

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            padding: 30px;
            background: #f4f1ed;
            color: #303030;
        }

        .contenedor {
            max-width: 1100px;
            margin: auto;
            background: #fff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.08);
        }

        h1 {
            margin-top: 0;
            font-size: 27px;
        }

        .descripcion {
            color: #777;
            margin-bottom: 25px;
        }

        .mensaje-error {
            background: #fdecea;
            color: #b3261e;
            border: 1px solid #f5c2be;
            border-radius: 8px;
            padding: 14px 18px;
            margin-bottom: 25px;
            font-weight: bold;
            text-align: center;
        }

        .formulario {
            background: #e6e1d9;
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 30px;
        }

        .formulario h2 {
            margin-top: 0;
            font-size: 20px;
        }

        .campos {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 18px;
        }

        .campo {
            display: flex;
            flex-direction: column;
            gap: 7px;
        }

        .campo label {
            font-weight: bold;
            font-size: 14px;
        }

        .campo input {
            padding: 12px;
            border: 1px solid #d1cbc3;
            border-radius: 7px;
            outline: none;
            background: white;
        }

        .campo input:focus {
            border-color: #df8b5d;
        }

        .total {
            background: #fff;
            font-weight: bold;
            color: #31845c;
        }

        .acciones {
            margin-top: 20px;
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        button {
            padding: 12px 22px;
            border: none;
            border-radius: 7px;
            background: #df8b5d;
            color: white;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            background: #d97436;
        }

        .boton-limpiar {
            background: #303030;
        }

        .boton-limpiar:hover {
            background: #555;
        }

        /* TABLA (mismo estilo que el módulo Inventario) */
        .tabla-contenedor {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            min-width: 600px;
        }

        th, td {
            border: 1px solid #d1cbc3;
            padding: 14px 12px;
            text-align: center;
        }

        th {
            background: #e6e1d9;
            font-weight: 700;
        }

        td {
            height: 48px;
        }

        .contenedor > h2 {
            margin: 40px 0 20px;
            font-size: 22px;
        }

        .mensaje-vacio {
            text-align: center;
            padding: 25px;
            color: #777;
        }

        .boton-volver {
            display: inline-block;
            margin-top: 25px;
            padding: 11px 20px;
            background: #df8b5d;
            color: white;
            text-decoration: none;
            border-radius: 7px;
            font-weight: bold;
        }

        .boton-volver:hover {
            background: #d97436;
        }

        @media(max-width: 650px) {
            body {
                padding: 12px;
            }

            .contenedor {
                padding: 18px;
            }

            .campos {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<div class="contenedor">

    <h1>GESTIÓN DE VENTAS</h1>

    <p class="descripcion">
        Registra las ventas de repuestos y consulta el historial de ventas.
    </p>

    <% if (errorVenta != null && !errorVenta.isEmpty()) { %>
        <div class="mensaje-error"><%= esc(errorVenta) %></div>
    <% } %>

    <div class="formulario">

        <h2>REGISTRAR VENTA</h2>

        <form id="formVenta"
              action="${pageContext.request.contextPath}/ventas"
              method="POST">

            <input type="hidden" name="accion" value="guardar">

            <div class="campos">

                <div class="campo">
                    <label for="nombre_repuesto">Nombre del repuesto</label>
                    <input type="text"
                           name="nombre_repuesto"
                           id="nombre_repuesto"
                           placeholder="Nombre del repuesto"
                           required>
                </div>

                <div class="campo">
                    <label for="precio">Precio del repuesto</label>
                    <input type="number"
                           name="precio"
                           id="precio"
                           placeholder="Precio"
                           min="0"
                           step="0.01"
                           required>
                </div>

                <div class="campo">
                    <label for="mano_obra">Mano de obra</label>
                    <input type="number"
                           name="mano_obra"
                           id="mano_obra"
                           placeholder="Valor de mano de obra"
                           min="0"
                           step="0.01"
                           value="0"
                           required>
                </div>

                <div class="campo">
                    <label for="total">Total de la venta</label>
                    <%-- Solo informativo: el servidor recalcula el total --%>
                    <input type="number"
                           id="total"
                           class="total"
                           placeholder="Total"
                           readonly>
                </div>

            </div>

            <div class="acciones">

                <button type="submit">
                    REGISTRAR VENTA
                </button>

                <button type="reset" class="boton-limpiar">
                    LIMPIAR
                </button>

            </div>

        </form>

    </div>

    <h2>HISTORIAL DE VENTAS</h2>

    <div class="tabla-contenedor">

        <table>

            <thead>
                <tr>
                    <th>NOMBRE DEL REPUESTO</th>
                    <th>PRECIO</th>
                    <th>MANO DE OBRA</th>
                    <th>TOTAL</th>
                </tr>
            </thead>

            <tbody>

            <%
                if (!ventas.isEmpty()) {
                    for (Map<String, Object> venta : ventas) {
            %>

                <tr>
                    <td><%= esc(venta.get("nombre_repuesto")) %></td>
                    <td>$<%= esc(venta.get("precio")) %></td>
                    <td>$<%= esc(venta.get("mano_obra")) %></td>
                    <td>$<%= esc(venta.get("total")) %></td>
                </tr>

            <%
                    }
                } else {
            %>

                <tr>
                    <td colspan="4" class="mensaje-vacio">
                        No hay ventas registradas.
                    </td>
                </tr>

            <%
                }
            %>

            </tbody>

        </table>

    </div>

    <a href="${pageContext.request.contextPath}/inventario" class="boton-volver">
        VOLVER AL INVENTARIO
    </a>

</div>

<script>
    const precio = document.getElementById("precio");
    const manoObra = document.getElementById("mano_obra");
    const total = document.getElementById("total");

    function calcularTotal() {
        const valorPrecio = parseFloat(precio.value) || 0;
        const valorManoObra = parseFloat(manoObra.value) || 0;

        total.value = (valorPrecio + valorManoObra).toFixed(2);
    }

    precio.addEventListener("input", calcularTotal);
    manoObra.addEventListener("input", calcularTotal);

    document.getElementById("formVenta").addEventListener("reset", function () {
        setTimeout(function () {
            total.value = "";
        }, 0);
    });

    calcularTotal();
</script>

</body>
</html>
