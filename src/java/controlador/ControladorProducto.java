/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package controlador;

import modelo.ProductoDAO;
import modelo.ComentarioDAO;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpSession;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ControladorProducto", urlPatterns = { "/productos" })
public class ControladorProducto extends HttpServlet {

    ProductoDAO dao = new ProductoDAO();
    ComentarioDAO cdao = new ComentarioDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        if (id != null && !id.isEmpty()) {
            // Lógica para ver detalle de producto
            request.setAttribute("p", dao.buscarPorId(id));
            request.setAttribute("nombreProveedor", dao.obtenerNombreProveedor(id));
            request.setAttribute("comentarios", cdao.listarPorProducto(id, true));

            // Verificamos si el usuario puede comentar este producto
            HttpSession session = request.getSession();
            modelo.Usuario u = (modelo.Usuario) session.getAttribute("usuario");
            if (u != null) {
                // Compra pendiente de reseñar (habilita el formulario "Escribe tu opinión")
                String idPedidoDetalle = cdao.obtenerIdPedidoDetalleParaComentar(u.getId(), id);
                request.setAttribute("idPedidoDetalleParaComentar", idPedidoDetalle);

                // Respaldo: si venimos desde "Mis Reseñas" a editar una reseña puntual
                // que no aparece en la lista pública (p.ej. oculta por moderación),
                // la cargamos para poder editarla igual desde aquí. Si la reseña ya
                // está ACTIVA, no hace falta este panel: ya se edita desde su propia
                // tarjeta en la grilla de comentarios (evita el formulario duplicado).
                String idComentarioEditar = request.getParameter("editarComentario");
                if (idComentarioEditar != null && !idComentarioEditar.isEmpty()) {
                    modelo.Comentario comentarioEditar = cdao.buscarPorId(idComentarioEditar);
                    if (comentarioEditar != null && u.getId().equals(comentarioEditar.getIdUsuario())
                            && !"ACTIVO".equals(comentarioEditar.getEstado())) {
                        request.setAttribute("comentarioEditarOculto", comentarioEditar);
                    }
                }
            }
            request.getRequestDispatcher("detalleProducto.jsp").forward(request, response);
            return;
        }

        // Cargamos todas las listas necesarias para productos.jsp
        request.setAttribute("productos", dao.listar(null));
        request.setAttribute("tendencia", dao.listarTendencia());
        request.setAttribute("ultimos", dao.listarUltimos());

        request.getRequestDispatcher("productos.jsp").forward(request, response);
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
