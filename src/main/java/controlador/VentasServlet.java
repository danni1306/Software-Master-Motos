package controlador;

import modelo.conexion;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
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

@WebServlet("/ventas")
public class VentasServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // ---------------------------------------------------------------
    // CONSULTAR HISTORIAL DE VENTAS (tabla: ventas)
    // ---------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        List<Map<String, Object>> ventas = new ArrayList<>();

        // Las más recientes primero
        String sql = "SELECT nombre_repuesto, precio, mano_obra, total "
                   + "FROM ventas ORDER BY id DESC";

        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> venta = new LinkedHashMap<>();

                venta.put("nombre_repuesto", rs.getString("nombre_repuesto"));
                venta.put("precio", rs.getBigDecimal("precio"));
                venta.put("mano_obra", rs.getBigDecimal("mano_obra"));
                venta.put("total", rs.getBigDecimal("total"));

                ventas.add(venta);
            }

        } catch (SQLException e) {
            throw new ServletException("Error al consultar la tabla ventas", e);
        }

        request.setAttribute("ventas", ventas);

        // Mensaje de error enviado por doPost (si lo hubo)
        String error = request.getParameter("error");
        if (error != null && !error.trim().isEmpty()) {
            request.setAttribute("error", error);
        }

        request.getRequestDispatcher("/WEB-INF/Ventas.jsp").forward(request, response);
    }

    // ---------------------------------------------------------------
    // REGISTRAR VENTA
    // ---------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String accion = param(request, "accion");

        if (!"guardar".equals(accion)) {
            redirigirConError(request, response, "Acción no válida.");
            return;
        }

        String nombre = param(request, "nombre_repuesto");

        if (nombre.isEmpty()) {
            redirigirConError(request, response,
                    "El nombre del repuesto es obligatorio.");
            return;
        }

        BigDecimal precio;
        BigDecimal manoObra;

        try {
            precio = new BigDecimal(param(request, "precio"));
            manoObra = new BigDecimal(param(request, "mano_obra"));
        } catch (NumberFormatException e) {
            redirigirConError(request, response,
                    "El precio y la mano de obra deben ser valores numéricos.");
            return;
        }

        if (precio.signum() < 0 || manoObra.signum() < 0) {
            redirigirConError(request, response,
                    "El precio y la mano de obra no pueden ser negativos.");
            return;
        }

        // El total se calcula en el servidor: no se confía en el del navegador
        BigDecimal total = precio.add(manoObra);

        String sql = "INSERT INTO ventas (nombre_repuesto, precio, mano_obra, total) "
                   + "VALUES (?, ?, ?, ?)";

        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, nombre);
            ps.setBigDecimal(2, precio);
            ps.setBigDecimal(3, manoObra);
            ps.setBigDecimal(4, total);

            ps.executeUpdate();

        } catch (SQLException e) {
            redirigirConError(request, response,
                    "Error de base de datos: " + e.getMessage());
            return;
        }

        response.sendRedirect(request.getContextPath() + "/ventas");
    }

    // ---------------------------------------------------------------
    // AUXILIARES
    // ---------------------------------------------------------------

    /** Devuelve el parámetro sin espacios; nunca null. */
    private String param(HttpServletRequest request, String nombre) {
        String valor = request.getParameter(nombre);
        return valor == null ? "" : valor.trim();
    }

    /** Vuelve a la lista mostrando un mensaje de error. */
    private void redirigirConError(HttpServletRequest request,
                                   HttpServletResponse response,
                                   String mensaje) throws IOException {

        response.sendRedirect(request.getContextPath() + "/ventas?error="
                + URLEncoder.encode(mensaje, StandardCharsets.UTF_8));
    }
}