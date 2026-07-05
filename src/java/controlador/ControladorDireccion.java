package controlador;

import modelo.DireccionDAO;
import modelo.Usuario;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/direcciones")
public class ControladorDireccion extends HttpServlet {

    DireccionDAO dao = new DireccionDAO();

    protected void processRequest(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        HttpSession sesion = request.getSession();

        Usuario usuario = (Usuario) sesion.getAttribute("usuario");

        if (usuario == null) {

            response.sendRedirect("login.jsp");
            return;
        }

        if ("Agregar".equalsIgnoreCase(accion)) {

            dao.agregarDireccion(
                    dao.generarProximoId(),
                    usuario.getId(),
                    request.getParameter("direccion"),
                    request.getParameter("referencia"),
                    request.getParameter("ciudad"),
                    false);
        }

        if ("Eliminar".equalsIgnoreCase(accion)) {

            dao.eliminarDireccion(
                    request.getParameter("id"));
        }

        if ("Editar".equalsIgnoreCase(accion)) {
            dao.actualizarDireccion(
                    request.getParameter("id"),
                    request.getParameter("direccion"),
                    request.getParameter("referencia"),
                    request.getParameter("ciudad"));
        }

        response.sendRedirect("perfil");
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