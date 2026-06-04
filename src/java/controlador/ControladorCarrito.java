package controlador;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.CarritoDAO;
import modelo.DireccionDAO;
import modelo.MetodoPagoDAO;
import java.util.List;
import java.util.stream.Collectors;
import modelo.CarritoItem;
import modelo.ProductoDAO;
import modelo.Usuario;

@WebServlet("/carrito")
public class ControladorCarrito extends HttpServlet {
    CarritoDAO dao = new CarritoDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        Usuario u = (Usuario) request.getSession().getAttribute("usuario");

        // Protección contra nulos para evitar errores 500
        if (accion == null || accion.equals("ver")) {
            if (u != null) {
                List<CarritoItem> items = dao.listar(u.getId());
                request.setAttribute("items_c", items);
            }
            request.getRequestDispatcher("carrito.jsp").forward(request, response);
            return;
        }

        if ("agregar".equals(accion)) {
            String idProd = request.getParameter("id");
            CarritoItem itemResponse = null;

            if (u != null) {
                String idCar = dao.obtenerOCrearCarrito(u.getId());
                dao.agregarProducto(idCar, idProd);
                itemResponse = dao.listar(u.getId()).stream()
                        .filter(it -> it.getIdProducto().equals(idProd))
                        .findFirst().orElse(null);
            } else {
                java.util.List<CarritoItem> guestCart = (java.util.List<CarritoItem>) request.getSession()
                        .getAttribute("guestCart");
                if (guestCart == null)
                    guestCart = new java.util.ArrayList<>();

                boolean exists = false;
                for (CarritoItem item : guestCart) {
                    if (item.getIdProducto().equals(idProd)) {
                        item.setCantidad(item.getCantidad() + 1);
                        itemResponse = item;
                        exists = true;
                        break;
                    }
                }
                if (!exists) {
                    CarritoItem newItem = new CarritoItem();
                    newItem.setIdProducto(idProd);
                    newItem.setCantidad(1);
                    modelo.Producto p = new ProductoDAO().buscarPorId(idProd);
                    if (p != null) {
                        newItem.setNombre(p.getNombre());
                        newItem.setPrecio(p.getPrecio());
                        newItem.setImagen(p.getImagen());
                    }
                    guestCart.add(newItem);
                    itemResponse = newItem;
                }
                request.getSession().setAttribute("guestCart", guestCart);
            }

            // Responder con JSON para evitar recarga de página
            response.setContentType("application/json");
            if (itemResponse != null) {
                // Obtenemos el stock para que el sidebar sepa el limite del dropdown
                modelo.Producto p = new ProductoDAO().buscarPorId(idProd);
                int stock = (p != null) ? p.getStock() : 10;

                response.getWriter().print("{\"status\":\"ok\",\"item\":{" +
                        "\"id\":\""
                        + (itemResponse.getId() != null ? itemResponse.getId() : itemResponse.getIdProducto()) + "\"," +
                        "\"idProducto\":\"" + itemResponse.getIdProducto() + "\"," +
                        "\"nombre\":\"" + itemResponse.getNombre() + "\"," +
                        "\"precio\":" + itemResponse.getPrecio() + "," +
                        "\"cantidad\":" + itemResponse.getCantidad() + "," +
                        "\"imagen\":\"" + (itemResponse.getImagen() != null ? itemResponse.getImagen() : "") + "\"," +
                        "\"subtotal\":" + itemResponse.getSubtotal() + "," +
                        "\"stock\":" + stock + "}}");
            } else {
                response.getWriter().print("{\"status\":\"error\",\"message\":\"No se pudo procesar la solicitud\"}");
            }
            return;
        }

        if ("actualizar".equals(accion)) {
            String id = request.getParameter("id");
            int cantidad = Integer.parseInt(request.getParameter("cantidad"));
            if (u != null) {
                // Actualizar en base de datos (id es el id del detalle)
                dao.actualizarCantidad(id, cantidad);
            } else {
                // Actualizar en sesión (id es el id del producto)
                java.util.List<CarritoItem> guestCart = (java.util.List<CarritoItem>) request.getSession()
                        .getAttribute("guestCart");
                if (guestCart != null) {
                    for (CarritoItem item : guestCart) {
                        if (item.getIdProducto().equals(id)) {
                            item.setCantidad(cantidad);
                            break;
                        }
                    }
                }
            }
            response.getWriter().print("ok");
            return;
        }

        if ("seleccionar".equals(accion)) {
            String id = request.getParameter("id");
            boolean estado = Boolean.parseBoolean(request.getParameter("estado"));
            if (u != null) {
                dao.actualizarSeleccion(id, estado);
            } else {
                java.util.List<CarritoItem> guestCart = (java.util.List<CarritoItem>) request.getSession()
                        .getAttribute("guestCart");
                if (guestCart != null) {
                    for (CarritoItem item : guestCart) {
                        if (item.getIdProducto().equals(id)) {
                            item.setSeleccionado(estado);
                            break;
                        }
                    }
                }
            }
            response.getWriter().print("ok");
            return;
        }

        if ("seleccionarTodo".equals(accion)) {
            boolean estado = Boolean.parseBoolean(request.getParameter("estado"));
            if (u != null) {
                dao.actualizarSeleccionTodo(u.getId(), estado);
            } else {
                java.util.List<CarritoItem> guestCart = (java.util.List<CarritoItem>) request.getSession()
                        .getAttribute("guestCart");
                if (guestCart != null) {
                    for (CarritoItem item : guestCart)
                        item.setSeleccionado(estado);
                }
            }
            response.getWriter().print("ok");
            return;
        }

        if ("prepararCheckout".equals(accion)) {
            if (u == null) {
                response.sendRedirect("login.jsp");
                return;
            }

            List<CarritoItem> allItems = dao.listar(u.getId());
            List<CarritoItem> selectedItems = allItems.stream()
                    .filter(CarritoItem::isSeleccionado)
                    .collect(Collectors.toList());

            if (selectedItems.isEmpty()) {
                response.sendRedirect("carrito.jsp");
                return;
            }

            double total = selectedItems.stream().mapToDouble(CarritoItem::getSubtotal).sum();

            request.setAttribute("selectedItems", selectedItems);
            request.setAttribute("total", total);
            request.setAttribute("direcciones", new DireccionDAO().listarPorUsuario(u.getId()));
            request.setAttribute("metodos", new MetodoPagoDAO().listar());
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
            return;
        }

        if (u == null) {
            response.setStatus(401);
            return;
        }

        if ("eliminar".equals(accion)) {
            String idItem = request.getParameter("id");
            dao.eliminarItem(idItem);
            if (request.getParameter("ajax") != null) {
                response.getWriter().print("ok");
            } else {
                response.sendRedirect("carrito.jsp");
            }
            return;
        } else if ("finalizarCompra".equals(accion)) {
            // Capturamos los datos finales elegidos en checkout.jsp
            String idDireccion = request.getParameter("idDireccionFinal");
            String idMetodoPago = request.getParameter("idMetodoPagoFinal");

            // Validación de seguridad para evitar compras incompletas por fallos en JS
            if (idDireccion == null || idMetodoPago == null || idDireccion.isEmpty() || idMetodoPago.isEmpty()) {
                response.sendRedirect("carrito.jsp?error=datos_insuficientes");
                return;
            }

            String idPedido = dao.procesarCompra(u.getId(), idDireccion, idMetodoPago);

            if (idPedido != null) {
                response.sendRedirect("pedidos?accion=verExito&id=" + idPedido);
            } else {
                response.sendRedirect("carrito.jsp?error=pago");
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