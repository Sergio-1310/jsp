package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class ProductoImagenDAO {

    Conexion cn = new Conexion();

    public String obtenerImagen(String idProducto) {

        String sql = """
            SELECT imagen
            FROM producto_imagenes
            WHERE id_producto = ?
            LIMIT 1
        """;

        try (
                Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, idProducto);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getString("imagen");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return "sin-imagen.png";
    }
}