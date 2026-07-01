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

    public List<Comentario> listar(String busqueda, String estado) {
        List<Comentario> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT c.id, c.asunto, c.descripcion, c.fecha, c.estado, u.nombre as usuario_nombre, u.apellido as usuario_apellido, p.nombre as producto_nombre ");
        sql.append("FROM comentarios c ");
        sql.append("JOIN usuarios u ON c.id_usuario = u.id ");
        sql.append("JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id ");
        sql.append("JOIN productos p ON pd.id_producto = p.id ");

        boolean hasFiltro = estado != null && !estado.trim().isEmpty();
        boolean hasBusqueda = busqueda != null && !busqueda.trim().isEmpty();

        if (hasFiltro || hasBusqueda) {
            sql.append("WHERE ");
        }

        if (hasFiltro) {
            sql.append("c.estado = ?");
        }

        if (hasBusqueda) {
            if (hasFiltro) {
                sql.append(" AND (");
            }
            sql.append("c.asunto ILIKE ? OR c.descripcion ILIKE ? OR u.nombre ILIKE ? OR u.apellido ILIKE ? OR p.nombre ILIKE ?");
            if (hasFiltro) {
                sql.append(")");
            }
        }

        sql.append(" ORDER BY c.fecha DESC");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (hasFiltro) {
                ps.setString(index++, estado);
            }
            if (hasBusqueda) {
                String criterio = "%" + busqueda.trim() + "%";
                ps.setString(index++, criterio);
                ps.setString(index++, criterio);
                ps.setString(index++, criterio);
                ps.setString(index++, criterio);
                ps.setString(index++, criterio);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comentario com = new Comentario();
                    com.setId(rs.getString("id"));
                    com.setAsunto(rs.getString("asunto"));
                    com.setDescripcion(rs.getString("descripcion"));
                    com.setFecha(rs.getTimestamp("fecha"));
                    com.setEstado(rs.getString("estado"));
                    com.setUsuarioNombre(rs.getString("usuario_nombre"));
                    com.setUsuarioApellido(rs.getString("usuario_apellido"));
                    com.setProducto_nombre(rs.getString("producto_nombre"));
                    lista.add(com);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean actualizarEstado(String id, String estado) {
        String sql = "UPDATE comentarios SET estado = ? WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estado);
            ps.setString(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminar(String id) {
        String sql = "DELETE FROM comentarios WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
