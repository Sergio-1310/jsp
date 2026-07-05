package modelo;

/**
 * Representa un único artículo (producto) dentro de un pedido.
 * Contiene detalles como la cantidad comprada y el precio en ese momento.
 */
public class PedidoDetalle {

    private String id;
    private int cantidad;
    private double precio;
    private String nombre; // Nombre del producto en el momento de la compra
    private String idProducto;

    // Constructor vacío
    public PedidoDetalle() {
    }

    // Getters y Setters

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public int getCantidad() {
        return cantidad;
    }

    public void setCantidad(int cantidad) {
        this.cantidad = cantidad;
    }

    public double getPrecio() {
        return precio;
    }

    public void setPrecio(double precio) {
        this.precio = precio;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(String idProducto) {
        this.idProducto = idProducto;
    }
}
