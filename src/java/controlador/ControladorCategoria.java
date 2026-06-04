package controlador;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.Producto;
import modelo.ProductoDAO;

@WebServlet(name = "ControladorCategoria", urlPatterns = {"/categorias"})
public class ControladorCategoria extends HttpServlet {

    ProductoDAO dao = new ProductoDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String idCat = request.getParameter("id_categoria");
        String pStr = request.getParameter("page");
        
        int limit = 20;
        int currentPage = (pStr != null) ? Integer.parseInt(pStr) : 1;
        int offset = (currentPage - 1) * limit;
        
        List<Producto> productos;
        String tituloPagina;
        int totalPages = 1;

        if (idCat != null && !idCat.isEmpty()) {
            productos = dao.listarPorCategoria(idCat);
            tituloPagina = "Categoría: " + dao.obtenerNombreCategoria(idCat);
        } else {
            productos = dao.listarPaginado(offset, limit);
            tituloPagina = "Todos los Productos";
            int totalItems = dao.contarTotal();
            totalPages = (int) Math.ceil((double) totalItems / limit);
        }

        request.setAttribute("productos", productos);
        request.setAttribute("tituloPagina", tituloPagina);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("idCat", idCat);

        request.getRequestDispatcher("categorias.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }
}
