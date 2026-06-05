package controlador;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import modelo.CategoriaDAO;
import modelo.Producto;
import modelo.ProductoDAO;
import modelo.Proveedor;
import modelo.Usuario;
import modelo.UsuarioDAO;

@WebServlet("/admin")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5) // Máximo 5MB
public class ControladorAdmin extends HttpServlet {
    ProductoDAO pDao = new ProductoDAO();
    UsuarioDAO uDao = new UsuarioDAO();
    CategoriaDAO cDao = new CategoriaDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        Usuario sesionU = (Usuario) request.getSession().getAttribute("usuario");
        if (sesionU == null || !"ADMIN".equalsIgnoreCase(sesionU.getRol())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null)
            accion = "dashboard";

        switch (accion) {
            case "dashboard": {
                request.setAttribute("totalProductos", pDao.contarTotal());
                request.setAttribute("totalUsuarios", uDao.contarTotal());
                // Aquí podrías agregar más conteos (pedidos, ventas, etc.)
                request.getRequestDispatcher("admin/dashboard.jsp").forward(request, response);
                break;
            }
            case "productos": {
                request.setAttribute("lista", pDao.listar());
                // Enviamos categorías y proveedores para el modal de la misma página
                request.setAttribute("categorias", pDao.listarCategorias());
                request.setAttribute("proveedores", pDao.listarProveedores());
                request.setAttribute("proximoId", pDao.generarProximoId());
                request.getRequestDispatcher("admin/productos.jsp").forward(request, response);
                break;
            }
            case "categorias": {
                request.setAttribute("lista", cDao.listar());
                request.setAttribute("proximoId", cDao.generarProximoId());
                request.getRequestDispatcher("admin/categorias.jsp").forward(request, response);
                break;
            }
            case "guardarCategoria": {
                String idCat = request.getParameter("id");
                String nomCat = request.getParameter("nombre");
                String modoCat = request.getParameter("modo");

                boolean ok;
                if ("edit".equals(modoCat)) {
                    ok = cDao.actualizar(new modelo.Categoria(idCat, nomCat));
                } else {
                    ok = cDao.insertar(new modelo.Categoria(cDao.generarProximoId(), nomCat));
                }

                response.sendRedirect("admin?accion=categorias&res=" + (ok ? "ok" : "error"));
                return;
            }
            case "eliminarCategoria": {
                String idDel = request.getParameter("id");
                cDao.eliminar(idDel);
                response.sendRedirect("admin?accion=categorias");
                return;
            }
            case "proveedores": {
                request.setAttribute("lista", pDao.listarProveedores());
                request.setAttribute("proximoId", pDao.generarProximoIdProveedor());
                request.getRequestDispatcher("admin/proveedores.jsp").forward(request, response);
                break;
            }
            case "guardarProveedor": {
                String idProv = request.getParameter("id");
                String nomProv = request.getParameter("nombre");
                String contProv = request.getParameter("contacto");
                String telProv = request.getParameter("telefono");
                String emailProv = request.getParameter("email");
                String modoProv = request.getParameter("modo");

                Proveedor provObj = new Proveedor();
                provObj.setNombre(nomProv);
                provObj.setContacto(contProv);
                provObj.setTelefono(telProv);
                provObj.setEmail(emailProv);

                boolean okProv;
                if ("edit".equals(modoProv)) {
                    provObj.setId(idProv);
                    okProv = pDao.actualizarProveedor(provObj);
                } else {
                    provObj.setId(pDao.generarProximoIdProveedor());
                    okProv = pDao.insertarProveedor(provObj);
                }
                response.sendRedirect("admin?accion=proveedores&res=" + (okProv ? "ok" : "error"));
                return;
            }
            case "eliminarProveedor": {
                String idDel = request.getParameter("id");
                pDao.eliminarProveedor(idDel);
                response.sendRedirect("admin?accion=proveedores");
                return;
            }
            case "nuevoProducto": {
                // Mantenemos soporte para la página independiente si se desea
                request.setAttribute("categorias", pDao.listarCategorias());
                request.setAttribute("proveedores", pDao.listarProveedores());
                request.setAttribute("proximoId", pDao.generarProximoId());
                request.getRequestDispatcher("admin/producto-form.jsp").forward(request, response);
                break;
            }
            case "editarProducto": {
                String idEdit = request.getParameter("id");
                request.setAttribute("p", pDao.buscarPorId(idEdit));
                request.setAttribute("categorias", pDao.listarCategorias());
                request.setAttribute("proveedores", pDao.listarProveedores());
                request.getRequestDispatcher("admin/producto-form.jsp").forward(request, response);
                break;
            }
            case "insertarProducto":
            case "actualizarProducto":
            case "guardar": {
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String desc = request.getParameter("descripcion");
                    String precioStr = request.getParameter("precio");
                    String stockStr = request.getParameter("stock");
                    String idCat = request.getParameter("id_categoria");
                    String idProv = request.getParameter("id_proveedor");

                    // Detectar modo tanto desde el modal (accion) como desde el form independiente
                    // (modo)
                    String modoInput = request.getParameter("modo");
                    boolean esEdicion = "edit".equals(modoInput) || "actualizarProducto".equals(accion);

                    // Conversión segura de datos numéricos
                    double precio = (precioStr != null && !precioStr.isEmpty()) ? Double.parseDouble(precioStr) : 0.0;
                    int stock = (stockStr != null && !stockStr.isEmpty()) ? Integer.parseInt(stockStr) : 0;

                    Producto pNew = new Producto(id, nombre, desc, precio, stock);

                    boolean exito = false;
                    if (esEdicion) {
                        exito = pDao.actualizar(pNew, idCat);
                    } else {
                        exito = pDao.insertar(pNew, idCat);
                        if (exito && idProv != null) {
                            // Si es nuevo, registramos el ingreso inicial para vincular al proveedor
                            pDao.registrarIngresoInicial(id, idProv, stock, precio);
                        }
                    }

                    if (exito) {
                        // Manejo de imagen
                        Part part = request.getPart("imagen");
                        if (part != null && part.getSize() > 0) {
                            String fileName = id + "_" + part.getSubmittedFileName();
                            String uploadPath = getServletContext().getRealPath("/img");
                            File uploadDir = new File(uploadPath);
                            if (!uploadDir.exists())
                                uploadDir.mkdir();

                            part.write(uploadPath + File.separator + fileName);

                            pDao.insertarImagen(id, fileName);
                        }
                        response.sendRedirect("admin?accion=productos&res=ok");
                    } else {
                        response.sendRedirect("admin?accion=productos&res=error_db");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    response.sendRedirect("admin?accion=productos&res=error_crash");
                }
                return;
            }
            case "usuarios": {
                request.setAttribute("lista", uDao.listar());
                request.setAttribute("proximoId", uDao.generarProximoId());
                request.getRequestDispatcher("admin/usuarios.jsp").forward(request, response);
                break;
            }
            case "guardarUsuario": {
                String id = request.getParameter("id");
                String email = request.getParameter("email");
                String rol = request.getParameter("rol");
                String nombre = request.getParameter("nombre");
                String apellido = request.getParameter("apellido");
                String dni = request.getParameter("dni");
                String tel = request.getParameter("telefono");
                String modo = request.getParameter("modo");

                Usuario u = new Usuario(id, email, request.getParameter("contrasena"), rol, nombre, apellido, dni, tel);
                boolean ok = "edit".equals(modo) ? uDao.actualizarAdmin(u) : uDao.registrarAdmin(u);

                response.sendRedirect("admin?accion=usuarios&res=" + (ok ? "ok" : "error"));
                return;
            }
            case "eliminarUsuario": {
                String idDel = request.getParameter("id");
                uDao.eliminar(idDel);
                response.sendRedirect("admin?accion=usuarios");
                return;
            }
            case "eliminarProducto": {
                String idProd = request.getParameter("id");
                pDao.eliminar(idProd);
                response.sendRedirect("admin?accion=productos");
                break;
            }
            default:
                response.sendRedirect("admin?accion=dashboard");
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
