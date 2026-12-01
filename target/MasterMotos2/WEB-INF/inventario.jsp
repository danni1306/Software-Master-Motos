<%-- 
    Document   : inventario
    Created on : 29/11/2026, 11:00:02 p. m.
    Author     : liney
--%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Inventario - Master Motos</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
        }

        body {
            background-color: #f4f1ed;
            padding: 30px;
            color: #303030;
        }

        .contenedor {
            max-width: 1100px;
            margin: auto;
        }

        h1 {
            text-align: center;
            margin-bottom: 30px;
            color: #303030;
        }

        .formulario-modulo {
            background-color: #e6e1d9;
            padding: 30px;
            border-radius: 12px;
            border: 1px solid #d1cbc3;
        }

        .formulario-modulo h2 {
            margin-bottom: 25px;
            text-align: center;
        }

        .campos {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .campo {
            display: flex;
            flex-direction: column;
        }

        .campo label {
            font-weight: bold;
            margin-bottom: 8px;
        }

        .campo input {
            padding: 12px;
            border: 1px solid #d1cbc3;
            border-radius: 6px;
            outline: none;
            background-color: white;
            font-size: 14px;
        }

        .campo input:focus {
            border-color: #df8b5d;
        }

        .botones {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 30px;
        }

        button {
            padding: 13px 25px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
            font-size: 14px;
        }

        .guardar {
            background-color: #f18a4c;
            color: white;
        }

        .guardar:hover {
            background-color: #d97436;
        }

        .limpiar {
            background-color: #303030;
            color: white;
        }

        .limpiar:hover {
            background-color: #555;
        }

        @media (max-width: 600px) {
            .campos {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<div class="contenedor">

    <h1>MASTER MOTOS</h1>
    <input type="hidden" name="accion" value="guardar">

    <form id="formInventario"
          class="formulario-modulo"
          action="${pageContext.request.contextPath}/inventario"
          method="POST">

        <h2>REGISTRAR PRODUCTO</h2>

        <div class="campos">

            <div class="campo">
                <label for="codigo">Código</label>
                <input type="text" id="codigo"
                       name="codigo" required>
            </div>

            <div class="campo">
                <label for="nombre">Descripción</label>
                <input type="text" id="nombre"
                       name="nombre" required>
            </div>

            <div class="campo">
                <label for="modelo">Modelo</label>
                <input type="text" id="modelo"
                       name="modelo" required>
            </div>

            <div class="campo">
                <label for="cantidad">Cantidad</label>
                <input type="number" id="cantidad"
                       name="cantidad" min="0" required>
            </div>

            <div class="campo">
                <label for="marca">Marca</label>
                <input type="text" id="marca"
                       name="marca" required>
            </div>

            <div class="campo">
                <label for="proveedor">Proveedor</label>
                <input type="text" id="proveedor"
                       name="proveedor" required>
            </div>

            <div class="campo">
                <label for="precio">Precio</label>
                <input type="number" id="precio"
                       name="precio" step="0.01"
                       min="0" required>
            </div>

        </div>

        <div class="botones">
            <button type="submit" class="guardar">
                GUARDAR PRODUCTO
            </button>

            <button type="reset" class="limpiar">
                LIMPIAR
            </button>
        </div>

    </form>

</div>

</body>
</html>
