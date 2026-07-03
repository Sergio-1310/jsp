package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class FavoritoDAO {
    Conexion cn = new Conexion();

    // Revisa si el producto ya está en favoritos del usuario.
    
    public boolean existe(String idUsuario, String idProducto) {
        String sql = "SELECT id FROM favoritos WHERE id_usuario = ? AND id_producto = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ps.setString(2, idProducto);
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    
    //Devuelve el id de la fila de favoritos (para poder eliminarla),
     //o null si no existe.
     
    private String obtenerId(Connection con, String idUsuario, String idProducto) throws SQLException {
        String sql = "SELECT id FROM favoritos WHERE id_usuario = ? AND id_producto = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ps.setString(2, idProducto);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getString("id");
        }
        return null;
    }

    public boolean agregar(String idUsuario, String idProducto) {
        if (existe(idUsuario, idProducto))
            return true; // ya estaba, no lo duplicamos

        String sql = "INSERT INTO favoritos (id, id_usuario, id_producto) VALUES (?, ?, ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            String newId = UUID.randomUUID().toString().substring(0, 8).toUpperCase();
            ps.setString(1, newId);
            ps.setString(2, idUsuario);
            ps.setString(3, idProducto);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean eliminar(String idUsuario, String idProducto) {
        String sql = "DELETE FROM favoritos WHERE id_usuario = ? AND id_producto = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ps.setString(2, idProducto);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    //Alterna el estado de favorito (para el corazón toggle).
     
    public boolean toggle(String idUsuario, String idProducto) {
        if (existe(idUsuario, idProducto)) {
            eliminar(idUsuario, idProducto);
            return false;
        } else {
            agregar(idUsuario, idProducto);
            return true;
        }
    }

    public List<Favorito> listar(String idUsuario) {
        List<Favorito> lista = new ArrayList<>();
        String sql = "SELECT f.id, f.id_producto, p.nombre, p.descripcion, p.precio, p.stock, "
                + "(SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen "
                + "FROM favoritos f "
                + "JOIN productos p ON f.id_producto = p.id "
                + "WHERE f.id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Favorito f = new Favorito();
                f.setId(rs.getString("id"));
                f.setIdUsuario(idUsuario);
                f.setIdProducto(rs.getString("id_producto"));
                f.setNombreProducto(rs.getString("nombre"));
                f.setDescripcionProducto(rs.getString("descripcion"));
                f.setPrecioProducto(rs.getDouble("precio"));
                f.setStockProducto(rs.getInt("stock"));
                f.setImagenProducto(rs.getString("imagen"));
                lista.add(f);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }


    public int contar(String idUsuario) {
        String sql = "SELECT COUNT(*) FROM favoritos WHERE id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Devuelve solo los IDs de producto favoritos 
    public List<String> listarIdsProductos(String idUsuario) {
        List<String> ids = new ArrayList<>();
        String sql = "SELECT id_producto FROM favoritos WHERE id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next())
                ids.add(rs.getString("id_producto"));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ids;
    }
}