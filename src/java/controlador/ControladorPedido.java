package controlador;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import conexion.Conexion;
import modelo.Usuario;
import com.google.gson.Gson;
import modelo.Comentario;
import modelo.ComentarioDAO;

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
        } else if ("crearComentarioAjax".equals(accion)) {
            crearComentarioAjax(request, response, u);
        } else if ("editarComentarioAjax".equals(accion)) {
            editarComentarioAjax(request, response, u);
        } else if ("obtenerComentarioAjax".equals(accion)) {
            obtenerComentarioAjax(request, response, u);
        } else if ("obtenerPedidoAjax".equals(accion)) {
            obtenerPedidoAjax(request, response, u);
        }
    }

    private void obtenerPedidoAjax(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        String jsonResult = "{}";
        String idPedido = request.getParameter("id");
        Conexion con = new Conexion();
        try (Connection cn = con.conectar()) {
            String sql = "SELECT p.id, p.fecha, p.estado, pag.monto, mp.nombre as metodo_pago, d.direccion, d.ciudad, d.referencia "
                    + "FROM pedidos p "
                    + "LEFT JOIN pagos pag ON p.id = pag.id_pedido "
                    + "LEFT JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id "
                    + "LEFT JOIN envios e ON p.id = e.id_pedido "
                    + "LEFT JOIN direcciones d ON e.id_direccion = d.id "
                    + "WHERE p.id = ? AND p.id_usuario = ?";
            PreparedStatement ps = cn.prepareStatement(sql);
            ps.setString(1, idPedido);
            ps.setString(2, u.getId());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Map<String, Object> pedido = new HashMap<>();
                pedido.put("id", rs.getString("id"));
                pedido.put("fecha", rs.getTimestamp("fecha"));
                pedido.put("estado", rs.getString("estado"));
                pedido.put("monto", rs.getDouble("monto"));
                pedido.put("metodo_pago", rs.getString("metodo_pago"));
                pedido.put("direccion", rs.getString("direccion"));
                pedido.put("ciudad", rs.getString("ciudad"));

                List<Map<String, Object>> detalles = new ArrayList<>();
                String sqlDet = "SELECT pd.id as id_detalle, pd.cantidad, pd.precio, pr.nombre FROM pedidos_detalle pd JOIN productos pr ON pd.id_producto = pr.id WHERE pd.id_pedido = ?";
                PreparedStatement psD = cn.prepareStatement(sqlDet);
                psD.setString(1, idPedido);
                ResultSet rsD = psD.executeQuery();
                while (rsD.next()) {
                    Map<String, Object> d = new HashMap<>();
                    d.put("id", rsD.getString("id_detalle"));
                    d.put("nombre", rsD.getString("nombre"));
                    d.put("cantidad", rsD.getInt("cantidad"));
                    d.put("precio", rsD.getDouble("precio"));
                    detalles.add(d);
                }
                pedido.put("detalles", detalles);
                jsonResult = new Gson().toJson(pedido);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        java.io.PrintWriter out = response.getWriter();
        out.print(jsonResult);
        out.flush();
        out.close();
    }

    private void crearComentarioAjax(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        Map<String, Object> resp = new HashMap<>();
        try {
            String idPedidoDetalle = request.getParameter("id_pedido_detalle");
            String asunto = request.getParameter("asunto");
            String descripcion = request.getParameter("descripcion");
            Comentario c = new Comentario();
            c.setIdPedidoDetalle(idPedidoDetalle);
            c.setIdUsuario(u.getId());
            c.setAsunto(asunto);
            c.setDescripcion(descripcion);
            ComentarioDAO cDao = new ComentarioDAO();
            boolean exito = cDao.insertar(c);
            resp.put("status", exito ? "ok" : "error");
            resp.put("message", exito ? "Resena enviada." : "No se pudo enviar la resena.");
        } catch (Exception e) {
            e.printStackTrace();
            resp.put("status", "error");
            resp.put("message", "Error: " + e.getMessage());
        }
        String json = new Gson().toJson(resp);
        java.io.PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
        out.close();
    }

    private void editarComentarioAjax(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        Map<String, Object> resp = new HashMap<>();
        try {
            String id = request.getParameter("id");
            String asunto = request.getParameter("asunto");
            String descripcion = request.getParameter("descripcion");
            ComentarioDAO cDao = new ComentarioDAO();
            Comentario comentario = new Comentario();
            comentario.setId(id);
            comentario.setAsunto(asunto);
            comentario.setDescripcion(descripcion);
            boolean exito = cDao.actualizar(comentario);
            resp.put("status", exito ? "ok" : "error");
            resp.put("message", exito ? "Resena actualizada." : "No se pudo actualizar la resena.");
        } catch (Exception e) {
            e.printStackTrace();
            resp.put("status", "error");
            resp.put("message", "Error: " + e.getMessage());
        }
        String json = new Gson().toJson(resp);
        java.io.PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
        out.close();
    }

    private void obtenerComentarioAjax(HttpServletRequest request, HttpServletResponse response, Usuario u)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        String json = "{}";
        try {
            String id = request.getParameter("id");
            ComentarioDAO cDao = new ComentarioDAO();
            Comentario c = cDao.buscarPorId(id);
            if (c != null) {
                json = new Gson().toJson(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        java.io.PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
        out.close();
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
                String sqlDet = "SELECT pd.id as id_detalle, pd.cantidad, pd.precio, pr.nombre FROM pedidos_detalle pd JOIN productos pr ON pd.id_producto = pr.id WHERE pd.id_pedido = ?";
                try (PreparedStatement psD = cn.prepareStatement(sqlDet)) {
                    psD.setString(1, idPed);
                    ResultSet rsD = psD.executeQuery();
                    while (rsD.next()) {
                        Map<String, Object> d = new HashMap<>();
                        d.put("id", rsD.getString("id_detalle"));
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
        ComentarioDAO comentarioDAO = new ComentarioDAO();

        // La vista web/resenas.jsp espera: productosConResenas -> List<ProductoResenas>
        // donde cada elemento tiene: pr.producto y pr.resenas.
        request.setAttribute("productosConResenas", comentarioDAO.listarAgrupadoPorUsuario(u.getId()));
        request.getRequestDispatcher("resenas.jsp").forward(request, response);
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