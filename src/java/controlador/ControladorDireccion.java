package controlador;

import modelo.DireccionDAO;
import modelo.Usuario;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ControladorDireccion")
public class ControladorDireccion extends HttpServlet {

    DireccionDAO dao = new DireccionDAO();

    protected void processRequest(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        HttpSession sesion = request.getSession();

        Usuario usuario =
                (Usuario) sesion.getAttribute("usuario");

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("Agregar".equalsIgnoreCase(accion)) {

            boolean agregado = dao.agregarDireccion(
                    dao.generarProximoId(),
                    usuario.getId(),
                    request.getParameter("direccion"),
                    request.getParameter("referencia"),
                    request.getParameter("ciudad"),
                    false
            );
            
            if (agregado) {
                sesion.setAttribute("msgDireccion", "¡La dirección fue añadida con éxito!");
            } else {
                sesion.setAttribute("msgDireccion", "No se pudo añadir la dirección.");
            }
        }

        if ("Eliminar".equalsIgnoreCase(accion)) {

            boolean eliminado = dao.eliminarDireccion(
                    request.getParameter("id")
            );
            
            if (eliminado) {
                sesion.setAttribute("msgDireccion", "Dirección eliminada correctamente.");
            }
        }

        response.sendRedirect("perfil.jsp");
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}