package modelo;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {
    Conexion cn = new Conexion();

    public Usuario validar(String email, String pass) {
        Usuario u = new Usuario();
        String sql = "SELECT * FROM usuarios WHERE email = ? AND contrasena = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, pass);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    u.setId(rs.getString("id"));
                    u.setNombre(rs.getString("nombre"));
                    u.setApellido(rs.getString("apellido"));
                    u.setEmail(rs.getString("email"));
                    u.setRol(rs.getString("rol"));
                    u.setEstado(rs.getString("estado"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return u;
    }

    public List<Usuario> listar(String busqueda, String rol) {
        List<Usuario> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM usuarios");
        List<String> conditions = new ArrayList<>();

        if (busqueda != null && !busqueda.trim().isEmpty()) {
            conditions.add("(nombre ILIKE ? OR apellido ILIKE ? OR email ILIKE ?)");
        }
        if (rol != null && !rol.trim().isEmpty()) {
            conditions.add("rol = ?");
        }

        if (!conditions.isEmpty()) {
            sql.append(" WHERE ").append(String.join(" AND ", conditions));
        }

        sql.append(" ORDER BY nombre ASC");

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            if (busqueda != null && !busqueda.trim().isEmpty()) {
                String busquedaLike = "%" + busqueda + "%";
                ps.setString(paramIndex++, busquedaLike);
                ps.setString(paramIndex++, busquedaLike);
                ps.setString(paramIndex++, busquedaLike);
            }
            if (rol != null && !rol.trim().isEmpty()) {
                ps.setString(paramIndex++, rol);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Usuario u = new Usuario();
                    u.setId(rs.getString("id"));
                    u.setNombre(rs.getString("nombre"));
                    u.setApellido(rs.getString("apellido"));
                    u.setEmail(rs.getString("email"));
                    u.setDni(rs.getString("dni"));
                    u.setTelefono(rs.getString("telefono"));
                    u.setRol(rs.getString("rol"));
                    u.setEstado(rs.getString("estado"));
                    lista.add(u);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public Usuario obtenerPorId(String id) {
        String sql = "SELECT * FROM usuarios WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Usuario u = new Usuario();
                    u.setId(rs.getString("id"));
                    u.setNombre(rs.getString("nombre"));
                    u.setApellido(rs.getString("apellido"));
                    u.setEmail(rs.getString("email"));
                    u.setDni(rs.getString("dni"));
                    u.setTelefono(rs.getString("telefono"));
                    u.setRol(rs.getString("rol"));
                    u.setEstado(rs.getString("estado"));
                    return u;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean insertar(Usuario u) {
        String sql = "INSERT INTO usuarios (id, nombre, apellido, dni, telefono, email, contrasena, rol, estado) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, generarProximoId());
            ps.setString(2, u.getNombre());
            ps.setString(3, u.getApellido());
            ps.setString(4, u.getDni());
            ps.setString(5, u.getTelefono());
            ps.setString(6, u.getEmail());
            ps.setString(7, u.getContrasena());
            ps.setString(8, u.getRol() != null ? u.getRol() : "CLIENTE"); // Rol por defecto si es nulo
            ps.setString(9, "ACTIVO"); // Siempre se registra como ACTIVO
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizar(Usuario u) {
        String sqlBase = "UPDATE usuarios SET nombre=?, apellido=?, dni=?, telefono=?, email=?, rol=? ";
        String sqlPass = ", contrasena=? ";
        String sqlWhere = "WHERE id=?";

        String sql = u.getContrasena() != null && !u.getContrasena().isEmpty() ? sqlBase + sqlPass + sqlWhere
                : sqlBase + sqlWhere;

        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getNombre());
            ps.setString(2, u.getApellido());
            ps.setString(3, u.getDni());
            ps.setString(4, u.getTelefono());
            ps.setString(5, u.getEmail());
            ps.setString(6, u.getRol());

            if (u.getContrasena() != null && !u.getContrasena().isEmpty()) {
                ps.setString(7, u.getContrasena());
                ps.setString(8, u.getId());
            } else {
                ps.setString(7, u.getId());
            }

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarPerfil(Usuario u) {
        String sql = "UPDATE usuarios SET nombre=?, apellido=?, dni=?, telefono=? WHERE id=?";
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
            return false;
        }
    }

    public boolean actualizarContrasena(String idUsuario, String nuevaContrasena) {
        String sql = "UPDATE usuarios SET contrasena=? WHERE id=?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevaContrasena);
            ps.setString(2, idUsuario);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminarPermanente(String id) {
        String sql = "DELETE FROM usuarios WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            // Esto puede fallar si el usuario tiene datos relacionados (pedidos,
            // direcciones).
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstado(String id, String nuevoEstado) {
        String sql = "UPDATE usuarios SET estado = ? WHERE id = ?";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setString(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public String obtenerEstado(String id) {
        String sql = "SELECT estado FROM usuarios WHERE id = ?";
        try (Connection con = cn.conectar(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("estado");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null; // Devuelve null si no se encuentra el usuario o si hay un error.
    }

    public String generarProximoId() {
        String sql = "SELECT id FROM usuarios ORDER BY id DESC LIMIT 1";
        try (Connection con = cn.conectar();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String ultimoId = rs.getString("id");
                if (ultimoId != null && ultimoId.matches("USER\\d+")) {
                    int numero = Integer.parseInt(ultimoId.substring(4)); // "USER" tiene 4 caracteres
                    return String.format("USER%03d", numero + 1); // Padding a 3 dígitos
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "USER001"; // ID inicial si la tabla está vacía o no hay formato USER
    }

    public int contarTotal() {
        String sql = "SELECT COUNT(*) FROM usuarios";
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

}