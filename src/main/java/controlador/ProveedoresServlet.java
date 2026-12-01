package controlador;

import modelo.conexion;
import java.io.IOException;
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

@WebServlet("/proveedores")
public class ProveedoresServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // ---------------------------------------------------------------
    // CONSULTAR PROVEEDORES (tabla: proveedores)
    // ---------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        List<Map<String, Object>> proveedores = new ArrayList<>();

        String sql = "SELECT nit, nombre, telefono, vendedor "
                   + "FROM proveedores ORDER BY nombre";

        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> proveedor = new LinkedHashMap<>();

                proveedor.put("nit", rs.getString("nit"));
                proveedor.put("nombre", rs.getString("nombre"));
                proveedor.put("telefono", rs.getString("telefono"));
                proveedor.put("vendedor", rs.getString("vendedor"));

                proveedores.add(proveedor);
            }

        } catch (SQLException e) {
            throw new ServletException("Error al consultar la tabla proveedores", e);
        }

        request.setAttribute("proveedores", proveedores);

        // Mensaje de error enviado por doPost (si lo hubo)
        String error = request.getParameter("error");
        if (error != null && !error.trim().isEmpty()) {
            request.setAttribute("error", error);
        }

       request.getRequestDispatcher("/WEB-INF/Proveedores.jsp").forward(request, response);
    }

    // ---------------------------------------------------------------
    // REGISTRAR, EDITAR Y ELIMINAR
    // ---------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String accion = param(request, "accion");

        if (accion.isEmpty()) {
            redirigirConError(request, response, "No se especificó la acción.");
            return;
        }

        String sql;

        switch (accion) {

            case "guardar":
                sql = "INSERT INTO proveedores (nit, nombre, telefono, vendedor) "
                    + "VALUES (?, ?, ?, ?)";
                break;

            case "editar":
                sql = "UPDATE proveedores SET nombre=?, telefono=?, vendedor=? "
                    + "WHERE nit=?";
                break;

            case "eliminar":
                sql = "DELETE FROM proveedores WHERE nit=?";
                break;

            default:
                redirigirConError(request, response, "Acción no válida: " + accion);
                return;
        }

        // El NIT es obligatorio en las tres acciones
        if (param(request, "nit").isEmpty()) {
            redirigirConError(request, response, "El NIT es obligatorio.");
            return;
        }

        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            switch (accion) {

                case "guardar":
                    ps.setString(1, param(request, "nit"));
                    ps.setString(2, param(request, "nombre"));
                    ps.setString(3, param(request, "telefono"));
                    ps.setString(4, param(request, "vendedor"));
                    break;

                case "editar":
                    ps.setString(1, param(request, "nombre"));
                    ps.setString(2, param(request, "telefono"));
                    ps.setString(3, param(request, "vendedor"));
                    ps.setString(4, param(request, "nit"));
                    break;

                case "eliminar":
                    ps.setString(1, param(request, "nit"));
                    break;
            }

            ps.executeUpdate();

        } catch (SQLException e) {
            // 1062 = llave duplicada en MySQL
            if (e.getErrorCode() == 1062) {
                redirigirConError(request, response,
                        "Ya existe un proveedor con ese NIT.");
            } else {
                redirigirConError(request, response,
                        "Error de base de datos: " + e.getMessage());
            }
            return;
        }

        response.sendRedirect(request.getContextPath() + "/proveedores");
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

        response.sendRedirect(request.getContextPath() + "/proveedores?error="
                + URLEncoder.encode(mensaje, StandardCharsets.UTF_8));
    }
}