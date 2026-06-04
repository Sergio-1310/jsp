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
        agregarProducto(idCarrito, idProducto, 1);
    }

    public void agregarProducto(String idCarrito, String idProducto, int cantidad) {
        String sqlExist = "SELECT id, cantidad FROM carrito_detalle WHERE id_carrito = ? AND id_producto = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sqlExist)) {
            ps.setString(1, idCarrito);
            ps.setString(2, idProducto);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String sqlUpd = "UPDATE carrito_detalle SET cantidad = cantidad + ? WHERE id = ?";
                PreparedStatement psUpd = con.prepareStatement(sqlUpd);
                psUpd.setInt(1, cantidad);
                psUpd.setString(2, rs.getString("id"));
                psUpd.executeUpdate();
            } else {
                // Aseguramos que el producto se agregue como seleccionado por defecto
                String sqlIns = "INSERT INTO carrito_detalle (id, id_carrito, id_producto, cantidad, seleccionado) VALUES (?, ?, ?, ?, true)";
                PreparedStatement psIns = con.prepareStatement(sqlIns);
                psIns.setString(1, UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                psIns.setString(2, idCarrito);
                psIns.setString(3, idProducto);
                psIns.setInt(4, cantidad);
                psIns.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<CarritoItem> listar(String idUsuario) {
        List<CarritoItem> lista = new ArrayList<>();
        String sql = "SELECT cd.id, cd.id_producto, p.nombre, p.precio, cd.cantidad, cd.seleccionado, (SELECT imagen FROM producto_imagenes WHERE TRIM(id_producto) = TRIM(p.id) LIMIT 1) as imagen "
                +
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
                item.setImagen(rs.getString("imagen"));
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

    private String generarId(Connection con, String tabla, String prefijo, int subIndex) throws SQLException {
        String sql = "SELECT id FROM " + tabla + " WHERE id LIKE ? ORDER BY id DESC LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, prefijo + "%");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String ultimoId = rs.getString("id");
                int numero = Integer.parseInt(ultimoId.substring(subIndex));
                return String.format(prefijo + "%03d", numero + 1);
            }
        }
        return prefijo + "001";
    }

    public String procesarCompra(String idUsuario, String idDireccion, String idMetodoPago) {
        String idPedido = null;
        try (Connection con = cn.conectar()) {
            con.setAutoCommit(false); // Iniciar transacción

            // 1. Obtener items seleccionados
            List<CarritoItem> items = listar(idUsuario);
            List<CarritoItem> seleccionados = new ArrayList<>();
            double total = 0;
            for (CarritoItem i : items) {
                if (i.isSeleccionado()) {
                    seleccionados.add(i);
                    total += i.getSubtotal();
                }
            }

            if (seleccionados.isEmpty())
                return null;

            // 2. Generar IDs y crear Pedido
            idPedido = generarId(con, "pedidos", "PED", 3);
            String sqlPed = "INSERT INTO pedidos (id, id_usuario, estado) VALUES (?, ?, 'SOLICITADO')";
            try (PreparedStatement ps = con.prepareStatement(sqlPed)) {
                ps.setString(1, idPedido);
                ps.setString(2, idUsuario);
                ps.executeUpdate();
            }

            // 3. Crear Detalles y actualizar stock
            String sqlDet = "INSERT INTO pedidos_detalle (id, id_pedido, id_producto, cantidad, precio) VALUES (?, ?, ?, ?, ?)";
            String sqlStock = "UPDATE productos SET stock = stock - ? WHERE id = ?";

            // Obtenemos el punto de partida para los detalles
            String ultimoPD = generarId(con, "pedidos_detalle", "PD", 2);
            int numPD = Integer.parseInt(ultimoPD.substring(2));

            for (CarritoItem i : seleccionados) {
                String idPD = String.format("PD%03d", numPD++);
                try (PreparedStatement psDet = con.prepareStatement(sqlDet)) {
                    psDet.setString(1, idPD);
                    psDet.setString(2, idPedido);
                    psDet.setString(3, i.getIdProducto());
                    psDet.setInt(4, i.getCantidad());
                    psDet.setDouble(5, i.getPrecio());
                    psDet.executeUpdate();
                }
                try (PreparedStatement psStk = con.prepareStatement(sqlStock)) {
                    psStk.setInt(1, i.getCantidad());
                    psStk.setString(2, i.getIdProducto());
                    psStk.executeUpdate();
                }
            }

            // 4. Registrar Pago
            String idPago = generarId(con, "pagos", "PAG", 3);
            String sqlPago = "INSERT INTO pagos (id, id_pedido, id_metodo_pago, monto, estado) VALUES (?, ?, ?, ?, 'APROBADO')";
            try (PreparedStatement ps = con.prepareStatement(sqlPago)) {
                ps.setString(1, idPago);
                ps.setString(2, idPedido);
                ps.setString(3, idMetodoPago);
                ps.setDouble(4, total);
                ps.executeUpdate();
            }

            // 5. Registrar Envío
            String idEnvio = generarId(con, "envios", "ENV", 3);
            // Si el primer envío debe ser ENV000 como pediste, ajustamos la lógica inicial
            if (idEnvio.equals("ENV001")) {
                String sqlCheckEnv = "SELECT COUNT(*) FROM envios";
                try (PreparedStatement psC = con.prepareStatement(sqlCheckEnv); ResultSet rsC = psC.executeQuery()) {
                    if (rsC.next() && rsC.getInt(1) == 0)
                        idEnvio = "ENV000";
                }
            }

            String sqlEnv = "INSERT INTO envios (id, id_pedido, id_direccion, estado) VALUES (?, ?, ?, 'PREPARACION')";
            try (PreparedStatement ps = con.prepareStatement(sqlEnv)) {
                ps.setString(1, idEnvio);
                ps.setString(2, idPedido);
                ps.setString(3, idDireccion);
                ps.executeUpdate();
            }

            // 6. Limpiar carrito
            String sqlClean = "DELETE FROM carrito_detalle WHERE seleccionado = true AND id_carrito = (SELECT id FROM carrito WHERE id_usuario = ?)";
            try (PreparedStatement ps = con.prepareStatement(sqlClean)) {
                ps.setString(1, idUsuario);
                ps.executeUpdate();
            }

            con.commit();
            return idPedido;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}
