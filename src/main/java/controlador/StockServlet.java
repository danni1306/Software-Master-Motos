package controlador;

import modelo.conexion;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/stock")
public class StockServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        List<Map<String, Object>> productos = new ArrayList<>();

        // Los más bajos primero, para ver rápido qué hay que reponer
        String sql = "SELECT codigo, nombre, modelo, cantidad, marca, proveedor "
                   + "FROM inventario ORDER BY cantidad ASC, codigo ASC";

        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> producto = new LinkedHashMap<>();

                producto.put("codigo", rs.getInt("codigo"));
                producto.put("nombre", rs.getString("nombre"));
                producto.put("modelo", rs.getString("modelo"));
                producto.put("cantidad", rs.getInt("cantidad"));
                producto.put("marca", rs.getString("marca"));
                producto.put("proveedor", rs.getString("proveedor"));

                productos.add(producto);
            }

        } catch (SQLException e) {
            throw new ServletException("Error al consultar el stock", e);
        }

        request.setAttribute("productos", productos);
        request.getRequestDispatcher("/WEB-INF/Stock.jsp").forward(request, response);
    }
}