document.addEventListener('DOMContentLoaded', () => {
    const modal = document.getElementById('modal-proveedor');
    const modalTitle = document.getElementById('modal-title-accion');
    const modalButtonText = document.getElementById('modal-button-text');
    const form = document.getElementById('form-proveedor');
    let guardadoExitoso = false;

    document.getElementById('btn-abrir-modal')?.addEventListener('click', () => prepararModal('new'));

    async function prepararModal(modo, idProveedor = null) {
        form.reset();
        form.querySelector('input[name="modo"]').value = modo;
        guardadoExitoso = false;

        try {
            if (modo === 'new') {
                modalTitle.textContent = 'Registrar';
                modalButtonText.textContent = 'Registrar Proveedor';
                
                const response = await fetch('admin?accion=proximoIdProveedor');
                const proximoId = await response.text();
                form.querySelector('#form-id-proveedor').value = proximoId;

            } else {
                modalTitle.textContent = 'Editar';
                modalButtonText.textContent = 'Actualizar Proveedor';

                const response = await fetch(`admin?accion=obtenerProveedorJson&id=${idProveedor}`);
                const p = await response.json();

                form.querySelector('input[name="id"]').value = p.id;
                form.querySelector('input[name="nombre"]').value = p.nombre;
                form.querySelector('input[name="contacto"]').value = p.contacto;
                form.querySelector('input[name="telefono"]').value = p.telefono;
                form.querySelector('input[name="email"]').value = p.email;
            }
            modal.classList.remove('hidden');
        } catch (error) {
            console.error('Error al preparar el modal de proveedor:', error);
            alert('No se pudo abrir el formulario. Inténtalo de nuevo.');
        }
    }

    window.cerrarModalProveedor = function() {
        modal?.classList.add('hidden');
        if (guardadoExitoso) {
            window.location.reload();
        }
    }

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        const modo = form.querySelector('input[name="modo"]').value;
        const buttonText = (modo === 'new') ? 'Registrar Proveedor' : 'Actualizar Proveedor';

        const formData = new FormData(form);
        const submitButton = form.querySelector('button[type="submit"]');
        submitButton.disabled = true;
        submitButton.querySelector('span').textContent = 'GUARDANDO...';

        try {
            const response = await fetch('admin', { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                guardadoExitoso = true;
                if (modo === 'new') {
                    form.reset();
                    const proximoIdResponse = await fetch('admin?accion=proximoIdProveedor');
                    form.querySelector('#form-id-proveedor').value = await proximoIdResponse.text();
                } else {
                    actualizarFilaProveedor(result.proveedor);
                }
            } else {
                showToast(result.message, 'error');
            }
        } catch (error) {
            showToast('Error de conexión. No se pudo procesar la solicitud.', 'error');
        } finally {
            submitButton.disabled = false;
            submitButton.querySelector('span').textContent = buttonText;
        }
    });

    window.abrirModalEditarProveedor = (id) => {
        prepararModal('edit', id);
    };

    function actualizarFilaProveedor(proveedor) {
        const fila = document.querySelector(`button[onclick="abrirModalEditarProveedor('${proveedor.id}')"]`).closest('tr');
        if (!fila) return;

        fila.cells[0].querySelector('div:first-child').textContent = proveedor.nombre;
        fila.cells[1].querySelector('div:first-child').textContent = proveedor.contacto;
        fila.cells[1].querySelector('div:last-child').textContent = `${proveedor.email} | ${proveedor.telefono}`;
    }

    function showToast(message, type = 'ok') {
        const container = document.getElementById('toast-container');
        if (!container) return;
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