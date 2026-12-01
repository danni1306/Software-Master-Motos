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
 
@WebServlet("/inventario")
public class InventarioServlet extends HttpServlet {
 
    private static final long serialVersionUID = 1L;
 
    // ---------------------------------------------------------------
    // CONSULTAR PRODUCTOS (tabla: inventario)
    // ---------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
 
        request.setCharacterEncoding("UTF-8");
 
        List<Map<String, Object>> productos = new ArrayList<>();
 
        String sql = "SELECT codigo, nombre, modelo, cantidad, marca, proveedor, precio "
                   + "FROM inventario ORDER BY codigo";
 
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
                producto.put("precio", rs.getBigDecimal("precio"));
 
                productos.add(producto);
            }
 
        } catch (SQLException e) {
            throw new ServletException("Error al consultar la tabla inventario", e);
        }
 
        request.setAttribute("productos", productos);
 
        // Mensaje de error enviado por doPost (si lo hubo)
        String error = request.getParameter("error");
        if (error != null && !error.trim().isEmpty()) {
            request.setAttribute("error", error);
        }
 
        request.getRequestDispatcher("/index.jsp").forward(request, response);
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
                sql = "INSERT INTO inventario "
                    + "(codigo, nombre, modelo, cantidad, marca, proveedor, precio) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";
                break;
 
            case "editar":
                sql = "UPDATE inventario SET nombre=?, modelo=?, cantidad=?, "
                    + "marca=?, proveedor=?, precio=? WHERE codigo=?";
                break;
 
            case "eliminar":
                sql = "DELETE FROM inventario WHERE codigo=?";
                break;
 
            default:
                redirigirConError(request, response, "Acción no válida: " + accion);
                return;
        }
 
        try (Connection con = new conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
 
            switch (accion) {
 
                case "guardar":
                    ps.setInt(1, Integer.parseInt(param(request, "codigo")));
                    ps.setString(2, param(request, "nombre"));
                    ps.setString(3, param(request, "modelo"));
                    ps.setInt(4, Integer.parseInt(param(request, "cantidad")));
                    ps.setString(5, param(request, "marca"));
                    ps.setString(6, param(request, "proveedor"));
                    ps.setBigDecimal(7, new BigDecimal(param(request, "precio")));
                    break;
 
                case "editar":
                    ps.setString(1, param(request, "nombre"));
                    ps.setString(2, param(request, "modelo"));
                    ps.setInt(3, Integer.parseInt(param(request, "cantidad")));
                    ps.setString(4, param(request, "marca"));
                    ps.setString(5, param(request, "proveedor"));
                    ps.setBigDecimal(6, new BigDecimal(param(request, "precio")));
                    ps.setInt(7, Integer.parseInt(param(request, "codigo")));
                    break;
 
                case "eliminar":
                    ps.setInt(1, Integer.parseInt(param(request, "codigo")));
                    break;
            }
 
            ps.executeUpdate();
 
        } catch (NumberFormatException e) {
            redirigirConError(request, response,
                    "Código, cantidad y precio deben ser valores numéricos.");
            return;
 
        } catch (SQLException e) {
            // 1062 = llave duplicada en MySQL
            if (e.getErrorCode() == 1062) {
                redirigirConError(request, response,
                        "Ya existe un producto con ese código.");
            } else {
                redirigirConError(request, response,
                        "Error de base de datos: " + e.getMessage());
            }
            return;
        }
 
        response.sendRedirect(request.getContextPath() + "/inventario");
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
 
        response.sendRedirect(request.getContextPath() + "/inventario?error="
                + URLEncoder.encode(mensaje, StandardCharsets.UTF_8));
    }
}