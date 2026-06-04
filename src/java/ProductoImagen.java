package modelo;

public class ProductoImagen {

    private String id;
    private String idProducto;
    private String imagen;

    public ProductoImagen() {
    }

    public ProductoImagen(String id, String idProducto, String imagen) {
        this.id = id;
        this.idProducto = idProducto;
        this.imagen = imagen;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(String idProducto) {
        this.idProducto = idProducto;
    }

    public String getImagen() {
        return imagen;
    }

    public void setImagen(String imagen) {
        this.imagen = imagen;
    }
}