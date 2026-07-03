package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class PedidoDAO {
    Conexion cn = new Conexion();

    public List<Pedido> listarPorUsuario(String idUsuario) {
        List<Pedido> lista = new ArrayList<>();
        // Consulta corregida según el esquema de la BD. Obtiene el estado de 'pedidos'
        // y une las otras tablas para obtener monto, método de pago y dirección.
        String sql = "SELECT p.id, p.fecha, p.estado, pag.monto, mp.nombre as metodo_pago, d.direccion, d.ciudad, d.referencia "
                +
                "FROM pedidos p " +
                "LEFT JOIN pagos pag ON p.id = pag.id_pedido " +
                "LEFT JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id " +
                "LEFT JOIN envios e ON p.id = e.id_pedido " +
                "LEFT JOIN direcciones d ON e.id_direccion = d.id " +
                "WHERE p.id_usuario = ? ORDER BY p.fecha DESC";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Pedido p = new Pedido();
                    p.setId(rs.getString("id"));
                    p.setFecha(rs.getTimestamp("fecha"));
                    p.setMonto(rs.getDouble("monto")); // Viene de la tabla pagos
                    p.setEstado(rs.getString("estado"));
                    p.setDireccion(rs.getString("direccion"));
                    p.setCiudad(rs.getString("ciudad"));
                    p.setReferencia(rs.getString("referencia"));
                    p.setMetodo_pago(rs.getString("metodo_pago"));

                    // Se cargan los detalles para cada pedido
                    p.setDetalles(listarDetallePedido(p.getId(), con));

                    lista.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<PedidoDetalle> listarDetallePedido(String idPedido, Connection conExt) {
        List<PedidoDetalle> detalles = new ArrayList<>();
        String sql = "SELECT pd.id, pd.cantidad, pd.precio, pr.nombre, pr.id as id_producto " +
                "FROM pedidos_detalle pd " +
                "JOIN productos pr ON pd.id_producto = pr.id " +
                "WHERE pd.id_pedido = ?";

        boolean conExterna = conExt != null;
        Connection con = null;
        try {
            con = conExterna ? conExt : cn.conectar();
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, idPedido);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        PedidoDetalle det = new PedidoDetalle();
                        det.setId(rs.getString("id"));
                        det.setCantidad(rs.getInt("cantidad"));
                        det.setPrecio(rs.getDouble("precio"));
                        det.setNombre(rs.getString("nombre"));
                        det.setIdProducto(rs.getString("id_producto"));
                        detalles.add(det);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (!conExterna && con != null) {
                try {
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        return detalles;
    }

    public Pedido buscarPorId(String idPedido) {
        String sql = "SELECT p.id, p.fecha, p.estado, pag.monto, mp.nombre as metodo_pago, d.direccion, d.ciudad, d.referencia, u.nombre as nombre_usuario, u.apellido as apellido_usuario, u.email as email_usuario "
                +
                "FROM pedidos p " +
                "LEFT JOIN pagos pag ON p.id = pag.id_pedido " +
                "LEFT JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id " +
                "LEFT JOIN envios e ON p.id = e.id_pedido " +
                "LEFT JOIN direcciones d ON e.id_direccion = d.id " +
                "JOIN usuarios u ON p.id_usuario = u.id " +
                "WHERE p.id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idPedido);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Pedido p = new Pedido();
                    p.setId(rs.getString("id"));
                    p.setFecha(rs.getTimestamp("fecha"));
                    p.setMonto(rs.getDouble("monto")); // Viene de la tabla pagos
                    p.setEstado(rs.getString("estado"));
                    p.setDireccion(rs.getString("direccion"));
                    p.setCiudad(rs.getString("ciudad"));
                    p.setReferencia(rs.getString("referencia"));
                    p.setMetodo_pago(rs.getString("metodo_pago"));

                    Usuario u = new Usuario();
                    u.setNombre(rs.getString("nombre_usuario"));
                    u.setApellido(rs.getString("apellido_usuario"));
                    u.setEmail(rs.getString("email_usuario"));
                    p.setUsuario(u);

                    p.setDetalles(listarDetallePedido(p.getId(), con));
                    return p;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}