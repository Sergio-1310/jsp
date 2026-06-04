package controlador;

import modelo.Usuario;
import modelo.UsuarioDAO;
import modelo.Direccion;
import modelo.DireccionDAO;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/perfil")
public class ControladorPerfil extends HttpServlet {

    UsuarioDAO usuarioDAO = new UsuarioDAO();
    DireccionDAO direccionDAO = new DireccionDAO();

    protected void processRequest(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuario");

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String accion = request.getParameter("accion");

        if (accion == null || accion.equalsIgnoreCase("ver")) {
            // Cargar datos frescos del perfil y direcciones
            Usuario uFull = usuarioDAO.obtenerPorId(usuario.getId());
            List<Direccion> direcciones = direccionDAO.listarPorUsuario(usuario.getId());
            int totalDirecciones = direccionDAO.contarDirecciones(usuario.getId());

            request.setAttribute("uPerfil", uFull);
            request.setAttribute("direcciones", direcciones);
            request.setAttribute("totalDirecciones", totalDirecciones);

            request.getRequestDispatcher("perfil.jsp").forward(request, response);
        } else if (accion.equalsIgnoreCase("Actualizar")) {
            Usuario u = new Usuario();
            u.setId(usuario.getId());
            u.setNombre(request.getParameter("nombre"));
            u.setApellido(request.getParameter("apellido"));
            u.setDni(request.getParameter("dni"));
            u.setTelefono(request.getParameter("telefono"));

            usuarioDAO.actualizarPerfil(u);

            // Actualizamos la sesión para que el navbar refleje los cambios de nombre
            session.setAttribute("usuario", usuarioDAO.obtenerPorId(u.getId()));

            response.sendRedirect("perfil");
        } else if (accion.equalsIgnoreCase("CambiarPassword")) {
            String passActual = request.getParameter("actual");
            String passNueva = request.getParameter("nueva");

            // Validamos que la contraseña actual sea correcta antes de cambiarla
            Usuario uValidar = usuarioDAO.validar(usuario.getEmail(), passActual);

            if (uValidar != null) {
                uValidar.setContrasena(passNueva);
                usuarioDAO.cambiarPassword(uValidar);
                response.sendRedirect("perfil?res=pass_ok");
            } else {
                response.sendRedirect("perfil?res=pass_error");
            }
        } else if (accion.equalsIgnoreCase("AgregarDireccion")) {
            // Capturamos los datos de la nueva dirección
            Direccion d = new Direccion();
            d.setIdUsuario(usuario.getId());
            d.setDireccion(request.getParameter("txtDireccion"));
            d.setCiudad(request.getParameter("txtCiudad"));
            d.setReferencia(request.getParameter("txtReferencia"));

            // Registramos en la base de datos
            direccionDAO.registrar(d);

            // Verificamos el origen para la redirección fluida
            String origen = request.getParameter("origen");
            if ("checkout".equals(origen)) {
                response.sendRedirect("carrito?accion=prepararCheckout");
            } else {
                response.sendRedirect("perfil");
            }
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