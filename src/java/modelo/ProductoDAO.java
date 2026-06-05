package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ProductoDAO {

    Conexion cn = new Conexion();

    public List<Producto> listar() {
        List<Producto> lista = new ArrayList<>();
        String sql = "SELECT p.*, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen FROM productos p";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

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

    public List<Categoria> listarCategorias() {
        List<Categoria> lista = new ArrayList<>();
        String sql = "SELECT * FROM categorias ORDER BY nombre ASC";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Categoria c = new Categoria();
                c.setId(rs.getString("id"));
                c.setNombre(rs.getString("nombre"));
                lista.add(c);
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

    public List<Proveedor> listarProveedores() {
        List<Proveedor> lista = new ArrayList<>();
        String sql = "SELECT * FROM proveedores ORDER BY nombre ASC";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Proveedor prov = new Proveedor();
                prov.setId(rs.getString("id"));
                prov.setNombre(rs.getString("nombre"));
                prov.setContacto(rs.getString("contacto"));
                prov.setTelefono(rs.getString("telefono"));
                prov.setEmail(rs.getString("email"));
                lista.add(prov);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean insertarProveedor(Proveedor p) {
        String sql = "INSERT INTO proveedores (id, nombre, contacto, telefono, email) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getId());
            ps.setString(2, p.getNombre());
            ps.setString(3, p.getContacto());
            ps.setString(4, p.getTelefono());
            ps.setString(5, p.getEmail());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean actualizarProveedor(Proveedor p) {
        String sql = "UPDATE proveedores SET nombre=?, contacto=?, telefono=?, email=? WHERE id=?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getContacto());
            ps.setString(3, p.getTelefono());
            ps.setString(4, p.getEmail());
            ps.setString(5, p.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean eliminarProveedor(String id) {
        String sql = "DELETE FROM proveedores WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public int contarProveedores() {
        String sql = "SELECT COUNT(*) total FROM proveedores";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public String generarProximoIdProveedor() {
        return String.format("P%03d", contarProveedores() + 1);
    }

    public boolean insertar(Producto p, String idCategoria) {
        String sql = "INSERT INTO productos (id, nombre, descripcion, precio, stock, id_categoria) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getId());
            ps.setString(2, p.getNombre());
            ps.setString(3, p.getDescripcion());
            ps.setDouble(4, p.getPrecio());
            ps.setInt(5, p.getStock());
            ps.setString(6, idCategoria);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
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
        String idImg = java.util.UUID.randomUUID().toString(); // Generar ID único para la imagen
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

    public boolean registrarIngresoInicial(String idProducto, String idProveedor, int stock, double precio) {
        String sqlIngreso = "INSERT INTO ingresos (id, id_proveedor, fecha) VALUES (?, ?, NOW())";
        String sqlDetalle = "INSERT INTO ingresos_productos (id, id_ingreso, id_producto, cantidad, precio_compra) VALUES (?, ?, ?, ?, ?)";

        String idIngreso = "ING" + java.util.UUID.randomUUID().toString().substring(0, 5).toUpperCase();
        String idDetalle = "IP" + java.util.UUID.randomUUID().toString().substring(0, 5).toUpperCase();

        try (Connection con = cn.conectar()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(sqlIngreso)) {
                ps1.setString(1, idIngreso);
                ps1.setString(2, idProveedor);
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = con.prepareStatement(sqlDetalle)) {
                ps2.setString(1, idDetalle);
                ps2.setString(2, idIngreso);
                ps2.setString(3, idProducto);
                ps2.setInt(4, stock);
                ps2.setDouble(5, precio * 0.7); // Supongamos precio compra es 70% del venta
                ps2.executeUpdate();
            }
            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean eliminar(String id) {
        // Nota: En un sistema real, podrías preferir un "borrado lógico" (cambiar
        // estado a inactivo)
        // para no romper la integridad referencial de pedidos antiguos.
        String sql = "DELETE FROM productos WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public String generarProximoId() {
        String sql = "SELECT COUNT(*) total FROM productos";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return String.format("P%03d", rs.getInt("total") + 1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "P001";
    }
}
