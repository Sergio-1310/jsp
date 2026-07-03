package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class EnvioDAO {
    Conexion cn = new Conexion();

    public List<Envio> listar(String busqueda, String estado) {
        List<Envio> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        // Se cambia e.estado por p.estado para obtener el estado desde la tabla de
        // pedidos.
        sql.append("SELECT e.id, e.id_pedido, p.estado, d.direccion, d.ciudad, d.referencia ");
        sql.append("FROM envios e ");
        sql.append("JOIN direcciones d ON e.id_direccion = d.id ");
        sql.append("JOIN pedidos p ON e.id_pedido = p.id "); // El JOIN ya existía, solo se cambia el SELECT.

        boolean hasFiltroEstado = estado != null && !estado.trim().isEmpty();
        boolean hasBusqueda = busqueda != null && !busqueda.trim().isEmpty();

        if (hasFiltroEstado || hasBusqueda) {
            sql.append("WHERE ");
        }

        if (hasFiltroEstado) {
            // Se filtra por el estado del pedido.
            sql.append("p.estado = ?");
        }

        if (hasBusqueda) {
            if (hasFiltroEstado) {
                sql.append(" AND (");
            } else {
                sql.append("(");
            }
            sql.append(
                    "e.id ILIKE ? OR e.id_pedido ILIKE ? OR d.direccion ILIKE ? OR d.ciudad ILIKE ? OR p.estado ILIKE ?");
            sql.append(")");
        }

        sql.append(" ORDER BY e.id DESC");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (hasFiltroEstado) {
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
                    Envio envio = new Envio();
                    envio.setId(rs.getString("id"));
                    envio.setIdPedido(rs.getString("id_pedido"));
                    envio.setEstado(rs.getString("estado"));
                    envio.setDireccion(rs.getString("direccion"));
                    envio.setCiudad(rs.getString("ciudad"));
                    envio.setReferencia(rs.getString("referencia"));
                    lista.add(envio);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean actualizarEstado(String id, String nuevoEstado) {
        // Ahora se actualiza el estado en la tabla 'pedidos' usando el id del envío
        // para encontrar el pedido correcto.
        String sql = "UPDATE pedidos SET estado = ? WHERE id = (SELECT id_pedido FROM envios WHERE id = ?)";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setString(2, id);

            // Opcional: También podrías querer sincronizar el estado en la tabla 'envios'
            // si es necesario.
            // Por ejemplo, si 'EN_CAMINO' existe en ambas tablas.
            // String sqlEnvio = "UPDATE envios SET estado = ? WHERE id = ?";
            // ... (ejecutar otra consulta si es necesario)

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public Envio obtenerPorId(String id) {
        // Se obtiene el estado de la tabla de pedidos.
        String sql = "SELECT e.id, e.id_pedido, p.estado, d.direccion, d.ciudad, d.referencia " +
                "FROM envios e JOIN direcciones d ON e.id_direccion = d.id " +
                "JOIN pedidos p ON e.id_pedido = p.id " +
                "WHERE e.id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Envio envio = new Envio();
                    envio.setId(rs.getString("id"));
                    envio.setIdPedido(rs.getString("id_pedido"));
                    envio.setEstado(rs.getString("estado"));
                    envio.setDireccion(rs.getString("direccion"));
                    envio.setCiudad(rs.getString("ciudad"));
                    envio.setReferencia(rs.getString("referencia"));
                    return envio;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}
