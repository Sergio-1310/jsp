package controlador;

import java.io.IOException;
import com.google.gson.Gson;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import modelo.Comentario;
import java.util.Map;
import modelo.ComentarioDAO;
import modelo.Producto;
import modelo.ProductoDAO;
import modelo.Usuario;

@WebServlet("/resena")
public class ControladorResena extends HttpServlet {

    ProductoDAO pDao = new ProductoDAO();
    ComentarioDAO cDao = new ComentarioDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Usuario u = (Usuario) session.getAttribute("usuario");

        if (u == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null)
            accion = "verMisResenas"; // Acción por defecto

        switch (accion) {
            case "guardar":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> jsonResponse = new java.util.HashMap<>();
                try {
                    String idPedDet = request.getParameter("idPedidoDetalle");
                    String asunto = request.getParameter("asunto");
                    String idComentario = request.getParameter("idComentario"); // Nuevo campo para editar
                    String descripcion = request.getParameter("descripcion");

                    if (idPedDet == null || idPedDet.trim().isEmpty() ||
                            asunto == null || asunto.trim().isEmpty() ||
                            descripcion == null || descripcion.trim().isEmpty()) {
                        jsonResponse.put("status", "error");
                        jsonResponse.put("message", "Completa el asunto y la descripción de tu reseña.");
                    } else if (!cDao.perteneceAUsuario(idPedDet, u.getId())) {
                        // Seguridad: solo se puede reseñar una compra propia.
                        jsonResponse.put("status", "error");
                        jsonResponse.put("message", "No puedes reseñar una compra que no te pertenece.");
                    } else {
                        Comentario c = new Comentario();
                        c.setIdPedidoDetalle(idPedDet);
                        c.setIdUsuario(u.getId());
                        c.setAsunto(asunto);
                        c.setDescripcion(descripcion);

                        boolean ok;
                        if (idComentario != null && !idComentario.isEmpty()) {
                            // Si viene un ID de comentario, es una actualización
                            c.setId(idComentario);
                            ok = cDao.actualizar(c);
                        } else {
                            // Si no, es una inserción de una nueva reseña
                            ok = cDao.insertar(c);
                        }

                        if (ok) {
                            jsonResponse.put("status", "ok");
                        } else {
                            jsonResponse.put("status", "error");
                            jsonResponse.put("message", "No se pudo guardar el comentario en la base de datos.");
                        }
                    }
                } catch (Exception e) {
                    jsonResponse.put("status", "error");
                    jsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(jsonResponse));
                break;
            case "verMisResenas":
            default:
                request.setAttribute("productosConResenas", cDao.listarAgrupadoPorUsuario(u.getId()));
                request.getRequestDispatcher("resenas.jsp").forward(request, response);
                break;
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