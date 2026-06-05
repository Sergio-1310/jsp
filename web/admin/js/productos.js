// Lógica de Modales para la gestión de productos
window.openModal = function(id) {
    const m = document.getElementById(id);
    if(m) {
        m.classList.remove('hidden');
        m.classList.add('flex');
    }
}

window.closeModal = function(id) {
    const m = document.getElementById(id);
    if(m) {
        m.classList.add('hidden');
        m.classList.remove('flex');
    }
}

window.openProductModal = function(mode, data = null) {
    const title = document.getElementById('modal-title');
    const formAccion = document.getElementById('form-accion');

    if (mode === 'editar') {
        title.innerText = 'Editar Producto #' + data.id;
        formAccion.value = 'actualizarProducto';
        document.getElementById('prod-id').value = data.id;
        document.getElementById('prod-nombre').value = data.nombre;
        document.getElementById('prod-desc').value = data.desc;
        document.getElementById('prod-precio').value = data.precio;
        document.getElementById('prod-stock').value = data.stock;
        document.getElementById('prod-cat').value = data.cat;
        document.getElementById('prod-prov').value = data.prov;
        document.getElementById('prod-imagen').value = '';
    } else {
        title.innerText = 'Nuevo Producto';
        formAccion.value = 'insertarProducto';
        document.getElementById('prod-id').value = data ? data.id : '';
        document.getElementById('prod-nombre').value = '';
        document.getElementById('prod-desc').value = '';
        document.getElementById('prod-precio').value = '';
        document.getElementById('prod-stock').value = '';
        document.getElementById('prod-cat').selectedIndex = 0;
        document.getElementById('prod-prov').selectedIndex = 0;
        document.getElementById('prod-imagen').value = '';
    }
    openModal('modal-product');
}

// Animación de salida para las notificaciones (Toast)
document.addEventListener('DOMContentLoaded', () => {
    const toast = document.getElementById('toast-notif');
    if (toast) {
        setTimeout(() => {
            toast.style.transition = 'all 0.6s cubic-bezier(0.4, 0, 0.2, 1)';
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(100px)';
            setTimeout(() => toast.remove(), 600);
        }, 5000);
    }
});