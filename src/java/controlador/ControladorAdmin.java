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
import java.text.SimpleDateFormat;
import modelo.Producto;
import modelo.Ingreso;
import modelo.Categoria;
import modelo.Proveedor;
import modelo.ProductoDAO;
import modelo.Usuario;
import modelo.UsuarioDAO;
import modelo.MetodoPago;
import modelo.MetodoPagoDAO;
import modelo.Comentario;
import modelo.ComentarioDAO;
import modelo.Envio;
import modelo.EnvioDAO;
import modelo.ReporteDAO;
import modelo.PdfGenerator;

@WebServlet("/admin")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5) // Máximo 5MB
public class ControladorAdmin extends HttpServlet {
    ProductoDAO pDao = new ProductoDAO();
    UsuarioDAO uDao = new UsuarioDAO();
    MetodoPagoDAO mDao = new MetodoPagoDAO();
    ComentarioDAO cDao = new ComentarioDAO();
    EnvioDAO eDao = new EnvioDAO();
    ReporteDAO reporteDao = new ReporteDAO();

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
                request.setAttribute("totalPedidos", reporteDao.contarPedidos());
                request.setAttribute("pedidosPendientes", reporteDao.contarPedidosPendientes());
                request.setAttribute("ventasMes", reporteDao.ventasMesActual());
                List<Map<String, Object>> ultimosIngresosInventario = reporteDao.ingresosInventario(null, null, null);
                if (ultimosIngresosInventario.size() > 5) {
                    ultimosIngresosInventario = ultimosIngresosInventario.subList(0, 5);
                }
                request.setAttribute("ultimosIngresosInventario", ultimosIngresosInventario);
                List<Map<String, Object>> ventasUltimos7Dias = reporteDao.ventasUltimos7Dias();
                double maxVentas7Dias = 1.0;
                for (Map<String, Object> row : ventasUltimos7Dias) {
                    Number ventas = (Number) row.get("ventas");
                    if (ventas != null) {
                        maxVentas7Dias = Math.max(maxVentas7Dias, ventas.doubleValue());
                    }
                }
                request.setAttribute("ventasUltimos7Dias", ventasUltimos7Dias);
                request.setAttribute("maxVentas7Dias", maxVentas7Dias);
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
                ingresoData.put("proximoIdIngreso", pDao.generarProximoIdIngreso());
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
            case "obtenerMetodoPagoJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idMetodoJson = request.getParameter("id");
                MetodoPago metodoJson = mDao.obtenerPorId(idMetodoJson);
                response.getWriter().write(new Gson().toJson(metodoJson));
                return;
            case "obtenerEnvioJson":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idEnvioJson = request.getParameter("id");
                Envio envioJson = eDao.obtenerPorId(idEnvioJson);
                response.getWriter().write(new Gson().toJson(envioJson));
                return;
            case "guardarMetodoPagoAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> metodoJsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String nombre = request.getParameter("nombre");
                    String modo = request.getParameter("modo");

                    MetodoPago mp = new MetodoPago();
                    mp.setNombre(nombre);
                    boolean exito;
                    if ("edit".equals(modo)) {
                        mp.setId(id);
                        exito = mDao.actualizar(mp);
                        metodoJsonResponse.put("message", "Método de pago actualizado con éxito.");
                    } else {
                        exito = mDao.insertar(mp);
                        metodoJsonResponse.put("message", "Método de pago registrado con éxito.");
                    }

