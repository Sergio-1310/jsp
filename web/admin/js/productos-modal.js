document.addEventListener('DOMContentLoaded', () => {
    // --- Lógica del Modal ---
    const modal = document.getElementById('modal-nuevo-producto');
    const modalTitle = document.getElementById('modal-title-accion');
    const modalButtonText = document.getElementById('modal-button-text');
    const form = document.getElementById('form-nuevo-producto');
    let productoGuardadoExitosamente = false;

    // Asignamos el evento al botón principal
    const openModalButton = document.getElementById('btn-abrir-modal');
    if (openModalButton) {
        openModalButton.addEventListener('click', () => prepararModal('new'));
    }

    async function prepararModal(modo, idProducto = null) {
        // Limpiar formulario y notificaciones previas
        form.reset();
        form.querySelector('input[name="modo"]').value = modo;
        // Habilitar campos que se deshabilitan en modo edición
        form.querySelectorAll('select, input').forEach(el => el.disabled = false);
        
        document.getElementById('modal-notification').classList.add('hidden');

        productoGuardadoExitosamente = false;

        // Cargar datos necesarios (ID, categorías, proveedores)
        try {
            const response = await fetch('admin?accion=datosParaModal');
            const data = await response.json();

            // Llenar selects
            const catSelect = form.querySelector('select[name="id_categoria"]');
            catSelect.innerHTML = data.categorias.map(c => `<option value="${c.id}">${c.nombre}</option>`).join('');

            const provSelect = form.querySelector('select[name="id_proveedor"]');
            provSelect.innerHTML = data.proveedores.map(p => `<option value="${p.id}">${p.nombre}</option>`).join('');

            if (modo === 'new') {
                modalTitle.textContent = 'Registrar';
                modalButtonText.textContent = 'Registrar Producto';
                document.getElementById('form-id-producto').value = data.proximoId;
                modal.classList.remove('hidden');
            } else {
                modalTitle.textContent = 'Editar';
                modalButtonText.textContent = 'Actualizar Producto';
                
                // Deshabilitar campos que no se editan
                document.getElementById('form-id-producto').classList.add('opacity-50', 'cursor-not-allowed');
                document.getElementById('form-id-producto').readOnly = true;
                provSelect.disabled = true;
                form.querySelector('input[name="precio_compra"]').disabled = true;
                form.querySelector('input[name="stock"]').disabled = true;

                // Cargar datos del producto a editar
                const prodResponse = await fetch(`admin?accion=obtenerProductoJson&id=${idProducto}`);
                const p = await prodResponse.json();

                form.querySelector('input[name="id"]').value = p.id;
                form.querySelector('input[name="nombre"]').value = p.nombre;
                form.querySelector('textarea[name="descripcion"]').value = p.descripcion;
                form.querySelector('input[name="precio"]').value = p.precio;
                form.querySelector('input[name="stock"]').value = p.stock;
                if (p.categoria) {
                    catSelect.value = p.categoria.id;
                }
                // El proveedor no se puede cambiar, pero podrías cargarlo si lo necesitaras

                modal.classList.remove('hidden');
            }
        } catch (error) {
            console.error('Error al cargar datos para el modal:', error);
            alert('No se pudo abrir el formulario. Inténtalo de nuevo.');
        }
    }

    window.cerrarModalNuevoProducto = function() {
        if (modal) modal.classList.add('hidden');
        if (productoGuardadoExitosamente) {
            // Recargamos la página para ver el nuevo producto en la lista
            window.location.href = 'admin?accion=productos&res=ok';
        }
    }

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        const modo = form.querySelector('input[name="modo"]').value;
        const buttonText = (modo === 'new') ? 'Registrar Producto' : 'Actualizar Producto';

        // Habilitar campos deshabilitados justo antes de enviar para que se incluyan en el FormData
        const disabledFields = form.querySelectorAll(':disabled');
        disabledFields.forEach(field => {
            field.disabled = false;
        });

        const formData = new FormData(form);
        const submitButton = form.querySelector('button[type="submit"]');
        submitButton.disabled = true;
        submitButton.textContent = 'GUARDANDO...';

        try {
            const response = await fetch('admin', { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                productoGuardadoExitosamente = true;
                if (modo === 'new') {
                    form.reset(); // Limpia el formulario para un posible nuevo registro
                    document.getElementById('form-id-producto').value = result.proximoId; // Pone el siguiente ID
                } else {
                    // Si se edita, no se resetea, solo se notifica.
                }
            } else {
                showToast(result.message, 'error');
            }
        } catch (error) {
            showToast('Error de conexión. No se pudo procesar la solicitud.', 'error');
        } finally {
            submitButton.disabled = false;
            modalButtonText.textContent = buttonText;
            // Volver a deshabilitar los campos si estábamos en modo edición
            if (modo === 'edit') {
                disabledFields.forEach(field => field.disabled = true);
                document.getElementById('form-id-producto').readOnly = true;
            }
        }
    });

    // Hacemos la función de abrir modal de edición accesible globalmente
    window.abrirModalEditarProducto = (id) => {
        prepararModal('edit', id);
    };

    function showToast(message, type = 'ok') {
        const container = document.getElementById('toast-container');
        const isOk = type === 'ok';
        const toast = document.createElement('div');
        toast.className = `flex items-center gap-4 p-5 rounded-[1.5rem] shadow-2xl border toast-anim z-50 
            ${isOk ? 'bg-volt text-ink-950 border-volt/40' : 'bg-red-500 text-white border-red-400 shadow-red-900/20'}`;
        
        toast.innerHTML = `
            <div class="w-10 h-10 rounded-full ${isOk ? 'bg-black/10' : 'bg-white/20'} flex items-center justify-center">
                <i class="fas ${isOk ? 'fa-check' : 'fa-triangle-exclamation'}"></i>
            </div>
            <div>
                <p class="font-display font-900 text-xs tracking-[0.2em] uppercase">${isOk ? '¡Éxito!' : '¡Error!'}</p>
                <p class="text-[11px] font-bold opacity-90 leading-tight">${message}</p>
            </div>`;

        container.appendChild(toast);
        setTimeout(() => toast.remove(), 5000);
    }
});
