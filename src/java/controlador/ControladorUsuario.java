package controlador;

import java.util.List;
import modelo.CarritoDAO;
import modelo.CarritoItem;
import modelo.Usuario;
import modelo.UsuarioDAO;

import java.io.IOException;
import javax.servlet.http.HttpSession;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/auth")
public class ControladorUsuario extends HttpServlet {

    UsuarioDAO dao = new UsuarioDAO();

    protected void processRequest(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        if (accion != null && accion.equalsIgnoreCase("Ingresar")) {

            String email = request.getParameter("txtemail");
            String pass = request.getParameter("txtpass");

            Usuario u = dao.validar(email, pass);

            if (u != null && u.getEmail() != null) {

                HttpSession session = request.getSession();

                // MIGRACIÓN: Si el invitado tenía productos en el carrito, los pasamos a su
                // cuenta
                List<CarritoItem> guestCart = (List<CarritoItem>) session.getAttribute("guestCart");
                if (guestCart != null && !guestCart.isEmpty()) {
                    CarritoDAO cDao = new CarritoDAO();
                    String idCar = cDao.obtenerOCrearCarrito(u.getId());
                    for (CarritoItem item : guestCart) {
                        cDao.agregarProducto(idCar, item.getIdProducto(), item.getCantidad());
                    }
                    // Limpiamos el carrito de invitado de la sesión para evitar duplicados
                    session.removeAttribute("guestCart");
                }

                session.setAttribute("usuario", u);

                if ("ADMIN".equalsIgnoreCase(u.getRol()) || "EMPLEADO".equalsIgnoreCase(u.getRol())) {
                    // Se redirige a /admin sin acción para que muestre la página de bienvenida por defecto.
                    response.sendRedirect("admin");
                } else {
                    response.sendRedirect("productos");
                }

            } else {

                response.sendRedirect("login.jsp");

            }
        } else if (accion != null && accion.equalsIgnoreCase("Registrar")) {
            String nombre = request.getParameter("regNombre");
            String apellido = request.getParameter("regApellido");
            String dni = request.getParameter("regDni");
            String telefono = request.getParameter("regTelefono");
            String email = request.getParameter("regEmail");
            String pass = request.getParameter("regPass");

            Usuario u = new Usuario();
            u.setId(dao.generarProximoId());
            u.setNombre(nombre);
            u.setApellido(apellido);
            u.setDni(dni);
            u.setTelefono(telefono);
            u.setEmail(email);
            u.setContrasena(pass);

            boolean datosValidos = nombre != null && apellido != null && dni != null
                    && telefono != null && email != null && pass != null
                    && nombre.matches("[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\\s]+")
                    && apellido.matches("[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\\s]+")
                    && dni.matches("\\d{8}")
                    && telefono.matches("9\\d{8}")
                    && email.matches("(?i)[a-z0-9._%+-]+@gmail\\.com")
                    && pass.matches("^(?=.*[A-Z])(?=.*\\d)(?=.*[^A-Za-z0-9]).{8,}$");

            if (datosValidos) {
                dao.insertar(u);
            } else {
                request.getSession().setAttribute("regError",
                        "Revisa los datos del formulario. No se pudo crear la cuenta.");
                request.getSession().setAttribute("authTab", "register");
            }

            response.sendRedirect("login.jsp");
        } else if (accion != null && accion.equalsIgnoreCase("Salir")) {
            // Destruye la sesión actual del usuario
            request.getSession().invalidate();
            // Redirige al catálogo para verlo como invitado
            response.sendRedirect("productos");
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