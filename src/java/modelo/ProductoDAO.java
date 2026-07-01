package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class ProductoDAO {

    Conexion cn = new Conexion();

    public List<Producto> listar(String busqueda) {
        List<Producto> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p");

        if (busqueda != null && !busqueda.trim().isEmpty()) {
            sql.append(" WHERE p.nombre ILIKE ?");
        }
        sql.append(" ORDER BY p.id DESC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {

            if (busqueda != null && !busqueda.trim().isEmpty()) {
                ps.setString(1, "%" + busqueda + "%");
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs != null && rs.next()) {
                    Producto p = new Producto(
                            rs.getString("id"),
                            rs.getString("nombre"),
                            rs.getString("descripcion"),
                            rs.getDouble("precio"),
                            rs.getInt("stock"));
                    p.setImagen(rs.getString("imagen"));
                    lista.add(p);
                }
            }
        } catch (Exception e) {
            System.out.println("Error listar productos: " + e);
        }
        return lista;
    }

    public List<Producto> listarPaginado(int offset, int limit) {
        List<Producto> lista = new ArrayList<>();
        String sql = "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p ORDER BY p.id ASC LIMIT ? OFFSET ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Producto p = new Producto(
                            rs.getString("id"),
                            rs.getString("nombre"),
                            rs.getString("descripcion"),
                            rs.getDouble("precio"),
                            rs.getInt("stock"));
                    p.setImagen(rs.getString("imagen"));
                    lista.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarTotal() {
        String sql = "SELECT COUNT(*) FROM productos";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<Producto> listarTendencia() {
        List<Producto> lista = new ArrayList<>();
        // Se une con pedidos_detalle para contar la cantidad total vendida por producto
        String sql = "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p "
                +
                "LEFT JOIN (SELECT id_producto, SUM(cantidad) as total FROM pedidos_detalle GROUP BY id_producto) t " +
                "ON p.id = t.id_producto " +
                "ORDER BY COALESCE(t.total, 0) DESC, p.id DESC LIMIT 7";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Producto p = new Producto(
                        rs.getString("id"),
                        rs.getString("nombre"),
                        rs.getString("descripcion"),
                        rs.getDouble("precio"),
                        rs.getInt("stock"));
                p.setImagen(rs.getString("imagen"));
                lista.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Producto> listarUltimos() {
        List<Producto> lista = new ArrayList<>();
        // Asumimos que el ID o el orden de inserción determina lo más reciente (a falta
        // de columna fecha)
        String sql = "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p ORDER BY id DESC LIMIT 7";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Producto p = new Producto(
                        rs.getString("id"),
                        rs.getString("nombre"),
                        rs.getString("descripcion"),
                        rs.getDouble("precio"),
                        rs.getInt("stock"));
                p.setImagen(rs.getString("imagen"));
                lista.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Categoria> listarCategorias(String busqueda) {
        List<Categoria> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM categorias");

        if (busqueda != null && !busqueda.trim().isEmpty()) {
            sql.append(" WHERE nombre ILIKE ?");
        }
        sql.append(" ORDER BY nombre ASC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            if (busqueda != null && !busqueda.trim().isEmpty()) {
                ps.setString(1, "%" + busqueda + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Categoria c = new Categoria();
                    c.setId(rs.getString("id"));
                    c.setNombre(rs.getString("nombre"));
                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Producto> listarPorCategoria(String idCat) {
        List<Producto> lista = new ArrayList<>();
        String sql = "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p WHERE id_categoria = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idCat);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Producto p = new Producto(
                            rs.getString("id"),
                            rs.getString("nombre"),
                            rs.getString("descripcion"),
                            rs.getDouble("precio"),
                            rs.getInt("stock"));
                    p.setImagen(rs.getString("imagen"));
                    lista.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public String obtenerNombreCategoria(String id) {
        String sql = "SELECT nombre FROM categorias WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return rs.getString("nombre");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "Categoría";
    }

    public String obtenerNombreProveedor(String idProducto) {
        String sql = "SELECT pr.nombre FROM proveedores pr " +
                "INNER JOIN ingresos i ON i.id_proveedor = pr.id " +
                "INNER JOIN ingresos_productos ip ON ip.id_ingreso = i.id " +
                "WHERE ip.id_producto = ? ORDER BY i.fecha DESC LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("nombre");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Producto buscarPorId(String id) {
        String sql = "SELECT p.*, cat.nombre as categoria_nombre, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p "
                +
                "LEFT JOIN categorias cat ON p.id_categoria = cat.id WHERE p.id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Producto p = new Producto(
                            rs.getString("id"),
                            rs.getString("nombre"),
                            rs.getString("descripcion"),
                            rs.getDouble("precio"),
                            rs.getInt("stock"));
                    Categoria cat = new Categoria();
                    cat.setId(rs.getString("id_categoria"));
                    cat.setNombre(rs.getString("categoria_nombre"));
                    p.setCategoria(cat);
                    p.setImagen(rs.getString("imagen"));
                    return p;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Proveedor> listarProveedores(String busqueda) {
        List<Proveedor> lista = new ArrayList<>();
        StringBuilder sql;
        boolean conBusqueda = busqueda != null && !busqueda.trim().isEmpty() && !"_ALL_".equals(busqueda);

        // Para la gestión completa, necesitamos una versión que liste todos
        if ("_ALL_".equals(busqueda)) {
            sql = new StringBuilder("SELECT * FROM proveedores ORDER BY nombre ASC");
        } else if (conBusqueda) {
            sql = new StringBuilder(
                    "SELECT * FROM proveedores WHERE estado = 'ACTIVO' AND nombre ILIKE ? ORDER BY nombre ASC");
        } else {
            sql = new StringBuilder("SELECT * FROM proveedores WHERE estado = 'ACTIVO' ORDER BY nombre ASC");
        }

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            if (conBusqueda) {
                ps.setString(1, "%" + busqueda + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Proveedor prov = new Proveedor();
                    prov.setId(rs.getString("id"));
                    prov.setNombre(rs.getString("nombre"));
                    prov.setContacto(rs.getString("contacto"));
                    prov.setTelefono(rs.getString("telefono"));
                    prov.setEmail(rs.getString("email"));
                    prov.setEstado(rs.getString("estado"));
                    lista.add(prov);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public Proveedor buscarProveedorPorId(String id) {
        String sql = "SELECT * FROM proveedores WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Proveedor prov = new Proveedor();
                    prov.setId(rs.getString("id"));
                    prov.setNombre(rs.getString("nombre"));
                    prov.setContacto(rs.getString("contacto"));
                    prov.setTelefono(rs.getString("telefono"));
                    prov.setEmail(rs.getString("email"));
                    prov.setEstado(rs.getString("estado"));
                    return prov;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean insertarProveedor(Proveedor p) {
        String sql = "INSERT INTO proveedores (id, nombre, contacto, telefono, email, estado) VALUES (?, ?, ?, ?, ?, 'ACTIVO')";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getId());
            ps.setString(2, p.getNombre());
            ps.setString(3, p.getContacto());
            ps.setString(4, p.getTelefono());
            ps.setString(5, p.getEmail());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarProveedor(Proveedor p) {
        String sql = "UPDATE proveedores SET nombre = ?, contacto = ?, telefono = ?, email = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getContacto());
            ps.setString(3, p.getTelefono());
            ps.setString(4, p.getEmail());
            ps.setString(5, p.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstadoProveedor(String id, String nuevoEstado) {
        String sql = "UPDATE proveedores SET estado = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setString(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean isProveedorAsociado(String idProveedor) {
        String sql = "SELECT 1 FROM ingresos WHERE id_proveedor = ? LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idProveedor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next(); // Si hay un resultado, está asociado
            }
        } catch (Exception e) {
            e.printStackTrace();
            return true; // En caso de duda, no permitir borrar
        }
    }

    public boolean eliminarProveedor(String id) {
        if (isProveedorAsociado(id)) {
            return false; // No se puede eliminar si está asociado
        }
        String sql = "DELETE FROM proveedores WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public String obtenerEstadoProveedor(String id) {
        String sql = "SELECT estado FROM proveedores WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("estado");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public String generarProximoIdProveedor() {
        // Consulta robusta que solo considera IDs con el formato 'P' seguido de números
        // en la tabla de proveedores.
        String sql = "SELECT MAX(CAST(SUBSTRING(id FROM 2) AS INTEGER)) FROM proveedores WHERE id ~ '^P[0-9]+$'";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                int maxNum = rs.getInt(1);
                // Si encuentra un máximo, el siguiente es maxNum + 1.
                return String.format("P%03d", maxNum + 1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "P001"; // ID inicial si la tabla está vacía o no hay IDs con el formato correcto.
    }

    public boolean insertar(Producto p, String idCategoria, String idProveedor, double precioCompra) {
        // Este método ahora está obsoleto y será reemplazado por insertarConIngreso.
        // Se mantiene por si alguna parte antigua del código aún lo llama.
        // La lógica real se moverá a insertarConIngreso.
        return insertarConIngreso(p, idCategoria, idProveedor, precioCompra);
    }

    public boolean insertarConIngreso(Producto p, String idCategoria, String idProveedor, double precioCompra) {
        Connection con = null;
        try {
            con = cn.conectar();
            con.setAutoCommit(false); // Iniciar transacción

            // 1. Insertar el producto
            String sqlProd = "INSERT INTO productos (id, nombre, descripcion, precio, stock, id_categoria) VALUES (?, ?, ?, ?, ?, ?)";
            try (PreparedStatement psProd = con.prepareStatement(sqlProd)) {
                psProd.setString(1, p.getId());
                psProd.setString(2, p.getNombre());
                psProd.setString(3, p.getDescripcion());
                psProd.setDouble(4, p.getPrecio());
                psProd.setInt(5, p.getStock());
                psProd.setString(6, idCategoria);
                psProd.executeUpdate();
            }

            // 2. Crear un nuevo ingreso para el proveedor
            String idIngreso = generarProximoIdTabla(con, "ingresos", "I", 1, 3);
            String sqlIngreso = "INSERT INTO ingresos (id, id_proveedor) VALUES (?, ?)";
            try (PreparedStatement psIngreso = con.prepareStatement(sqlIngreso)) {
                psIngreso.setString(1, idIngreso);
                psIngreso.setString(2, idProveedor);
                psIngreso.executeUpdate();
            }

            // 3. Vincular el producto al ingreso con su stock y precio de compra
            String idIngresoProd = generarProximoIdTabla(con, "ingresos_productos", "IP", 2, 3);
            String sqlIngresoProd = "INSERT INTO ingresos_productos (id, id_ingreso, id_producto, cantidad, precio_compra) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement psIngresoProd = con.prepareStatement(sqlIngresoProd)) {
                psIngresoProd.setString(1, idIngresoProd);
                psIngresoProd.setString(2, idIngreso);
                psIngresoProd.setString(3, p.getId());
                psIngresoProd.setInt(4, p.getStock());
                psIngresoProd.setDouble(5, precioCompra);
                psIngresoProd.executeUpdate();
            }

            con.commit(); // Confirmar transacción si todo fue exitoso
            return true;

        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try {
                    con.rollback(); // Revertir cambios si algo falló
                } catch (java.sql.SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (con != null)
                try {
                    con.close();
                } catch (java.sql.SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    public boolean actualizar(Producto p, String idCategoria) {
        String sql = "UPDATE productos SET nombre=?, descripcion=?, precio=?, stock=?, id_categoria=? WHERE id=?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getDescripcion());
            ps.setDouble(3, p.getPrecio());
            ps.setInt(4, p.getStock());
            ps.setString(5, idCategoria);
            ps.setString(6, p.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean insertarImagen(String idProducto, String nombreImagen) {
        String sql = "INSERT INTO producto_imagenes (id, id_producto, imagen) VALUES (?, ?, ?)";
        String idImg = generarProximoIdTabla(null, "producto_imagenes", "IMG", 3, 3); // null connection, will be
                                                                                      // created
                                                                                      // inside
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idImg);
            ps.setString(2, idProducto);
            ps.setString(3, nombreImagen);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean actualizarOInsertarImagen(String idProducto, String nombreImagen) {
        String sqlCheck = "SELECT id FROM producto_imagenes WHERE id_producto = ?";
        String sqlUpdate = "UPDATE producto_imagenes SET imagen = ? WHERE id_producto = ?";
        String sqlInsert = "INSERT INTO producto_imagenes (id, id_producto, imagen) VALUES (?, ?, ?)";

        try (Connection con = cn.conectar()) {
            // 1. Verificar si ya existe una imagen para este producto
            try (PreparedStatement psCheck = con.prepareStatement(sqlCheck)) {
                psCheck.setString(1, idProducto);
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (rs.next()) {
                        // 2a. Si existe, la actualizamos
                        try (PreparedStatement psUpdate = con.prepareStatement(sqlUpdate)) {
                            psUpdate.setString(1, nombreImagen);
                            psUpdate.setString(2, idProducto);
                            return psUpdate.executeUpdate() > 0;
                        }
                    } else {
                        // 2b. Si no existe, la insertamos
                        String idImg = generarProximoIdTabla(con, "producto_imagenes", "IMG", 3, 3);
                        try (PreparedStatement psInsert = con.prepareStatement(sqlInsert)) {
                            psInsert.setString(1, idImg);
                            psInsert.setString(2, idProducto);
                            psInsert.setString(3, nombreImagen);
                            return psInsert.executeUpdate() > 0;
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean eliminar(String id) {
        Connection con = null;
        boolean exito = false;
        try {
            con = cn.conectar();
            con.setAutoCommit(false); // Iniciar transacción

            // 1. Eliminar de tablas relacionadas que no deben bloquear (ej. imágenes)
            String sqlImagenes = "DELETE FROM producto_imagenes WHERE id_producto = ?";
            try (PreparedStatement ps = con.prepareStatement(sqlImagenes)) {
                ps.setString(1, id);
                ps.executeUpdate();
            }

            // 2. Eliminar el producto principal.
            // NOTA: Esto fallará si el producto está en `ingresos_productos`,
            // `pedidos_detalle`, etc.
            // lo cual es el comportamiento deseado para mantener la integridad de los
            // datos.
            String sqlProducto = "DELETE FROM productos WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sqlProducto)) {
                ps.setString(1, id);
                int rowsAffected = ps.executeUpdate();
                if (rowsAffected > 0) {
                    exito = true;
                }
            }

            con.commit(); // Confirmar transacción
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null)
                try {
                    con.rollback();
                } catch (java.sql.SQLException ex) {
                    ex.printStackTrace();
                }
        } finally {
            if (con != null)
                try {
                    con.close();
                } catch (java.sql.SQLException e) {
                    e.printStackTrace();
                }
        }
        return exito;
    }

    public String generarProximoId() {
        // Consulta mejorada para extraer solo la parte numérica de los IDs que
        // coinciden con el patrón 'P' seguido de dígitos.
        // Luego, encuentra el valor máximo de esos números.
        String sql = "SELECT MAX(CAST(SUBSTRING(id FROM 2) AS INTEGER)) FROM productos WHERE id ~ '^P[0-9]+$'";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                int maxNum = rs.getInt(1);
                // Si maxNum es 0, significa que no encontró IDs con formato numérico. El
                // siguiente será 1.
                // Si encontró un máximo, el siguiente es maxNum + 1.
                return String.format("P%03d", maxNum + 1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "P001"; // ID inicial si la tabla está vacía o no hay IDs con el formato correcto.
    }

    public List<Ingreso> listarIngresos(String busqueda, String idProveedor) {
        List<Ingreso> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT i.id, i.fecha, prov.id as id_proveedor, prov.nombre as nombre_proveedor, " +
                "COALESCE(SUM(ip.cantidad * ip.precio_compra), 0) as total, " +
                "COALESCE(SUM(ip.cantidad), 0) as total_items " +
                "FROM ingresos i " +
                "JOIN proveedores prov ON i.id_proveedor = prov.id " +
                "LEFT JOIN ingresos_productos ip ON i.id = ip.id_ingreso ");

        List<String> conditions = new ArrayList<>();
        if (busqueda != null && !busqueda.trim().isEmpty()) {
            conditions.add("(i.id ILIKE ? OR prov.nombre ILIKE ?)");
        }
        if (idProveedor != null && !idProveedor.trim().isEmpty()) {
            // Se usa TRIM en ambos lados porque la columna id de proveedores puede venir
            // con espacios de relleno (ej. tipo CHAR en la BD), lo que hacía fallar la
            // comparación exacta "prov.id = ?" aunque el id fuera el correcto.
            conditions.add("TRIM(prov.id) = TRIM(?)");
        }

        if (!conditions.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", conditions));
        }

        sql.append("GROUP BY i.id, i.fecha, prov.id, prov.nombre ");
        sql.append("ORDER BY i.fecha DESC, i.id DESC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (busqueda != null && !busqueda.trim().isEmpty()) {
                ps.setString(paramIndex++, "%" + busqueda + "%");
                ps.setString(paramIndex++, "%" + busqueda + "%");
            }
            if (idProveedor != null && !idProveedor.trim().isEmpty()) {
                ps.setString(paramIndex++, idProveedor);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Ingreso ing = new Ingreso();
                    ing.setId(rs.getString("id"));
                    ing.setFecha(rs.getTimestamp("fecha"));
                    ing.setCantidad(rs.getInt("total_items"));
                    ing.setPrecioCompra(0.0);
                    ing.setTotal(rs.getDouble("total"));

                    Proveedor prov = new Proveedor();
                    prov.setId(rs.getString("id_proveedor"));
                    prov.setNombre(rs.getString("nombre_proveedor"));
                    ing.setProveedor(prov);

                    lista.add(ing);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<java.util.Map<String, Object>> listarDetalleIngreso(String idIngreso) {
        List<java.util.Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT ip.id, ip.id_producto, p.nombre as nombre_producto, ip.cantidad, ip.precio_compra " +
                     "FROM ingresos_productos ip " +
                     "JOIN productos p ON ip.id_producto = p.id " +
                     "WHERE ip.id_ingreso = ? " +
                     "ORDER BY ip.id ASC";
        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idIngreso);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    java.util.Map<String, Object> m = new java.util.HashMap<>();
                    m.put("id", rs.getString("id"));
                    m.put("id_producto", rs.getString("id_producto"));
                    m.put("nombre_producto", rs.getString("nombre_producto"));
                    m.put("cantidad", rs.getInt("cantidad"));
                    m.put("precio_compra", rs.getDouble("precio_compra"));
                    m.put("total", rs.getInt("cantidad") * rs.getDouble("precio_compra"));
                    lista.add(m);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean actualizarIngresoMultiproducto(String idIngreso, String idProveedor, List<java.util.Map<String, Object>> productos) {
        Connection con = null;
        try {
            con = cn.conectar();
            con.setAutoCommit(false);

            // 1. Obtener los productos y cantidades anteriores de este ingreso para revertir el stock
            String sqlSelectOld = "SELECT id_producto, cantidad FROM ingresos_productos WHERE id_ingreso = ?";
            List<java.util.Map<String, Object>> productosViejos = new ArrayList<>();
            try (PreparedStatement psSelect = con.prepareStatement(sqlSelectOld)) {
                psSelect.setString(1, idIngreso);
                try (ResultSet rs = psSelect.executeQuery()) {
                    while (rs.next()) {
                        java.util.Map<String, Object> m = new java.util.HashMap<>();
                        m.put("id_producto", rs.getString("id_producto"));
                        m.put("cantidad", rs.getInt("cantidad"));
                        productosViejos.add(m);
                    }
                }
            }

            // 2. Revertir el stock (restar la cantidad vieja de la tabla de productos)
            String sqlRevertStock = "UPDATE productos SET stock = stock - ? WHERE id = ?";
            for (java.util.Map<String, Object> oldP : productosViejos) {
                try (PreparedStatement psRevert = con.prepareStatement(sqlRevertStock)) {
                    psRevert.setInt(1, (Integer) oldP.get("cantidad"));
                    psRevert.setString(2, (String) oldP.get("id_producto"));
                    psRevert.executeUpdate();
                }
            }

            // 3. Eliminar los registros antiguos de ingresos_productos
            String sqlDeleteOld = "DELETE FROM ingresos_productos WHERE id_ingreso = ?";
            try (PreparedStatement psDelete = con.prepareStatement(sqlDeleteOld)) {
                psDelete.setString(1, idIngreso);
                psDelete.executeUpdate();
            }

            // 4. Actualizar el proveedor en la tabla ingresos
            String sqlUpdateIngreso = "UPDATE ingresos SET id_proveedor = ? WHERE id = ?";
            try (PreparedStatement psUpdate = con.prepareStatement(sqlUpdateIngreso)) {
                psUpdate.setString(1, idProveedor);
                psUpdate.setString(2, idIngreso);
                psUpdate.executeUpdate();
            }

            // 5. Insertar los nuevos productos y aplicar el nuevo incremento de stock
            String sqlIngresoProd = "INSERT INTO ingresos_productos (id, id_ingreso, id_producto, cantidad, precio_compra) VALUES (?, ?, ?, ?, ?)";
            String sqlStock = "UPDATE productos SET stock = stock + ? WHERE id = ?";

            for (java.util.Map<String, Object> prodMap : productos) {
                String idProducto = (String) prodMap.get("id_producto");
                int cantidad = (Integer) prodMap.get("cantidad");
                double precioCompra = (Double) prodMap.get("precio_compra");

                String idIngresoProd = generarProximoIdTabla(con, "ingresos_productos", "IP", 2, 3);
                try (PreparedStatement psIngProd = con.prepareStatement(sqlIngresoProd)) {
                    psIngProd.setString(1, idIngresoProd);
                    psIngProd.setString(2, idIngreso);
                    psIngProd.setString(3, idProducto);
                    psIngProd.setInt(4, cantidad);
                    psIngProd.setDouble(5, precioCompra);
                    psIngProd.executeUpdate();
                }

                try (PreparedStatement psStock = con.prepareStatement(sqlStock)) {
                    psStock.setInt(1, cantidad);
                    psStock.setString(2, idProducto);
                    psStock.executeUpdate();
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (con != null) {
                try {
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    public boolean registrarIngresoExistente(String idProducto, String idProveedor, int cantidad, double precioCompra) {
        Connection con = null;
        try {
            con = cn.conectar();
            con.setAutoCommit(false);

            // 1. Crear un nuevo ingreso
            String idIngreso = generarProximoIdTabla(con, "ingresos", "I", 1, 3);
            String sqlIngreso = "INSERT INTO ingresos (id, id_proveedor) VALUES (?, ?)";
            try (PreparedStatement ps = con.prepareStatement(sqlIngreso)) {
                ps.setString(1, idIngreso);
                ps.setString(2, idProveedor);
                ps.executeUpdate();
            }

            // 2. Vincular el producto y actualizar stock
            String idIngresoProd = generarProximoIdTabla(con, "ingresos_productos", "IP", 2, 3);
            String sqlIngresoProd = "INSERT INTO ingresos_productos (id, id_ingreso, id_producto, cantidad, precio_compra) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement ps = con.prepareStatement(sqlIngresoProd)) {
                ps.setString(1, idIngresoProd);
                ps.setString(2, idIngreso);
                ps.setString(3, idProducto);
                ps.setInt(4, cantidad);
                ps.setDouble(5, precioCompra);
                ps.executeUpdate();
            }

            // 3. Actualizar el stock del producto
            String sqlStock = "UPDATE productos SET stock = stock + ? WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sqlStock)) {
                ps.setInt(1, cantidad);
                ps.setString(2, idProducto);
                ps.executeUpdate();
            }

            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null)
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            return false;
        } finally {
            if (con != null)
                try {
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    public String generarProximoIdIngreso() {
        return generarProximoIdTabla(null, "ingresos", "I", 1, 3);
    }

    public boolean registrarIngresoMultiproducto(String idProveedor, List<java.util.Map<String, Object>> productos) {
        Connection con = null;
        try {
            con = cn.conectar();
            con.setAutoCommit(false);

            // 1. Crear un nuevo ingreso
            String idIngreso = generarProximoIdTabla(con, "ingresos", "I", 1, 3);
            String sqlIngreso = "INSERT INTO ingresos (id, id_proveedor) VALUES (?, ?)";
            try (PreparedStatement ps = con.prepareStatement(sqlIngreso)) {
                ps.setString(1, idIngreso);
                ps.setString(2, idProveedor);
                ps.executeUpdate();
            }

            // 2. Vincular los productos y actualizar stock
            String sqlIngresoProd = "INSERT INTO ingresos_productos (id, id_ingreso, id_producto, cantidad, precio_compra) VALUES (?, ?, ?, ?, ?)";
            String sqlStock = "UPDATE productos SET stock = stock + ? WHERE id = ?";

            for (java.util.Map<String, Object> prodMap : productos) {
                String idProducto = (String) prodMap.get("id_producto");
                int cantidad = (Integer) prodMap.get("cantidad");
                double precioCompra = (Double) prodMap.get("precio_compra");

                String idIngresoProd = generarProximoIdTabla(con, "ingresos_productos", "IP", 2, 3);
                try (PreparedStatement psIngProd = con.prepareStatement(sqlIngresoProd)) {
                    psIngProd.setString(1, idIngresoProd);
                    psIngProd.setString(2, idIngreso);
                    psIngProd.setString(3, idProducto);
                    psIngProd.setInt(4, cantidad);
                    psIngProd.setDouble(5, precioCompra);
                    psIngProd.executeUpdate();
                }

                try (PreparedStatement psStock = con.prepareStatement(sqlStock)) {
                    psStock.setInt(1, cantidad);
                    psStock.setString(2, idProducto);
                    psStock.executeUpdate();
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (con != null) {
                try {
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private String generarProximoIdTabla(Connection con, String tabla, String prefijo, int prefijoLength,
            int numeroPadding) {
        // Consulta mejorada: Solo considera los IDs que realmente tienen un formato
        // numérico después del prefijo.
        // El patrón '^[0-9]+$' asegura que solo se procesen los IDs correctos (ej:
        // I001, I002), ignorando los antiguos (ej: I-random-string).
        String sql = String.format(
                "SELECT MAX(CAST(SUBSTRING(id, %d) AS INTEGER)) FROM %s WHERE id LIKE ? AND SUBSTRING(id, %d) ~ '^[0-9]+$'",
                prefijoLength + 1, tabla, prefijoLength + 1);

        boolean conExterna = (con != null);
        Connection conn = null;
        try {
            conn = conExterna ? con : cn.conectar();
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, prefijo + "%");
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int maxNum = rs.getInt(1);
                        // Si maxNum es 0, significa que no encontró IDs con formato numérico. El
                        // siguiente será 1.
                        return String.format(prefijo + "%0" + numeroPadding + "d", maxNum + 1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (!conExterna && conn != null) { // Solo cierra la conexión si este método la creó.
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        // Si la consulta falla o no encuentra IDs con el formato correcto, empezamos
        // desde 1.
        return String.format(prefijo + "%0" + numeroPadding + "d", 1);
    }

    // --- MÉTODOS CRUD PARA CATEGORÍAS ---

    public Categoria buscarCategoriaPorId(String id) {
        String sql = "SELECT * FROM categorias WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Categoria c = new Categoria();
                    c.setId(rs.getString("id"));
                    c.setNombre(rs.getString("nombre"));
                    return c;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean insertarCategoria(Categoria c) {
        String sql = "INSERT INTO categorias (id, nombre) VALUES (?, ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getId());
            ps.setString(2, c.getNombre());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarCategoria(Categoria c) {
        String sql = "UPDATE categorias SET nombre = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminarCategoria(String id) {
        // NOTA: Esto puede fallar si hay productos usando esta categoría,
        // lo cual es bueno para la integridad de datos.
        String sql = "DELETE FROM categorias WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public String generarProximoIdCategoria() {
        String sql = "SELECT id FROM categorias ORDER BY id DESC LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String ultimoId = rs.getString("id");
                if (ultimoId != null && ultimoId.matches("CAT\\d+")) {
                    int numero = Integer.parseInt(ultimoId.substring(3)); // "CAT" tiene 3 caracteres
                    return String.format("CAT%03d", numero + 1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "CAT001";
    }
}