                    metodoJsonResponse.put("status", exito ? "ok" : "error");
                    if (!exito) {
                        metodoJsonResponse.put("message", "No se pudo guardar el método de pago.");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    metodoJsonResponse.put("status", "error");
                    metodoJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(metodoJsonResponse));
                return;
            case "guardarEnvioAjax":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> envioJsonResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String estado = request.getParameter("estado");
                    boolean exito = eDao.actualizarEstado(id, estado);
                    envioJsonResponse.put("status", exito ? "ok" : "error");
                    envioJsonResponse.put("message", exito ? "Estado de envío actualizado." : "No se pudo actualizar el estado del envío.");
                } catch (Exception e) {
                    e.printStackTrace();
                    envioJsonResponse.put("status", "error");
                    envioJsonResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(envioJsonResponse));
                return;
            case "cambiarEstadoComentario":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> cambiarComentarioResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    String estado = request.getParameter("estado");
                    boolean exito = cDao.cambiarEstado(id, estado);
                    cambiarComentarioResponse.put("status", exito ? "ok" : "error");
                    cambiarComentarioResponse.put("message", exito ? "Estado del comentario actualizado." : "No se pudo actualizar el estado del comentario.");
                } catch (Exception e) {
                    e.printStackTrace();
                    cambiarComentarioResponse.put("status", "error");
                    cambiarComentarioResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(cambiarComentarioResponse));
                return;
            case "eliminarComentario":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                Map<String, Object> eliminarComentarioResponse = new java.util.HashMap<>();
                try {
                    String id = request.getParameter("id");
                    boolean exito = cDao.eliminar(id);
                    eliminarComentarioResponse.put("status", exito ? "ok" : "error");
                    eliminarComentarioResponse.put("message", exito ? "Comentario eliminado." : "No se pudo eliminar el comentario.");
                } catch (Exception e) {
                    e.printStackTrace();
                    eliminarComentarioResponse.put("status", "error");
                    eliminarComentarioResponse.put("message", "Error en el servidor: " + e.getMessage());
                }
                response.getWriter().write(new Gson().toJson(eliminarComentarioResponse));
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
                    String idProveedor = request.getParameter("id_proveedor");
                    String[] idProductos = request.getParameterValues("id_producto[]");
                    String[] cantidadesStr = request.getParameterValues("cantidad[]");
                    String[] costosLoteStr = request.getParameterValues("costo_lote[]");
                    String modo = request.getParameter("modo");
                    String idIngreso = request.getParameter("id_ingreso");

                    if (idProveedor == null || idProveedor.trim().isEmpty() ||
                        idProductos == null || idProductos.length == 0 ||
                        cantidadesStr == null || cantidadesStr.length != idProductos.length ||
                        costosLoteStr == null || costosLoteStr.length != idProductos.length) {
                        
                        ingresoJsonResponse.put("status", "error");
                        ingresoJsonResponse.put("message", "Datos inválidos. Verifica que todos los campos estén llenos.");
                    } else {
                        List<Map<String, Object>> productos = new java.util.ArrayList<>();
                        boolean datosValidos = true;
                        
                        for (int i = 0; i < idProductos.length; i++) {
                            String idProd = idProductos[i];
                            int cant = Integer.parseInt(cantidadesStr[i]);
                            double costoLote = Double.parseDouble(costosLoteStr[i]);
                            
                            if (idProd == null || idProd.trim().isEmpty() || cant <= 0 || costoLote < 0) {
                                datosValidos = false;
                                break;
                            }
                            
                            double precioCompra = costoLote / cant; // Costo unitario
                            
                            Map<String, Object> prodMap = new java.util.HashMap<>();
                            prodMap.put("id_producto", idProd);
                            prodMap.put("cantidad", cant);
                            prodMap.put("precio_compra", precioCompra);
                            productos.add(prodMap);
                        }
                        
                        if (!datosValidos) {
                            ingresoJsonResponse.put("status", "error");
                            ingresoJsonResponse.put("message", "Cantidad o costo de lote no válidos.");
                        } else {
                            boolean exito;
                            if ("edit".equals(modo)) {
                                exito = pDao.actualizarIngresoMultiproducto(idIngreso, idProveedor, productos);
                            } else {
                                exito = pDao.registrarIngresoMultiproducto(idProveedor, productos);
                            }
                            
                            if (exito) {
                                ingresoJsonResponse.put("status", "ok");
                                ingresoJsonResponse.put("message", "edit".equals(modo) ? 
                                        "Compra actualizada e inventario ajustado con éxito." : 
                                        "Compra procesada e incremento de stock exitoso.");
                            } else {
                                ingresoJsonResponse.put("status", "error");
                                ingresoJsonResponse.put("message", "No se pudo registrar la compra en la base de datos.");
                            }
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
            case "metodos":
                request.setAttribute("metodos", mDao.listar());
                request.getRequestDispatcher("admin/metodos-pago.jsp").forward(request, response);
                break;
            case "envios":
                String busquedaEnvio = request.getParameter("q");
                String filtroEstadoEnvio = request.getParameter("estado");
                request.setAttribute("envios", eDao.listar(busquedaEnvio, filtroEstadoEnvio));
                request.setAttribute("q", busquedaEnvio);
                request.setAttribute("estado", filtroEstadoEnvio);
                request.getRequestDispatcher("admin/envios.jsp").forward(request, response);
                break;
            case "comentarios":
                String busquedaComentario = request.getParameter("q");
                String filtroComentarioEstado = request.getParameter("estado");
                // La vista admin/comentarios.jsp usa el atributo: "lista"
                request.setAttribute("lista", cDao.listarTodos(busquedaComentario, filtroComentarioEstado));
                request.setAttribute("q", busquedaComentario);
                request.setAttribute("estado", filtroComentarioEstado);
                request.getRequestDispatcher("admin/comentarios.jsp").forward(request, response);
                break;
            case "reportes":
            case "exportReportPdf":
                String fechaInicio = request.getParameter("fecha_inicio");
                String fechaFin = request.getParameter("fecha_fin");
                String periodo = request.getParameter("periodo");
                if (periodo == null || periodo.isEmpty()) {
                    periodo = "mes";
                }
                String idCategoriaReporte = request.getParameter("categoria");
                String idProveedorReporte = request.getParameter("proveedor");
                String estadoPedidoReporte = request.getParameter("estado_pedido");
                String limiteStockParam = request.getParameter("limite_stock");
                int limiteStock = 10;
                if (limiteStockParam != null && !limiteStockParam.trim().isEmpty()) {
                    try {
                        limiteStock = Integer.parseInt(limiteStockParam);
                    } catch (NumberFormatException e) {
                        limiteStock = 10;
                    }
                }

                List<Map<String, Object>> ventasReporte = reporteDao.ventasPorPeriodo(fechaInicio, fechaFin, periodo, estadoPedidoReporte);
                List<Map<String, Object>> topProductos = reporteDao.productosMasVendidos(fechaInicio, fechaFin, idCategoriaReporte);
                List<Map<String, Object>> productosBajoStock = reporteDao.productosBajoStock(limiteStock, idCategoriaReporte, idProveedorReporte);
                List<Map<String, Object>> stockActual = reporteDao.stockActual(idCategoriaReporte, idProveedorReporte);
                List<Map<String, Object>> ingresosInventario = reporteDao.ingresosInventario(fechaInicio, fechaFin, idProveedorReporte);

                if ("exportReportPdf".equals(accion)) {
                    response.setContentType("application/pdf");
                    response.setHeader("Content-Disposition", "attachment; filename=reportes.pdf");
                    try {
                        List<String> lines = new java.util.ArrayList<>();
                        lines.add("Reporte de Ventas e Inventario");
                        lines.add("Periodo: " + (fechaInicio != null && !fechaInicio.isEmpty() ? fechaInicio : "Todos") + " - " + (fechaFin != null && !fechaFin.isEmpty() ? fechaFin : "Todos"));
                        lines.add("Periodo de agrupación: " + periodo.toUpperCase());
                        lines.add("Categoría: " + (idCategoriaReporte != null && !idCategoriaReporte.isEmpty() ? idCategoriaReporte : "Todas"));
                        lines.add("Proveedor: " + (idProveedorReporte != null && !idProveedorReporte.isEmpty() ? idProveedorReporte : "Todos"));
                        lines.add("Estado de pedido: " + (estadoPedidoReporte != null && !estadoPedidoReporte.isEmpty() ? estadoPedidoReporte : "Todos"));
                        lines.add("Límite de stock bajo: " + limiteStock);
                        lines.add("");
                        lines.add("Ventas por periodo:");
                        lines.add("FECHA | VENTAS | TOTAL");
                        SimpleDateFormat sdfPeriod = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                        for (Map<String, Object> row : ventasReporte) {
                            Object periodoVal = row.get("periodo");
                            String periodoText = periodoVal != null ? sdfPeriod.format(periodoVal) : "";
                            lines.add(periodoText + " | " + row.get("ventas") + " | S/ " + row.get("total"));
                        }
                        lines.add("");
                        lines.add("Productos más vendidos:");
                        lines.add("ID | Nombre | Categoría | Cantidad | Ventas");
                        for (Map<String, Object> row : topProductos) {
                            lines.add(row.get("id") + " | " + row.get("nombre") + " | " + row.get("categoria") + " | " + row.get("cantidad") + " | S/ " + row.get("ventas"));
                        }
                        lines.add("");
                        lines.add("Productos con stock bajo:");
                        lines.add("ID | Nombre | Stock | Categoría | Proveedor");
                        for (Map<String, Object> row : productosBajoStock) {
                            lines.add(row.get("id") + " | " + row.get("nombre") + " | " + row.get("stock") + " | " + row.get("categoria") + " | " + row.get("proveedor"));
                        }
                        lines.add("");
                        lines.add("Stock actual:");
                        lines.add("ID | Nombre | Stock | Categoría | Proveedor");
                        for (Map<String, Object> row : stockActual) {
                            lines.add(row.get("id") + " | " + row.get("nombre") + " | " + row.get("stock") + " | " + row.get("categoria") + " | " + row.get("proveedor"));
                        }
                        lines.add("");
                        lines.add("Ingresos de inventario:");
                        lines.add("ID | Fecha | Proveedor | Total | Cantidad");
                        for (Map<String, Object> row : ingresosInventario) {
                            Object fechaVal = row.get("fecha");
                            String fechaText = fechaVal != null ? sdfPeriod.format(fechaVal) : "";
                            lines.add(row.get("id") + " | " + fechaText + " | " + row.get("proveedor") + " | S/ " + row.get("total") + " | " + row.get("cantidad"));
                        }
                        lines.add("");
                        PdfGenerator.generarPdf(response.getOutputStream(), lines);
                    } catch (Exception e) {
                        e.printStackTrace();
                        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "No se pudo generar el PDF.");
                    }
                    return;
                }

                request.setAttribute("ventasReporte", ventasReporte);
                request.setAttribute("topProductos", topProductos);
                request.setAttribute("productosBajoStock", productosBajoStock);
                request.setAttribute("stockActual", stockActual);
                request.setAttribute("ingresosInventario", ingresosInventario);
                request.setAttribute("categorias", pDao.listarCategorias(null));
                request.setAttribute("proveedores", pDao.listarProveedores("_ALL_"));
                request.setAttribute("fecha_inicio", fechaInicio);
                request.setAttribute("fecha_fin", fechaFin);
                request.setAttribute("periodo", periodo);
                request.setAttribute("categoria", idCategoriaReporte);
                request.setAttribute("proveedor", idProveedorReporte);
                request.setAttribute("estado_pedido", estadoPedidoReporte);
                request.setAttribute("limite_stock", limiteStock);
                request.getRequestDispatcher("admin/reportes.jsp").forward(request, response);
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
                    m.put("id", ing.getId());
                    m.put("proveedorId", ing.getProveedor().getId());
                    m.put("proveedorNombre", ing.getProveedor().getNombre());
                    m.put("cantidad", ing.getCantidad());
                    m.put("total", ing.getTotal());
                    m.put("fecha", ing.getFecha() != null ? sdfIngreso.format(ing.getFecha()) : "");
                    ingresosJson.add(m);
                }
                response.getWriter().write(new Gson().toJson(ingresosJson));
                return;
            case "verDetalleIngreso":
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                String idIng = request.getParameter("id");
                // Obtener cabecera para el proveedor
                List<Ingreso> listaCab = pDao.listarIngresos(idIng, null);
                String idProveedorCab = "";
                if (!listaCab.isEmpty()) {
                    idProveedorCab = listaCab.get(0).getProveedor().getId();
                }
                
                List<Map<String, Object>> detalle = pDao.listarDetalleIngreso(idIng);
                Map<String, Object> resDetalle = new java.util.HashMap<>();
                resDetalle.put("id_ingreso", idIng);
                resDetalle.put("id_proveedor", idProveedorCab);
                resDetalle.put("productos", detalle);
                
                response.getWriter().write(new Gson().toJson(resDetalle));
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