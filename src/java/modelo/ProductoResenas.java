package modelo;

import java.util.List;

/**
 * Agrupa un producto junto con todas las reseñas que un mismo usuario
 * escribió para él (puede tener varias si compró el producto más de una vez).
 * Se usa en la vista "Mis Reseñas" para mostrar un solo cuadro por producto.
 */
public class ProductoResenas {

    private Producto producto;
    private List<Comentario> resenas;

    public ProductoResenas() {
    }

    public Producto getProducto() {
        return producto;
    }

    public void setProducto(Producto producto) {
        this.producto = producto;
    }

    public List<Comentario> getResenas() {
        return resenas;
    }

    public void setResenas(List<Comentario> resenas) {
        this.resenas = resenas;
    }
}
