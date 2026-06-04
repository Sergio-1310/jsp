package controlador;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import conexion.Conexion;
import modelo.Usuario;

@WebServlet("/pedidos")
public class ControladorPedido extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        Usuario u = (Usuario) request.getSession().getAttribute("usuario");

        if (u == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("verExito".equals(accion)) {
            verExito(request, response, u);
        } else if ("verMisPedidos".equals(accion)) {
            verMisPedidos(request, response, u);
        } else if ("misResenas".equals(accion)) {
            verMisResenas(request, response, u);
        }
    }

    private void verMisPedidos(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        Conexion con = new Conexion();
        List<Map<String, Object>> pedidosList = new ArrayList<>();

        try (Connection cn = con.conectar()) {
            String sqlPedidos = "SELECT p.id, p.fecha, p.estado, pag.monto, mp.nombre as metodo_pago, "
                    + "d.direccion, d.ciudad, d.referencia "
                    + "FROM pedidos p "
                    + "LEFT JOIN pagos pag ON p.id = pag.id_pedido "
                    + "LEFT JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id "
                    + "LEFT JOIN envios e ON p.id = e.id_pedido "
                    + "LEFT JOIN direcciones d ON e.id_direccion = d.id "
                    + "WHERE p.id_usuario = ? "
                    + "ORDER BY p.fecha DESC";

            PreparedStatement ps = cn.prepareStatement(sqlPedidos);
            ps.setString(1, u.getId());
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> p = new HashMap<>();
                String idPed = rs.getString("id");
                p.put("id", idPed);
                p.put("fecha", rs.getTimestamp("fecha"));
                p.put("estado", rs.getString("estado"));
                p.put("monto", rs.getDouble("monto"));
                p.put("metodo_pago", rs.getString("metodo_pago"));
                p.put("direccion", rs.getString("direccion"));
                p.put("ciudad", rs.getString("ciudad"));
                p.put("referencia", rs.getString("referencia"));

                List<Map<String, Object>> detalles = new ArrayList<>();
                String sqlDet = "SELECT pd.cantidad, pd.precio, pr.nombre FROM pedidos_detalle pd JOIN productos pr ON pd.id_producto = pr.id WHERE pd.id_pedido = ?";
                try (PreparedStatement psD = cn.prepareStatement(sqlDet)) {
                    psD.setString(1, idPed);
                    ResultSet rsD = psD.executeQuery();
                    while (rsD.next()) {
                        Map<String, Object> d = new HashMap<>();
                        d.put("nombre", rsD.getString("nombre"));
                        d.put("cantidad", rsD.getInt("cantidad"));
                        d.put("precio", rsD.getDouble("precio"));
                        detalles.add(d);
                    }
                }
                p.put("detalles", detalles);
                pedidosList.add(p);
            }
            request.setAttribute("pedidos", pedidosList);
            request.getRequestDispatcher("pedidos.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void verExito(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        String idPedido = request.getParameter("id");
        Conexion con = new Conexion();

        try (Connection cn = con.conectar()) {
            // Obtener cabecera del pedido
            String sql = "SELECT p.*, mp.nombre as metodo, pag.monto, d.direccion, d.ciudad " +
                    "FROM pedidos p JOIN pagos pag ON p.id = pag.id_pedido " +
                    "JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id " +
                    "JOIN envios e ON p.id = e.id_pedido " +
                    "JOIN direcciones d ON e.id_direccion = d.id " +
                    "WHERE p.id = ? AND p.id_usuario = ?";

            PreparedStatement ps = cn.prepareStatement(sql);
            ps.setString(1, idPedido);
            ps.setString(2, u.getId());
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                Map<String, Object> pedido = new HashMap<>();
                pedido.put("id", rs.getString("id"));
                pedido.put("fecha", rs.getTimestamp("fecha"));
                pedido.put("estado", rs.getString("estado"));
                pedido.put("metodo", rs.getString("metodo"));
                pedido.put("monto", rs.getDouble("monto"));
                pedido.put("direccion", rs.getString("direccion"));
                pedido.put("ciudad", rs.getString("ciudad"));
                request.setAttribute("pedido", pedido);

                // Obtener detalles
                List<Map<String, Object>> detalles = new ArrayList<>();
                String sqlDet = "SELECT pd.*, pr.nombre FROM pedidos_detalle pd JOIN productos pr ON pd.id_producto = pr.id WHERE pd.id_pedido = ?";
                PreparedStatement psD = cn.prepareStatement(sqlDet);
                psD.setString(1, idPedido);
                ResultSet rsD = psD.executeQuery();
                while (rsD.next()) {
                    Map<String, Object> det = new HashMap<>();
                    det.put("nombre", rsD.getString("nombre"));
                    det.put("cantidad", rsD.getInt("cantidad"));
                    det.put("subtotal", rsD.getDouble("precio") * rsD.getInt("cantidad"));
                    detalles.add(det);
                }
                request.setAttribute("detalles", detalles);
                request.getRequestDispatcher("pedidoExito.jsp").forward(request, response);
            } else {
                response.sendRedirect("productos");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void verMisResenas(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        Conexion con = new Conexion();
        List<Map<String, Object>> resenasList = new ArrayList<>();

        try (Connection cn = con.conectar()) {
            String sql = "SELECT c.*, p.nombre as producto_nombre " +
                    "FROM comentarios c " +
                    "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                    "JOIN productos p ON pd.id_producto = p.id " +
                    "WHERE c.id_usuario = ? " +
                    "ORDER BY c.fecha DESC";

            PreparedStatement ps = cn.prepareStatement(sql);
            ps.setString(1, u.getId());
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> r = new HashMap<>();
                r.put("producto_nombre", rs.getString("producto_nombre"));
                r.put("fecha", rs.getTimestamp("fecha"));
                r.put("asunto", rs.getString("asunto"));
                r.put("descripcion", rs.getString("descripcion"));
                r.put("estado", rs.getString("estado"));
                resenasList.add(r);
            }
            request.setAttribute("resenas", resenasList);
            request.getRequestDispatcher("resenas.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("productos");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}