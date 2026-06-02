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
                d.setDireccion(rs.getString("direccion"));
                d.setReferencia(rs.getString("referencia"));
                d.setCiudad(rs.getString("ciudad"));
                d.setPrincipal(rs.getBoolean("principal"));
                lista.add(d);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return lista;
    }
}
