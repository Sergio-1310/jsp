package controlador;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

import com.google.gson.Gson;
import java.util.List;
import java.util.Map;
import java.io.File;
import modelo.ComentarioDAO;
import modelo.Comentario;
import modelo.Producto;
import modelo.Ingreso;
import modelo.Categoria;
import modelo.Proveedor;
import modelo.ProductoDAO;
import modelo.Usuario;
import modelo.UsuarioDAO;

@WebServlet("/admin")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5) // Máximo 5MB
public class ControladorAdmin extends HttpServlet {
    ProductoDAO pDao = new ProductoDAO();
    UsuarioDAO uDao = new UsuarioDAO();
    ComentarioDAO cDao = new ComentarioDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Usuario sesionU = (Usuario) request.getSession().getAttribute("usuario");
        if (sesionU == null
                || !("ADMIN".equalsIgnoreCase(sesionU.getRol()) || "EMPLEADO".equalsIgnoreCase(sesionU.getRol()))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null)
            accion = "dashboard";

        switch (accion) {
            case "dashboard":
                request.setAttribute("totalProductos", pDao.contarTotal());
                request.setAttribute("totalUsuarios", uDao.contarTotal());
                // Aquí podrías agregar más conteos (pedidos, ventas, etc.)
                request.getRequestDispatcher("admin/dashboard.jsp").forward(request, response);
                break;
            case "productos":
                String busquedaProducto = request.getParameter("q");
                request.setAttribute("lista", pDao.listar(busquedaProducto));
                request.getRequestDispatcher("admin/productos.jsp").forward(request, response);
                break;
            case "nuevoProducto":
                request.setAttribute("categorias", pDao.listarCategorias(null));
                request.setAttribute("proveedores", pDao.listarProveedores(null));
                request.setAttribute("proximoId", pDao.generarProximoId());
                request.getRequestDispatcher("admin/producto-form.jsp").forward(request, response);
                break;
            case "datosParaModal":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> data = new java.util.HashMap<>();
                data.put("proximoId", pDao.generarProximoId());
                data.put("categorias", pDao.listarCategorias(null));
                data.put("proveedores", pDao.listarProveedores(null));
                response.getWriter().write(new Gson().toJson(data));
                return;
            case "obtenerProductoJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idProdJson = request.getParameter("id");
                Producto pJson = pDao.buscarPorId(idProdJson);
                // Aquí podrías añadir más datos si fueran necesarios, como el proveedor
                response.getWriter().write(new Gson().toJson(pJson));
                return;
            case "datosParaModalIngreso":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> ingresoData = new java.util.HashMap<>();
                // Para ingresos, listamos todos los productos y proveedores activos
                ingresoData.put("productos", pDao.listar(null));
                // Usamos "_ALL_" para que el modal también tenga todos los proveedores
                // disponibles
                ingresoData.put("proveedores", pDao.listarProveedores("_ALL_"));
                response.getWriter().write(new Gson().toJson(ingresoData));
                return;
            case "obtenerUsuarioJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idUserJson = request.getParameter("id");
                Usuario uJson = uDao.obtenerPorId(idUserJson);
                response.getWriter().write(new Gson().toJson(uJson));
                return;
            case "obtenerCategoriaJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idCatJson = request.getParameter("id");
                Categoria catJson = pDao.buscarCategoriaPorId(idCatJson);
                response.getWriter().write(new Gson().toJson(catJson));
                return;
            case "obtenerProveedorJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idProvJson = request.getParameter("id");
                Proveedor provJson = pDao.buscarProveedorPorId(idProvJson);
                response.getWriter().write(new Gson().toJson(provJson));
                return;
            case "editarProducto":
                String idEdit = request.getParameter("id");
                request.setAttribute("p", pDao.buscarPorId(idEdit));
                request.setAttribute("categorias", pDao.listarCategorias(null));
                request.setAttribute("proveedores", pDao.listarProveedores(null));
                request.getRequestDispatcher("admin/producto-form.jsp").forward(request, response);
                break;
            case "guardar":
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String desc = request.getParameter("descripcion");
                    String precioStr = request.getParameter("precio");
                    String stockStr = request.getParameter("stock");
                    String idCat = request.getParameter("id_categoria");
                    String idProv = request.getParameter("id_proveedor");
                    String precioCompraStr = request.getParameter("precio_compra");
                    String modo = request.getParameter("modo");

                    // Conversión segura de datos numéricos
                    double precio = (precioStr != null && !precioStr.isEmpty()) ? Double.parseDouble(precioStr) : 0.0;
                    int stock = (stockStr != null && !stockStr.isEmpty()) ? Integer.parseInt(stockStr) : 0;
                    double precioCompra = (precioCompraStr != null && !precioCompraStr.isEmpty())
                            ? Double.parseDouble(precioCompraStr)
                            : 0.0;

                    Producto pNew = new Producto(id, nombre, desc, precio, stock);

                    boolean exito = false;
                    if ("edit".equals(modo)) {
                        // La actualización no necesita la lógica de ingreso, solo actualiza el
                        // producto.
                        exito = pDao.actualizar(pNew, idCat);
                    } else {
                        // Al insertar, usamos el método que también crea el registro de ingreso.
                        exito = pDao.insertar(pNew, idCat, idProv, precioCompra);
                    }

                    if (exito) {
                        // Manejo de imagen
                        Part part = request.getPart("imagen");
                        if (part != null && part.getSize() > 0) {
                            String fileName = part.getSubmittedFileName();
                            String uploadPath = getServletContext().getRealPath("/img");
                            File uploadDir = new File(uploadPath);
                            if (!uploadDir.exists())
                                uploadDir.mkdir();

                            part.write(uploadPath + File.separator + fileName);

                            pDao.actualizarOInsertarImagen(id, fileName);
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
            case "guardarAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> jsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String desc = request.getParameter("descripcion");
                    String precioStr = request.getParameter("precio");
                    String stockStr = request.getParameter("stock");
                    String idCat = request.getParameter("id_categoria");
                    String idProv = request.getParameter("id_proveedor");
                    String precioCompraStr = request.getParameter("precio_compra");
                    String modoAjax = request.getParameter("modo");

                    double precio = (precioStr != null && !precioStr.isEmpty()) ? Double.parseDouble(precioStr) : 0.0;
                    int stock = (stockStr != null && !stockStr.isEmpty()) ? Integer.parseInt(stockStr) : 0;
                    double precioCompra = 0.0;

                    Producto pNew = new Producto(id, nombre, desc, precio, stock);

                    // El precio de compra solo es relevante en modo 'new'
                    if (!"edit".equals(modoAjax) && precioCompraStr != null && !precioCompraStr.isEmpty()) {
                        precioCompra = Double.parseDouble(precioCompraStr);
                    }

                    boolean exito = false;
                    if ("edit".equals(modoAjax)) {
                        exito = pDao.actualizar(pNew, idCat);
                    } else {
                        exito = pDao.insertar(pNew, idCat, idProv, precioCompra);
                    }

                    if (exito) {
                        Part part = request.getPart("imagen");
                        if (part != null && part.getSize() > 0) {
                            String fileName = part.getSubmittedFileName();
                            String uploadPath = getServletContext().getRealPath("/img");
                            File uploadDir = new File(uploadPath);
                            if (!uploadDir.exists())
                                uploadDir.mkdir();
                            part.write(uploadPath + File.separator + fileName);
                            pDao.actualizarOInsertarImagen(id, fileName);
                        }
                        jsonResponse.put("status", "ok");
                        if ("edit".equals(modoAjax)) {
                            jsonResponse.put("message", "Producto actualizado con éxito.");
                        } else {
                            jsonResponse.put("message", "Producto registrado con éxito.");
                            jsonResponse.put("proximoId", pDao.generarProximoId()); // Enviamos el siguiente ID
                        }
                    } else {
                        jsonResponse.put("status", "error");
                        jsonResponse.put("message", "No se pudo " + ("edit".equals(modoAjax) ? "actualizar" : "guardar")
                                + " en la base de datos.");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    jsonResponse.put("status", "error");
                    jsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(jsonResponse));
                return;
            case "guardarUsuarioAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> userJsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String modo = request.getParameter("modo");

                    Usuario u = new Usuario();
                    u.setNombre(request.getParameter("nombre"));
                    u.setApellido(request.getParameter("apellido"));
                    u.setDni(request.getParameter("dni"));
                    u.setTelefono(request.getParameter("telefono"));
                    u.setEmail(request.getParameter("email"));
                    u.setRol(request.getParameter("rol"));

                    String pass = request.getParameter("contrasena");
                    if (pass != null && !pass.isEmpty()) {
                        u.setContrasena(pass);
                    }

                    boolean exito;
                    if ("edit".equals(modo)) {
                        u.setId(id);
                        exito = uDao.actualizar(u);
                        userJsonResponse.put("usuario", uDao.obtenerPorId(id)); // Devolvemos el usuario actualizado
                        userJsonResponse.put("message", "Usuario actualizado con éxito.");
                    } else {
                        // El ID se genera en el DAO
                        exito = uDao.insertar(u);
                        userJsonResponse.put("message", "Usuario registrado con éxito.");
                    }

                    if (exito) {
                        userJsonResponse.put("status", "ok");
                    } else {
                        userJsonResponse.put("status", "error");
                        userJsonResponse.put("message",
                                "No se pudo guardar en la base de datos. Verifique que el DNI y el email no estén ya registrados.");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    userJsonResponse.put("status", "error");
                    userJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(userJsonResponse));
                return;
            case "guardarCategoriaAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> catJsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String modo = request.getParameter("modo");

                    Categoria cat = new Categoria();
                    cat.setId(id);
                    cat.setNombre(nombre);

                    boolean exito;
                    if ("edit".equals(modo)) {
                        exito = pDao.actualizarCategoria(cat);
                        catJsonResponse.put("message", "Categoría actualizada con éxito.");
                    } else {
                        exito = pDao.insertarCategoria(cat);
                        catJsonResponse.put("message", "Categoría registrada con éxito.");
                    }

                    if (exito) {
                        catJsonResponse.put("status", "ok");
                    } else {
                        catJsonResponse.put("status", "error");
                        catJsonResponse.put("message", "No se pudo guardar en la base de datos.");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    catJsonResponse.put("status", "error");
                    catJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(catJsonResponse));
                return;
            case "guardarProveedorAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> provJsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String contacto = request.getParameter("contacto");
                    String telefono = request.getParameter("telefono");
                    String email = request.getParameter("email");
                    String modo = request.getParameter("modo");

                    Proveedor prov = new Proveedor();
                    prov.setNombre(nombre);
                    prov.setContacto(contacto);
                    prov.setTelefono(telefono);
                    prov.setEmail(email);

                    boolean exito;
                    if ("edit".equals(modo)) {
                        prov.setId(id);
                        exito = pDao.actualizarProveedor(prov);
                        provJsonResponse.put("proveedor", pDao.buscarProveedorPorId(id));
                        provJsonResponse.put("message", "Proveedor actualizado con éxito.");
                    } else {
                        prov.setId(pDao.generarProximoIdProveedor());
                        exito = pDao.insertarProveedor(prov);
                        provJsonResponse.put("message", "Proveedor registrado con éxito.");
                    }

                    if (exito) {
                        provJsonResponse.put("status", "ok");
                    } else {
                        provJsonResponse.put("status", "error");
                        provJsonResponse.put("message", "No se pudo guardar en la base de datos.");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    provJsonResponse.put("status", "error");
                    provJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(provJsonResponse));
                return;
            case "guardarIngresoAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> ingresoJsonResponse = new java.util.HashMap<>();
                try {
                    String idProducto = request.getParameter("id_producto");
                    String idProveedor = request.getParameter("id_proveedor");
                    int cantidad = Integer.parseInt(request.getParameter("cantidad"));
                    double precioCompra = Double.parseDouble(request.getParameter("precio_compra"));

                    if (idProducto == null || idProveedor == null || cantidad <= 0 || precioCompra < 0) {
                        ingresoJsonResponse.put("status", "error");
                        ingresoJsonResponse.put("message", "Datos inválidos. Verifica la información.");
                    } else {
                        boolean exito = pDao.registrarIngresoExistente(idProducto, idProveedor, cantidad, precioCompra);
                        if (exito) {
                            ingresoJsonResponse.put("status", "ok");
                            ingresoJsonResponse.put("message", "Ingreso de stock registrado con éxito.");
                        } else {
                            ingresoJsonResponse.put("status", "error");
                            ingresoJsonResponse.put("message", "No se pudo registrar el ingreso en la base de datos.");
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    ingresoJsonResponse.put("status", "error");
                    ingresoJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(ingresoJsonResponse));
                return;
            case "proximoIdProveedor":
                response.setContentType("text/plain");
                response.getWriter().write(pDao.generarProximoIdProveedor());
                return;
            case "proximoIdCategoria":
                response.setContentType("text/plain");
                response.getWriter().write(pDao.generarProximoIdCategoria());
                return;
            case "proveedores":
                String busquedaProveedor = request.getParameter("q");
                // Usamos "_ALL_" para indicar al DAO que queremos todos los proveedores,
                // sin importar su estado.
                request.setAttribute("lista", pDao.listarProveedores("_ALL_"));
                request.setAttribute("q", busquedaProveedor); // Mantenemos el valor de búsqueda si lo hubiera
                request.getRequestDispatcher("admin/proveedores.jsp").forward(request, response);
                return;
            case "categorias":
                String busquedaCategoria = request.getParameter("q");
                request.setAttribute("lista", pDao.listarCategorias(busquedaCategoria));
                request.setAttribute("q", busquedaCategoria);
                request.getRequestDispatcher("admin/categorias.jsp").forward(request, response);
                break;
            case "ingresos":
                String busquedaIngreso = request.getParameter("q");
                String filtroProveedor = request.getParameter("proveedor");
                request.setAttribute("lista", pDao.listarIngresos(busquedaIngreso, filtroProveedor));
                request.setAttribute("q", busquedaIngreso);
                request.setAttribute("proveedor", filtroProveedor);
                request.getRequestDispatcher("admin/ingresos.jsp").forward(request, response);
                break;
            case "listarIngresosAjax":
                // Endpoint usado por ingresos.jsp para filtrar en tiempo real (buscador y
                // selector de proveedor) sin recargar la página. Devuelve los mismos datos
                // que el case "ingresos", pero en JSON en vez de hacer forward a un JSP.
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String busquedaIngresoAjax = request.getParameter("q");
                String filtroProveedorAjax = request.getParameter("proveedor");
                List<Ingreso> listaIngresosAjax = pDao.listarIngresos(busquedaIngresoAjax, filtroProveedorAjax);

                List<Map<String, Object>> ingresosJson = new java.util.ArrayList<>();
                java.text.SimpleDateFormat sdfIngreso = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm");
                for (Ingreso ing : listaIngresosAjax) {
                    Map<String, Object> m = new java.util.HashMap<>();
                    m.put("productoId", ing.getProducto().getId());
                    m.put("productoNombre", ing.getProducto().getNombre());
                    m.put("proveedorId", ing.getProveedor().getId());
                    m.put("proveedorNombre", ing.getProveedor().getNombre());
                    m.put("cantidad", ing.getCantidad());
                    m.put("precioCompra", ing.getPrecioCompra());
                    m.put("total", ing.getTotal());
                    m.put("fecha", ing.getFecha() != null ? sdfIngreso.format(ing.getFecha()) : "");
                    ingresosJson.add(m);
                }
                response.getWriter().write(new Gson().toJson(ingresosJson));
                return;
            case "usuarios":
                String busquedaUsuario = request.getParameter("q");
                request.setAttribute("lista", uDao.listar(busquedaUsuario));
                request.setAttribute("q", busquedaUsuario);
                request.getRequestDispatcher("admin/usuarios.jsp").forward(request, response);
                break;
            case "eliminarProducto":
                String idProd = request.getParameter("id");
                pDao.eliminar(idProd);
                response.sendRedirect("admin?accion=productos");
                break;
            case "eliminarUsuario":
                String idUserDel = request.getParameter("id");
                if (!sesionU.getId().equals(idUserDel)) {
                    uDao.eliminarPermanente(idUserDel); // Llama al borrado físico
                }
                response.sendRedirect("admin?accion=usuarios");
                break;
            case "cambiarEstadoUsuario":
                String idUser = request.getParameter("id");
                if (!sesionU.getId().equals(idUser)) {
                    String estadoActual = uDao.obtenerEstado(idUser);
                    String nuevoEstado = "ACTIVO".equals(estadoActual) ? "INACTIVO" : "ACTIVO";
                    uDao.cambiarEstado(idUser, nuevoEstado);
                }
                response.sendRedirect("admin?accion=usuarios");
                break;
            case "eliminarCategoria":
                String idCatDel = request.getParameter("id");
                pDao.eliminarCategoria(idCatDel);
                response.sendRedirect("admin?accion=categorias");
                break;
            case "cambiarEstadoProveedor":
                String idProvEst = request.getParameter("id");
                String estadoActualProv = pDao.obtenerEstadoProveedor(idProvEst);
                String nuevoEstadoProv = "ACTIVO".equals(estadoActualProv) ? "INACTIVO" : "ACTIVO";
                pDao.cambiarEstadoProveedor(idProvEst, nuevoEstadoProv);
                response.sendRedirect("admin?accion=proveedores");
                break;
            case "eliminarProveedor":
                String idProvDel = request.getParameter("id");
                boolean eliminado = pDao.eliminarProveedor(idProvDel);
                String res = eliminado ? "del_ok" : "del_error";
                // Usamos un parámetro en la URL para mostrar una notificación
                response.sendRedirect("admin?accion=proveedores&res=" + res);
                break;
            case "comentarios":
                String busquedaComentario = request.getParameter("q");
                String filtroEstado = request.getParameter("estado");
                request.setAttribute("lista", cDao.listarTodos(busquedaComentario, filtroEstado));
                request.setAttribute("q", busquedaComentario);
                request.setAttribute("estado", filtroEstado);
                request.getRequestDispatcher("admin/comentarios.jsp").forward(request, response);
                break;
            case "cambiarEstadoComentario":
                String idComentario = request.getParameter("id");
                String estadoActualCom = request.getParameter("estadoActual");
                if (idComentario != null && estadoActualCom != null) {
                    String nuevoEstadoCom = "ACTIVO".equals(estadoActualCom) ? "INACTIVO" : "ACTIVO";
                    cDao.cambiarEstado(idComentario, nuevoEstadoCom);
                }
                response.sendRedirect("admin?accion=comentarios");
                break;
            case "eliminarComentario":
                String idComentarioDel = request.getParameter("id");
                cDao.eliminar(idComentarioDel);
                response.sendRedirect("admin?accion=comentarios");
                break;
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