package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComentarioDAO {
    Conexion cn = new Conexion();

    public List<Comentario> listarPorProducto(String idProducto) {
        List<Comentario> lista = new ArrayList<>();
        String sql = "SELECT c.id, u.nombre, u.apellido, c.asunto, c.descripcion, c.fecha " +
                "FROM comentarios c " +
                "JOIN usuarios u ON c.id_usuario = u.id " +
                "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                "WHERE pd.id_producto = ? AND c.estado = 'ACTIVO' " +
                "ORDER BY c.fecha DESC";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comentario com = new Comentario();
                    com.setId(rs.getString("id"));
                    com.setUsuarioNombre(rs.getString("nombre"));
                    com.setUsuarioApellido(rs.getString("apellido"));
                    com.setAsunto(rs.getString("asunto"));
                    com.setDescripcion(rs.getString("descripcion"));
                    com.setFecha(rs.getTimestamp("fecha"));
                    lista.add(com);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Comentario> listarPorUsuario(String idUsuario) {
        List<Comentario> lista = new ArrayList<>();
        String sql = "SELECT c.*, p.nombre as producto_nombre, " +
                "(SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen " +
                "FROM comentarios c " +
                "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                "JOIN productos p ON pd.id_producto = p.id " +
                "WHERE c.id_usuario = ? " +
                "ORDER BY c.fecha DESC";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comentario com = new Comentario();
                    com.setId(rs.getString("id"));
                    com.setAsunto(rs.getString("asunto"));
                    com.setDescripcion(rs.getString("descripcion"));
                    com.setFecha(rs.getTimestamp("fecha"));
                    com.setEstado(rs.getString("estado"));
                    com.setProducto_nombre(rs.getString("producto_nombre"));
                    com.setImagen(rs.getString("imagen"));
                    lista.add(com);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}
