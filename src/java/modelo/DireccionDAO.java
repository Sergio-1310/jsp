package modelo;

import conexion.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DireccionDAO {
    Conexion cn = new Conexion();

    public List<Direccion> listarPorUsuario(String idUsuario) {
        List<Direccion> lista = new ArrayList<>();
        String sql = "SELECT * FROM direcciones WHERE id_usuario = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Direccion d = new Direccion();
                d.setId(rs.getString("id"));
                d.setIdUsuario(rs.getString("id_usuario"));
                d.setDireccion(rs.getString("direccion"));
                d.setReferencia(rs.getString("referencia"));
                d.setCiudad(rs.getString("ciudad"));
                d.setPrincipal(rs.getBoolean("principal"));
                lista.add(d);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarDirecciones(String idUsuario) {

        String sql = "SELECT COUNT(*) total " +
                "FROM direcciones " +
                "WHERE id_usuario=?";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, idUsuario);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("total");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    public boolean registrar(Direccion d) {
        if (d.getId() == null || d.getId().isEmpty()) {
            d.setId(generarProximoId());
        }
        // Si es la primera dirección, la marcamos como principal automáticamente
        d.setPrincipal(contarDirecciones(d.getIdUsuario()) == 0);
        return agregarDireccion(d.getId(), d.getIdUsuario(), d.getDireccion(), d.getReferencia(), d.getCiudad(),
                d.isPrincipal());
    }

    public boolean agregarDireccion(
            String id,
            String idUsuario,
            String direccion,
            String referencia,
            String ciudad,
            boolean principal) {

        String sql = "INSERT INTO direcciones " +
                "(id,id_usuario,direccion,referencia,ciudad,principal) " +
                "VALUES(?,?,?,?,?,?)";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, id);
            ps.setString(2, idUsuario);
            ps.setString(3, direccion);
            ps.setString(4, referencia);
            ps.setString(5, ciudad);
            ps.setBoolean(6, principal);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean eliminarDireccion(String id) {

        String sql = "DELETE FROM direcciones " +
                "WHERE id=?";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, id);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean actualizarDireccion(
            String id,
            String direccion,
            String referencia,
            String ciudad) {

        String sql = "UPDATE direcciones " +
                "SET direccion=?, referencia=?, ciudad=? " +
                "WHERE id=?";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, direccion);
            ps.setString(2, referencia);
            ps.setString(3, ciudad);
            ps.setString(4, id);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public String generarProximoId() {

        String sql = "SELECT id " +
                "FROM direcciones " +
                "ORDER BY id DESC " +
                "LIMIT 1";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {

                String ultimoId = rs.getString("id");

                int numero = Integer.parseInt(
                        ultimoId.replace("DIR", ""));

                return String.format(
                        "DIR%03d",
                        numero + 1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return "DIR001";
    }
}
