package controlador;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.Favorito;
import modelo.FavoritoDAO;
import modelo.Usuario;

@WebServlet("/favoritos")
public class ControladorFavorito extends HttpServlet {
    FavoritoDAO dao = new FavoritoDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        Usuario u = (Usuario) request.getSession().getAttribute("usuario");

        // Favoritos requiere sesión iniciada (a diferencia del carrito,
        // no tiene sentido una "lista de deseos" para un invitado)
        if (u == null) {
            if ("toggle".equals(accion) || "ids".equals(accion)) {
                response.setContentType("application/json");
                response.getWriter().print("{\"status\":\"error\",\"message\":\"login_requerido\"}");
            } else {
                response.sendRedirect("login.jsp");
            }
            return;
        }

        if (accion == null || accion.equals("ver")) {
            List<Favorito> lista = dao.listar(u.getId());
            request.setAttribute("favoritos", lista);
            request.getRequestDispatcher("favoritos.jsp").forward(request, response);
            return;
        }

        if ("toggle".equals(accion)) {
            String idProducto = request.getParameter("id");
            boolean agregado = dao.toggle(u.getId(), idProducto);

            response.setContentType("application/json");
            response.getWriter().print("{\"status\":\"ok\",\"favorito\":" + agregado + "}");
            return;
        }

        if ("ids".equals(accion)) {
            // Devuelve solo los ids de producto favoritos del usuario,
            // para pintar los corazones ya llenos en productos.jsp
            List<String> ids = dao.listarIdsProductos(u.getId());
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < ids.size(); i++) {
                sb.append("\"").append(ids.get(i)).append("\"");
                if (i < ids.size() - 1)
                    sb.append(",");
            }
            sb.append("]");

            response.setContentType("application/json");
            response.getWriter().print(sb.toString());
            return;
        }

        if ("eliminar".equals(accion)) {
            String idProducto = request.getParameter("id");
            dao.eliminar(u.getId(), idProducto);
            if (request.getParameter("ajax") != null) {
                response.getWriter().print("ok");
            } else {
                response.sendRedirect("favoritos.jsp");
            }
            return;
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        processRequest(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        processRequest(req, resp);
    }
}