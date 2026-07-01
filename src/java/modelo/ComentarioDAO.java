package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComentarioDAO {
    Conexion cn = new Conexion();

    public List<Comentario> listarPorProducto(String idProducto, boolean soloActivos) {
        List<Comentario> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT c.*, u.nombre as nombre_usuario, u.apellido as apellido_usuario FROM comentarios c " +
                        "JOIN usuarios u ON c.id_usuario = u.id " +
                        "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                        "WHERE pd.id_producto = ? ");

        if (soloActivos) {
            sql.append("AND c.estado = 'ACTIVO' ");
        }
        sql.append("ORDER BY c.fecha DESC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            ps.setString(1, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comentario c = new Comentario();
                    c.setId(rs.getString("id"));
                    c.setIdPedidoDetalle(rs.getString("id_pedido_detalle"));
                    c.setAsunto(rs.getString("asunto"));
                    c.setDescripcion(rs.getString("descripcion"));
                    c.setFecha(rs.getTimestamp("fecha"));
                    c.setEstado(rs.getString("estado"));

                    Usuario u = new Usuario();
                    u.setId(rs.getString("id_usuario"));
                    u.setNombre(rs.getString("nombre_usuario"));
                    u.setApellido(rs.getString("apellido_usuario"));
                    c.setUsuario(u);

                    lista.add(c);
                }
            }
        } catch (Exception e) {
            System.err.println("[ComentarioDAO.listarPorProducto] Error");
            e.printStackTrace();
        }
        return lista;
    }

    public List<Comentario> listarTodos(String busqueda, String estado) {
        List<Comentario> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT c.id, c.id_pedido_detalle, c.id_usuario, c.asunto, c.descripcion, c.estado, c.fecha, "
                        + "u.nombre as nombre_usuario, u.apellido as apellido_usuario, "
                        + "p.nombre as nombre_producto FROM comentarios c "
                        +
                        "JOIN usuarios u ON c.id_usuario = u.id " +
                        "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                        "JOIN productos p ON pd.id_producto = p.id ");

        List<String> conditions = new ArrayList<>();
        if (busqueda != null && !busqueda.trim().isEmpty()) {
            conditions.add("(c.asunto ILIKE ? OR c.descripcion ILIKE ? OR u.nombre ILIKE ? OR p.nombre ILIKE ?)");
        }
        if (estado != null && !estado.trim().isEmpty()) {
            conditions.add("c.estado = ?");
        }

        if (!conditions.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", conditions));
        }
        sql.append(" ORDER BY c.fecha DESC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            if (busqueda != null && !busqueda.trim().isEmpty()) {
                String busquedaLike = "%" + busqueda + "%";
                ps.setString(paramIndex++, busquedaLike);
                ps.setString(paramIndex++, busquedaLike);
                ps.setString(paramIndex++, busquedaLike);
                ps.setString(paramIndex++, busquedaLike);
            }
            if (estado != null && !estado.trim().isEmpty()) {
                ps.setString(paramIndex++, estado);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comentario c = new Comentario();
                    c.setId(rs.getString("id"));
                    c.setAsunto(rs.getString("asunto"));
                    c.setDescripcion(rs.getString("descripcion"));
                    c.setFecha(rs.getTimestamp("fecha"));
                    c.setEstado(rs.getString("estado"));

                    Usuario u = new Usuario();
                    u.setNombre(rs.getString("nombre_usuario"));
                    u.setApellido(rs.getString("apellido_usuario"));
                    c.setUsuario(u);

                    Producto p = new Producto();
                    p.setNombre(rs.getString("nombre_producto"));
                    c.setProducto(p);

                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean cambiarEstado(String idComentario, String nuevoEstado) {
        String sql = "UPDATE comentarios SET estado = ? WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setString(2, idComentario);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminar(String idComentario) {
        String sql = "DELETE FROM comentarios WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idComentario);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Comentario> listarPorUsuario(String idUsuario) {
        List<Comentario> lista = new ArrayList<>();
        String sql = "SELECT c.*, p.id as id_producto, p.nombre as producto_nombre, " +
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
                    com.setIdPedidoDetalle(rs.getString("id_pedido_detalle"));
                    com.setAsunto(rs.getString("asunto"));
                    com.setDescripcion(rs.getString("descripcion"));
                    com.setFecha(rs.getTimestamp("fecha"));
                    com.setEstado(rs.getString("estado"));

                    // Para mantener la compatibilidad con la vista que lo usa
                    Producto p = new Producto();
                    p.setId(rs.getString("id_producto"));
                    p.setNombre(rs.getString("producto_nombre"));
                    p.setImagen(rs.getString("imagen"));
                    com.setProducto(p);

                    lista.add(com);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<ProductoResenas> listarAgrupadoPorUsuario(String idUsuario) {
        // Reutiliza listarPorUsuario (ya viene ordenado por fecha DESC) y agrupa
        // las reseñas por producto, conservando el orden de "más reciente primero".
        List<Comentario> todas = listarPorUsuario(idUsuario);
        java.util.LinkedHashMap<String, ProductoResenas> agrupado = new java.util.LinkedHashMap<>();

        for (Comentario c : todas) {
            String idProd = c.getProducto().getId();
            ProductoResenas grupo = agrupado.get(idProd);
            if (grupo == null) {
                grupo = new ProductoResenas();
                grupo.setProducto(c.getProducto());
                grupo.setResenas(new ArrayList<>());
                agrupado.put(idProd, grupo);
            }
            grupo.getResenas().add(c);
        }

        return new ArrayList<>(agrupado.values());
    }

    public boolean insertar(Comentario c) {
        String sql = "INSERT INTO comentarios (id, id_pedido_detalle, id_usuario, asunto, descripcion) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            // Se crea una instancia de ProductoDAO solo para usar su método genérico de
            // IDs.
            ps.setString(1, new ProductoDAO().generarProximoIdTabla(con, "comentarios", "COM", 3, 3));
            ps.setString(2, c.getIdPedidoDetalle());
            ps.setString(3, c.getIdUsuario());
            ps.setString(4, c.getAsunto());
            ps.setString(5, c.getDescripcion());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizar(Comentario c) {
        // Ahora se actualiza por el ID único del comentario, no por el detalle del
        // pedido.
        String sql = "UPDATE comentarios SET asunto = ?, descripcion = ?, fecha = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, c.getAsunto());
            ps.setString(2, c.getDescripcion());
            ps.setString(3, c.getId()); // Usamos el ID del comentario

            return ps.executeUpdate() > 0; // Devuelve true si se actualizó una fila
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public String obtenerIdPedidoDetalleParaComentar(String idUsuario, String idProducto) {
        // Busca CUALQUIER compra (pedidos_detalle) de este usuario para este
        // producto.
        // Con que haya comprado el producto una vez, es suficiente para habilitar la
        // escritura de reseñas. Se devuelve el ID de la primera compra encontrada.
        String sql = "SELECT pd.id FROM pedidos_detalle pd " +
                "JOIN pedidos p ON pd.id_pedido = p.id " +
                "WHERE p.id_usuario = ? AND pd.id_producto = ? " +
                "ORDER BY pd.id ASC " +
                "LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ps.setString(2, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("id"); // Devuelve el ID del detalle del pedido elegible
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null; // El usuario no ha comprado este producto
    }

    public boolean perteneceAUsuario(String idPedidoDetalle, String idUsuario) {
        // Valida que el detalle de pedido (la compra) realmente pertenezca al
        // usuario logueado, para que nadie pueda reseñar compras ajenas.
        String sql = "SELECT 1 FROM pedidos_detalle pd " +
                "JOIN pedidos p ON pd.id_pedido = p.id " +
                "WHERE pd.id = ? AND p.id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idPedidoDetalle);
            ps.setString(2, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public Comentario buscarPorPedidoDetalle(String idPedidoDetalle) {
        String sql = "SELECT * FROM comentarios WHERE id_pedido_detalle = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idPedidoDetalle);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Comentario c = new Comentario();
                    c.setId(rs.getString("id"));
                    c.setAsunto(rs.getString("asunto"));
                    c.setDescripcion(rs.getString("descripcion"));
                    return c;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Comentario buscarPorId(String idComentario) {
        // Usado como respaldo para poder editar una reseña puntual (por ejemplo,
        // una que esté oculta por moderación y por eso no aparezca en la lista
        // pública de comentarios del producto).
        String sql = "SELECT * FROM comentarios WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idComentario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Comentario c = new Comentario();
                    c.setId(rs.getString("id"));
                    c.setIdPedidoDetalle(rs.getString("id_pedido_detalle"));
                    c.setIdUsuario(rs.getString("id_usuario"));
                    c.setAsunto(rs.getString("asunto"));
                    c.setDescripcion(rs.getString("descripcion"));
                    c.setFecha(rs.getTimestamp("fecha"));
                    c.setEstado(rs.getString("estado"));
                    return c;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}
