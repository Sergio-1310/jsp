package controlador;

import modelo.Usuario;
import modelo.UsuarioDAO;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ControladorPerfil")
public class ControladorPerfil extends HttpServlet {

    UsuarioDAO dao = new UsuarioDAO();

    protected void processRequest(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        HttpSession sesion = request.getSession();
        Usuario usuarioSesion = (Usuario) sesion.getAttribute("usuario");

        if (usuarioSesion == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("Actualizar".equalsIgnoreCase(accion)) {

            Usuario u = new Usuario();

            u.setId(usuarioSesion.getId());
            u.setNombre(request.getParameter("nombre"));
            u.setApellido(request.getParameter("apellido"));
            u.setDni(request.getParameter("dni"));
            u.setTelefono(request.getParameter("telefono"));
            u.setEmail(usuarioSesion.getEmail());
            u.setRol(usuarioSesion.getRol());

            boolean actualizado = dao.actualizarPerfil(u);

            if (actualizado) {
                sesion.setAttribute("usuario",
                        dao.obtenerPorId(usuarioSesion.getId()));
                // Guardamos el mensaje en sesión debido al sendRedirect
                sesion.setAttribute("msgPerfil", "¡Tus datos de perfil se actualizaron correctamente!");
            } else {
                sesion.setAttribute("msgPerfil", "Hubo un error al actualizar el perfil.");
            }

            response.sendRedirect("perfil.jsp");
            return;
        }

        if ("CambiarPassword".equalsIgnoreCase(accion)) {

            String actual = request.getParameter("actual");
            String nueva = request.getParameter("nueva");

            // Ejecutamos el cambio de contraseña
            boolean cambiado = dao.cambiarPassword(
                    usuarioSesion.getId(),
                    actual,
                    nueva);

            if (cambiado) {
                sesion.setAttribute("msgPassword", "¡Tu contraseña ha sido cambiada con éxito!");
            } else {
                sesion.setAttribute("msgPassword", "La contraseña actual no es correcta.");
            }

            response.sendRedirect("perfil.jsp");
            return;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}