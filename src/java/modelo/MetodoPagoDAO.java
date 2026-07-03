package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MetodoPagoDAO {
    Conexion cn = new Conexion();

    public List<MetodoPago> listar() {
        List<MetodoPago> lista = new ArrayList<>();
        String sql = "SELECT * FROM metodos_pago";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                MetodoPago m = new MetodoPago();
                m.setId(rs.getString("id"));
                m.setNombre(rs.getString("nombre"));
                lista.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public MetodoPago obtenerPorId(String id) {
        String sql = "SELECT * FROM metodos_pago WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    MetodoPago m = new MetodoPago();
                    m.setId(rs.getString("id"));
                    m.setNombre(rs.getString("nombre"));
                    return m;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean insertar(MetodoPago m) {
        String sql = "INSERT INTO metodos_pago (id, nombre) VALUES (?, ?)";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            String id = generarProximoId(con);
            ps.setString(1, id);
            ps.setString(2, m.getNombre());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizar(MetodoPago m) {
        String sql = "UPDATE metodos_pago SET nombre = ? WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, m.getNombre());
            ps.setString(2, m.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean isMetodoPagoAsociado(String id) {
        String sql = "SELECT 1 FROM pagos WHERE id_metodo_pago = ? LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next(); // Si hay un resultado, está asociado
            }
        } catch (Exception e) {
            e.printStackTrace();
            return true; // Por precaución, si la comprobación falla, no permitir borrar
        }
    }

    public boolean eliminar(String id) {
        if (isMetodoPagoAsociado(id)) {
            return false;
        }
        String sql = "DELETE FROM metodos_pago WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private String generarProximoId(Connection con) {
        String sql = "SELECT MAX(CAST(SUBSTRING(id, 3) AS INTEGER)) as max_num FROM metodos_pago WHERE id ~ '^MP[0-9]+$'";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                int maxNum = rs.getInt("max_num");
                if (!rs.wasNull()) {
                    return String.format("MP%03d", maxNum + 1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "MP001";
    }
}
