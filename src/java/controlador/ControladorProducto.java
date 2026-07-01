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
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ControladorProducto", urlPatterns = { "/productos" })
public class ControladorProducto extends HttpServlet {

    ProductoDAO dao = new ProductoDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        if (id != null && !id.isEmpty()) {
            // Lógica para ver detalle de producto
            request.setAttribute("p", dao.buscarPorId(id));
            request.setAttribute("nombreProveedor", dao.obtenerNombreProveedor(id));
            request.setAttribute("comentarios", new ComentarioDAO().listarPorProducto(id));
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
