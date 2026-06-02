package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class CarritoDAO {
    Conexion cn = new Conexion();

    public String obtenerOCrearCarrito(String idUsuario) {
        String sqlCheck = "SELECT id FROM carrito WHERE id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sqlCheck)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getString("id");

            String newId = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
            String sqlIns = "INSERT INTO carrito (id, id_usuario) VALUES (?, ?)";
            PreparedStatement ps2 = con.prepareStatement(sqlIns);
            ps2.setString(1, newId);
            ps2.setString(2, idUsuario);
            ps2.executeUpdate();
            return newId;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public void agregarProducto(String idCarrito, String idProducto) {
        String sqlExist = "SELECT id, cantidad FROM carrito_detalle WHERE id_carrito = ? AND id_producto = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sqlExist)) {
            ps.setString(1, idCarrito);
            ps.setString(2, idProducto);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String sqlUpd = "UPDATE carrito_detalle SET cantidad = cantidad + 1 WHERE id = ?";
                PreparedStatement psUpd = con.prepareStatement(sqlUpd);
                psUpd.setString(1, rs.getString("id"));
                psUpd.executeUpdate();
            } else {
                String sqlIns = "INSERT INTO carrito_detalle (id, id_carrito, id_producto, cantidad) VALUES (?, ?, ?, 1)";
                PreparedStatement psIns = con.prepareStatement(sqlIns);
                psIns.setString(1, UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                psIns.setString(2, idCarrito);
                psIns.setString(3, idProducto);
                psIns.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<CarritoItem> listar(String idUsuario) {
        List<CarritoItem> lista = new ArrayList<>();
        String sql = "SELECT cd.id, cd.id_producto, p.nombre, p.precio, cd.cantidad, cd.seleccionado " +
                "FROM carrito_detalle cd " +
                "JOIN carrito c ON cd.id_carrito = c.id " +
                "JOIN productos p ON cd.id_producto = p.id " +
                "WHERE c.id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                CarritoItem item = new CarritoItem();
                item.setId(rs.getString("id"));
                item.setIdProducto(rs.getString("id_producto"));
                item.setNombre(rs.getString("nombre"));
                item.setPrecio(rs.getDouble("precio"));
                item.setCantidad(rs.getInt("cantidad"));
                item.setSeleccionado(rs.getBoolean("seleccionado"));
                lista.add(item);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public void eliminarItem(String idItem) {
        String sql = "DELETE FROM carrito_detalle WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idItem);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void actualizarCantidad(String idItem, int cantidad) {
        String sql = "UPDATE carrito_detalle SET cantidad = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, cantidad);
            ps.setString(2, idItem);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void actualizarSeleccion(String idItem, boolean seleccionado) {
        String sql = "UPDATE carrito_detalle SET seleccionado = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, seleccionado);
            ps.setString(2, idItem);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void actualizarSeleccionTodo(String idUsuario, boolean seleccionado) {
        String sql = "UPDATE carrito_detalle SET seleccionado = ? WHERE id_carrito = (SELECT id FROM carrito WHERE id_usuario = ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, seleccionado);
            ps.setString(2, idUsuario);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void procesarCompra(String idUsuario) {
        // Simplificado: En un entorno real esto movería datos a la tabla 'pedidos'
        String sqlGetCart = "SELECT id FROM carrito WHERE id_usuario = ?";
        try (Connection con = cn.conectar()) {
            PreparedStatement ps = con.prepareStatement(sqlGetCart);
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String idCarrito = rs.getString("id");

                // Actualizar stock de productos
                String sqlStock = "UPDATE productos SET stock = stock - cd.cantidad " +
                        "FROM carrito_detalle cd WHERE productos.id = cd.id_producto AND cd.id_carrito = ?";
                PreparedStatement psStock = con.prepareStatement(sqlStock);
                psStock.setString(1, idCarrito);
                psStock.executeUpdate();

                // Limpiar carrito
                String sqlDel = "DELETE FROM carrito_detalle WHERE id_carrito = ?";
                PreparedStatement psDel = con.prepareStatement(sqlDel);
                psDel.setString(1, idCarrito);
                psDel.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
