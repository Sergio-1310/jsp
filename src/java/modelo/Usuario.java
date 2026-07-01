package modelo;

public class Usuario {

    private String id;
    private String email;
    private String contrasena;
    private String rol;
    private String nombre;
    private String apellido;
    private String dni;
    private String telefono;
    private String estado;

    public Usuario() {
    }

    public Usuario(String id, String email, String contrasena, String rol) {
        this.id = id;
        this.email = email;
        this.contrasena = contrasena;
        this.rol = rol;
    }

    public Usuario(String id, String email, String contrasena, String rol, String nombre, String apellido, String dni,
            String telefono, String estado) {
        this.id = id;
        this.email = email;
        this.contrasena = contrasena;
        this.rol = rol;
        this.nombre = nombre;
        this.apellido = apellido;
        this.dni = dni;
        this.telefono = telefono;
        this.estado = estado;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getContrasena() {
        return contrasena;
    }

    public void setContrasena(String contrasena) {
        this.contrasena = contrasena;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getApellido() {
        return apellido;
    }

    public void setApellido(String apellido) {
        this.apellido = apellido;
    }

    public String getDni() {
        return dni;
    }

    public void setDni(String dni) {
        this.dni = dni;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }
}