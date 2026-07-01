package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ReporteDAO {
    Conexion cn = new Conexion();

    public List<Map<String, Object>> ventasPorPeriodo(String fechaInicio, String fechaFin, String periodo, String estado) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String periodoSql = "month";
        if ("dia".equalsIgnoreCase(periodo)) {
            periodoSql = "day";
        } else if ("semana".equalsIgnoreCase(periodo)) {
            periodoSql = "week";
        } else if ("año".equalsIgnoreCase(periodo) || "anio".equalsIgnoreCase(periodo) || "year".equalsIgnoreCase(periodo)) {
            periodoSql = "year";
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT date_trunc('" + periodoSql + "', p.fecha) as periodo, COUNT(*) as ventas, COALESCE(SUM(pa.monto), 0) as total " +
                   "FROM pedidos p " +
                   "LEFT JOIN pagos pa ON p.id = pa.id_pedido ");

        List<String> condiciones = new ArrayList<>();
        if (hasDate(fechaInicio)) {
            condiciones.add("p.fecha >= ?");
        }
        if (hasDate(fechaFin)) {
            condiciones.add("p.fecha <= ?");
        }
        if (estado != null && !estado.trim().isEmpty()) {
            condiciones.add("p.estado = ?");
        }
        if (!condiciones.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", condiciones)).append(" ");
        }
        sql.append("GROUP BY periodo ORDER BY periodo DESC");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (hasDate(fechaInicio)) {
                ps.setDate(index++, toDate(fechaInicio));
            }
            if (hasDate(fechaFin)) {
                ps.setDate(index++, toDate(fechaFin));
            }
            if (estado != null && !estado.trim().isEmpty()) {
                ps.setString(index++, estado);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("periodo", rs.getTimestamp("periodo"));
                    row.put("ventas", rs.getInt("ventas"));
                    row.put("total", rs.getDouble("total"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarPedidos() {
        String sql = "SELECT COUNT(*) FROM pedidos";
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

    public int contarPedidosPendientes() {
        String sql = "SELECT COUNT(*) FROM pedidos WHERE estado NOT IN ('ENTREGADO', 'CANCELADO')";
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

    public double ventasMesActual() {
        String sql = "SELECT COALESCE(SUM(pa.monto), 0) FROM pedidos p " +
                     "JOIN pagos pa ON p.id = pa.id_pedido " +
                     "WHERE p.fecha >= date_trunc('month', now())";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    public List<Map<String, Object>> ventasUltimos7Dias() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT d::date as dia, COALESCE(COUNT(pa.id), 0) as ventas " +
                     "FROM generate_series(current_date - interval '6 day', current_date, interval '1 day') d " +
                     "LEFT JOIN pedidos p ON date(p.fecha) = d " +
                     "LEFT JOIN pagos pa ON p.id = pa.id_pedido " +
                     "GROUP BY d ORDER BY d ASC";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("dia", rs.getDate("dia"));
                row.put("ventas", rs.getInt("ventas"));
                lista.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> productosMasVendidos(String fechaInicio, String fechaFin, String idCategoria) {
        List<Map<String, Object>> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT pr.id, pr.nombre, cat.nombre as categoria, SUM(pd.cantidad) as total_cantidad, SUM(pd.cantidad * pd.precio) as total_ventas " +
                   "FROM pedidos_detalle pd " +
                   "JOIN pedidos p ON pd.id_pedido = p.id " +
                   "JOIN productos pr ON pd.id_producto = pr.id " +
                   "JOIN categorias cat ON pr.id_categoria = cat.id ");

        List<String> condiciones = new ArrayList<>();
        if (hasDate(fechaInicio)) {
            condiciones.add("p.fecha >= ?");
        }
        if (hasDate(fechaFin)) {
            condiciones.add("p.fecha <= ?");
        }
        if (idCategoria != null && !idCategoria.trim().isEmpty()) {
            condiciones.add("cat.id = ?");
        }
        if (!condiciones.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", condiciones)).append(" ");
        }
        sql.append("GROUP BY pr.id, pr.nombre, cat.nombre ORDER BY total_cantidad DESC LIMIT 20");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (hasDate(fechaInicio)) {
                ps.setDate(index++, toDate(fechaInicio));
            }
            if (hasDate(fechaFin)) {
                ps.setDate(index++, toDate(fechaFin));
            }
            if (idCategoria != null && !idCategoria.trim().isEmpty()) {
                ps.setString(index++, idCategoria);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getString("id"));
                    row.put("nombre", rs.getString("nombre"));
                    row.put("categoria", rs.getString("categoria"));
                    row.put("cantidad", rs.getInt("total_cantidad"));
                    row.put("ventas", rs.getDouble("total_ventas"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> productosBajoStock(int limite, String idCategoria, String idProveedor) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String proveedorSubquery = "(SELECT prov.nombre FROM proveedores prov " +
                                   "JOIN ingresos i ON i.id_proveedor = prov.id " +
                                   "JOIN ingresos_productos ip ON ip.id_ingreso = i.id " +
                                   "WHERE TRIM(ip.id_producto) = TRIM(p.id) " +
                                   "ORDER BY i.fecha DESC LIMIT 1)";
        String proveedorIdSubquery = "(SELECT i.id_proveedor FROM ingresos i " +
                                     "JOIN ingresos_productos ip ON ip.id_ingreso = i.id " +
                                     "WHERE TRIM(ip.id_producto) = TRIM(p.id) " +
                                     "ORDER BY i.fecha DESC LIMIT 1)";

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT p.id, p.nombre, p.stock, cat.nombre as categoria, " + proveedorSubquery + " as proveedor " +
                   "FROM productos p " +
                   "LEFT JOIN categorias cat ON p.id_categoria = cat.id " +
                   "WHERE p.stock < ? ");

        if (idCategoria != null && !idCategoria.trim().isEmpty()) {
            sql.append("AND TRIM(cat.id) = TRIM(?) ");
        }
        if (idProveedor != null && !idProveedor.trim().isEmpty()) {
            sql.append("AND TRIM(" + proveedorIdSubquery + ") = TRIM(?) ");
        }
        sql.append("ORDER BY p.stock ASC");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            ps.setInt(index++, limite);
            if (idCategoria != null && !idCategoria.trim().isEmpty()) {
                ps.setString(index++, idCategoria);
            }
            if (idProveedor != null && !idProveedor.trim().isEmpty()) {
                ps.setString(index++, idProveedor);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getString("id"));
                    row.put("nombre", rs.getString("nombre"));
                    row.put("stock", rs.getInt("stock"));
                    row.put("categoria", rs.getString("categoria"));
                    row.put("proveedor", rs.getString("proveedor"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> stockActual(String idCategoria, String idProveedor) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String proveedorSubquery = "(SELECT prov.nombre FROM proveedores prov " +
                                   "JOIN ingresos i ON i.id_proveedor = prov.id " +
                                   "JOIN ingresos_productos ip ON ip.id_ingreso = i.id " +
                                   "WHERE TRIM(ip.id_producto) = TRIM(p.id) " +
                                   "ORDER BY i.fecha DESC LIMIT 1)";
        String proveedorIdSubquery = "(SELECT i.id_proveedor FROM ingresos i " +
                                     "JOIN ingresos_productos ip ON ip.id_ingreso = i.id " +
                                     "WHERE TRIM(ip.id_producto) = TRIM(p.id) " +
                                     "ORDER BY i.fecha DESC LIMIT 1)";

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT p.id, p.nombre, p.stock, cat.nombre as categoria, " + proveedorSubquery + " as proveedor " +
                   "FROM productos p " +
                   "LEFT JOIN categorias cat ON p.id_categoria = cat.id ");

        List<String> condiciones = new ArrayList<>();
        if (idCategoria != null && !idCategoria.trim().isEmpty()) {
            condiciones.add("TRIM(cat.id) = TRIM(?)");
        }
        if (idProveedor != null && !idProveedor.trim().isEmpty()) {
            condiciones.add("TRIM(" + proveedorIdSubquery + ") = TRIM(?)");
        }
        if (!condiciones.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", condiciones)).append(" ");
        }
        sql.append("ORDER BY p.stock DESC");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (idCategoria != null && !idCategoria.trim().isEmpty()) {
                ps.setString(index++, idCategoria);
            }
            if (idProveedor != null && !idProveedor.trim().isEmpty()) {
                ps.setString(index++, idProveedor);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getString("id"));
                    row.put("nombre", rs.getString("nombre"));
                    row.put("stock", rs.getInt("stock"));
                    row.put("categoria", rs.getString("categoria"));
                    row.put("proveedor", rs.getString("proveedor"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> ingresosInventario(String fechaInicio, String fechaFin, String idProveedor) {
        List<Map<String, Object>> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT i.id, i.fecha, prov.nombre as proveedor, SUM(ip.cantidad * ip.precio_compra) as total, SUM(ip.cantidad) as total_items " +
                   "FROM ingresos i " +
                   "JOIN ingresos_productos ip ON i.id = ip.id_ingreso " +
                   "JOIN proveedores prov ON i.id_proveedor = prov.id ");

        List<String> condiciones = new ArrayList<>();
        if (hasDate(fechaInicio)) {
            condiciones.add("i.fecha >= ?");
        }
        if (hasDate(fechaFin)) {
            condiciones.add("i.fecha <= ?");
        }
        if (idProveedor != null && !idProveedor.trim().isEmpty()) {
            condiciones.add("prov.id = ?");
        }
        if (!condiciones.isEmpty()) {
            sql.append("WHERE ").append(String.join(" AND ", condiciones)).append(" ");
        }
        sql.append("GROUP BY i.id, i.fecha, prov.nombre ORDER BY i.fecha DESC LIMIT 20");

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int index = 1;
            if (hasDate(fechaInicio)) {
                ps.setDate(index++, toDate(fechaInicio));
            }
            if (hasDate(fechaFin)) {
                ps.setDate(index++, toDate(fechaFin));
            }
            if (idProveedor != null && !idProveedor.trim().isEmpty()) {
                ps.setString(index++, idProveedor);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getString("id"));
                    row.put("fecha", rs.getTimestamp("fecha"));
                    row.put("proveedor", rs.getString("proveedor"));
                    row.put("total", rs.getDouble("total"));
                    row.put("cantidad", rs.getInt("total_items"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> movimientosProductos(String fechaInicio, String fechaFin, String idCategoria, String idProveedor, String estadoPedido) {
        List<Map<String, Object>> lista = new ArrayList<>();
        StringBuilder sqlEntrada = new StringBuilder();
        sqlEntrada.append("SELECT i.fecha as fecha, 'ENTRADA' as tipo, p.id as producto_id, p.nombre as producto_nombre, ip.cantidad as cantidad, ip.precio_compra as precio_unitario, prov.nombre as proveedor " +
                         "FROM ingresos i " +
                         "JOIN ingresos_productos ip ON i.id = ip.id_ingreso " +
                         "JOIN productos p ON ip.id_producto = p.id " +
                         "LEFT JOIN proveedores prov ON p.id_proveedor = prov.id ");

        StringBuilder sqlSalida = new StringBuilder();
        sqlSalida.append("SELECT o.fecha as fecha, 'SALIDA' as tipo, pr.id as producto_id, pr.nombre as producto_nombre, pd.cantidad as cantidad, pd.precio as precio_unitario, prov.nombre as proveedor " +
                         "FROM pedidos o " +
                         "JOIN pedidos_detalle pd ON o.id = pd.id_pedido " +
                         "JOIN productos pr ON pd.id_producto = pr.id " +
                         "LEFT JOIN proveedores prov ON pr.id_proveedor = prov.id ");

        List<String> condicionesEntrada = new ArrayList<>();
        List<String> condicionesSalida = new ArrayList<>();
        if (hasDate(fechaInicio)) {
            condicionesEntrada.add("i.fecha >= ?");
            condicionesSalida.add("o.fecha >= ?");
        }
        if (hasDate(fechaFin)) {
            condicionesEntrada.add("i.fecha <= ?");
            condicionesSalida.add("o.fecha <= ?");
        }
        if (idCategoria != null && !idCategoria.trim().isEmpty()) {
            condicionesEntrada.add("p.id_categoria = ?");
            condicionesSalida.add("pr.id_categoria = ?");
        }
        if (idProveedor != null && !idProveedor.trim().isEmpty()) {
            condicionesEntrada.add("prov.id = ?");
            condicionesSalida.add("prov.id = ?");
        }
        if (estadoPedido != null && !estadoPedido.trim().isEmpty()) {
            condicionesSalida.add("o.estado = ?");
        }

        if (!condicionesEntrada.isEmpty()) {
            sqlEntrada.append("WHERE ").append(String.join(" AND ", condicionesEntrada));
        }
        if (!condicionesSalida.isEmpty()) {
            sqlSalida.append("WHERE ").append(String.join(" AND ", condicionesSalida));
        }

        String sql = sqlEntrada.toString() + " UNION ALL " + sqlSalida.toString() + " ORDER BY fecha DESC LIMIT 100";

        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            int index = 1;
            if (hasDate(fechaInicio)) {
                ps.setDate(index++, toDate(fechaInicio));
                ps.setDate(index++, toDate(fechaInicio));
            }
            if (hasDate(fechaFin)) {
                ps.setDate(index++, toDate(fechaFin));
                ps.setDate(index++, toDate(fechaFin));
            }
            if (idCategoria != null && !idCategoria.trim().isEmpty()) {
                ps.setString(index++, idCategoria);
                ps.setString(index++, idCategoria);
            }
            if (idProveedor != null && !idProveedor.trim().isEmpty()) {
                ps.setString(index++, idProveedor);
                ps.setString(index++, idProveedor);
            }
            if (estadoPedido != null && !estadoPedido.trim().isEmpty()) {
                ps.setString(index++, estadoPedido);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("fecha", rs.getTimestamp("fecha"));
                    row.put("tipo", rs.getString("tipo"));
                    row.put("producto_id", rs.getString("producto_id"));
                    row.put("producto_nombre", rs.getString("producto_nombre"));
                    row.put("cantidad", rs.getInt("cantidad"));
                    row.put("precio_unitario", rs.getDouble("precio_unitario"));
                    row.put("proveedor", rs.getString("proveedor"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    private boolean hasDate(String fecha) {
        return fecha != null && !fecha.trim().isEmpty();
    }

    private Date toDate(String fecha) {
        return Date.valueOf(fecha);
    }
}
