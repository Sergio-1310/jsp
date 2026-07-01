package filter;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import modelo.CarritoDAO;
import modelo.ProductoDAO;
import modelo.Usuario;

@WebFilter("/*")
public class NavbarFilter implements Filter {
    private ProductoDAO pDao = new ProductoDAO();
    private CarritoDAO cDao = new CarritoDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpSession session = req.getSession();

        // Cargamos categorías y productos globales si no existen o están vacíos
        Object cats = req.getServletContext().getAttribute("categorias");
        if (cats == null || ((java.util.List) cats).isEmpty()) {
            req.getServletContext().setAttribute("categorias", pDao.listarCategorias(null));
        }

        if (req.getServletContext().getAttribute("productos") == null) {
            req.getServletContext().setAttribute("productos", pDao.listar(null));
        }

        // Cargamos el carrito del usuario logueado en cada request para mantenerlo
        // actualizado
        Usuario u = (Usuario) session.getAttribute("usuario");
        if (u != null) {
            req.setAttribute("items_c", cDao.listar(u.getId()));
        }

        chain.doFilter(request, response);
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void destroy() {
    }
}