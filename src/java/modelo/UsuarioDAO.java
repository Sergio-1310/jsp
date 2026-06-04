package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class UsuarioDAO {

    Conexion cn = new Conexion();

    public Usuario validar(String email, String contrasena) {
        Usuario u = null;
        String sql = "SELECT * FROM usuarios WHERE email=? AND contrasena=?";

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            if (con != null) {
                ps.setString(1, email);
                ps.setString(2, contrasena);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        System.out.println("USUARIO ENCONTRADO");
                        u = new Usuario();
                        u.setId(rs.getString("id"));
                        u.setEmail(rs.getString("email"));
                        u.setContrasena(rs.getString("contrasena"));
                        u.setRol(rs.getString("rol"));
                        u.setNombre(rs.getString("nombre"));
                        u.setApellido(rs.getString("apellido"));
                        u.setDni(rs.getString("dni"));
                        u.setTelefono(rs.getString("telefono"));
                    } else {
                        System.out.println("USUARIO NO EXISTE");
                    }
                }
            } else {
                System.out.println("La conexion vino null");
            }
        } catch (Exception e) {
            System.out.println("Error login:");
            e.printStackTrace();
        }
        return u;
    }

    public String generarProximoId() {
        String sql = "SELECT id FROM usuarios WHERE id LIKE 'USER%' ORDER BY id DESC LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                String ultimoId = rs.getString("id"); // Ejemplo: "USER005"
                int numero = Integer.parseInt(ultimoId.substring(4)); // Extrae "005" -> 5
                return String.format("USER%03d", numero + 1); // Incrementa y formatea -> "USER006"
            }
        } catch (Exception e) {
            System.out.println("Error al generar ID:");
            e.printStackTrace();
        }
        return "USER001"; // Si no hay usuarios con prefijo USER, empieza en 001
    }

    public int registrar(Usuario u) {
        String sql = "INSERT INTO usuarios (id, email, contrasena, rol, nombre, apellido, dni, telefono) VALUES (?, ?, ?, 'CLIENTE', ?, ?, ?, ?)";
        int res = 0;
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {

            if (con != null) {
                ps.setString(1, u.getId());
                ps.setString(2, u.getEmail());
                ps.setString(3, u.getContrasena());
                ps.setString(4, u.getNombre());
                ps.setString(5, u.getApellido());
                ps.setString(6, u.getDni());
                ps.setString(7, u.getTelefono());

                res = ps.executeUpdate();
            }
        } catch (Exception e) {
            System.out.println("Error registro:");
            e.printStackTrace();
        }
        return res;
    }
    
    public Usuario obtenerPorId(String id) {

        Usuario u = null;

        String sql = "SELECT * FROM usuarios WHERE id=?";

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                u = new Usuario();

                u.setId(rs.getString("id"));
                u.setEmail(rs.getString("email"));
                u.setContrasena(rs.getString("contrasena"));
                u.setRol(rs.getString("rol"));
                u.setNombre(rs.getString("nombre"));
                u.setApellido(rs.getString("apellido"));
                u.setDni(rs.getString("dni"));
                u.setTelefono(rs.getString("telefono"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return u;
    }
    
    public boolean actualizarPerfil(Usuario u) {

        String sql =
                "UPDATE usuarios " +
                "SET nombre=?, apellido=?, dni=?, telefono=? " +
                "WHERE id=?";

        try (Connection con = cn.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, u.getNombre());
            ps.setString(2, u.getApellido());
            ps.setString(3, u.getDni());
            ps.setString(4, u.getTelefono());
            ps.setString(5, u.getId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
    
    public boolean cambiarPassword(
            String idUsuario,
            String actual,
            String nueva) {

        String verificar =
                "SELECT * FROM usuarios " +
                "WHERE id=? AND contrasena=?";

        String actualizar =
                "UPDATE usuarios " +
                "SET contrasena=? " +
                "WHERE id=?";

        try (Connection con = cn.conectar()) {

            PreparedStatement ps1 =
                    con.prepareStatement(verificar);

            ps1.setString(1, idUsuario);
            ps1.setString(2, actual);

            ResultSet rs = ps1.executeQuery();

            if (rs.next()) {

                PreparedStatement ps2 =
                        con.prepareStatement(actualizar);

                ps2.setString(1, nueva);
                ps2.setString(2, idUsuario);

                return ps2.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
}