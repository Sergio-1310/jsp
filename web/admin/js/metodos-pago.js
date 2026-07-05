document.addEventListener('DOMContentLoaded', () => {
    const modal = document.getElementById('modal-metodo');
    const form = document.getElementById('form-metodo');
    const modalTitle = document.getElementById('modal-title-accion');
    const modalButtonText = document.getElementById('modal-button-text');
    const formIdInput = document.getElementById('form-id-metodo');
    const formNombreInput = document.getElementById('form-nombre-metodo');
    let guardadoExitoso = false;

    // Abrir modal para NUEVO método
    document.getElementById('btn-abrir-modal')?.addEventListener('click', () => {
        guardadoExitoso = false;
        form.reset();
        form.querySelector('input[name="modo"]').value = 'new';
        formIdInput.value = '';
        modalTitle.textContent = 'Registrar';
        modalButtonText.textContent = 'Guardar Método';
        modal.classList.remove('hidden');
    });

    // Abrir modal para EDITAR método
    window.abrirModalEditarMetodo = async (id) => {
        guardadoExitoso = false;
        form.reset();
        form.querySelector('input[name="modo"]').value = 'edit';
        modalTitle.textContent = 'Editar';
        modalButtonText.textContent = 'Actualizar Método';

        try {
            const response = await fetch(`admin?accion=obtenerMetodoPagoJson&id=${id}`);
            const data = await response.json();
            formIdInput.value = data.id;
            formNombreInput.value = data.nombre;
            modal.classList.remove('hidden');
        } catch (error) {
            showToast('No se pudieron cargar los datos del método de pago.', 'error');
        }
    };

    // Cerrar modal
    window.cerrarModalMetodo = () => {
        modal.classList.add('hidden');
        if (guardadoExitoso) {
            window.location.reload();
        }
    };

    // Enviar formulario (Crear/Editar)
    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        const submitButton = form.querySelector('button[type="submit"]');
        const originalButtonText = modalButtonText.textContent;
        submitButton.disabled = true;
        modalButtonText.textContent = 'GUARDANDO...';

        try {
            const formData = new FormData(form);
            const response = await fetch('admin', { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                guardadoExitoso = true;
                setTimeout(() => cerrarModalMetodo(), 1500);
            } else {
                showToast(result.message, 'error');
            }
        } catch (error) {
            showToast('Error de conexión. No se pudo procesar la solicitud.', 'error');
        } finally {
            submitButton.disabled = false;
            modalButtonText.textContent = originalButtonText;
        }
    });

    // Eliminar método
    window.eliminarMetodo = (id) => {
        if (!confirm('¿Estás seguro de que deseas ELIMINAR este método de pago? Esta acción no se puede deshacer.')) return;

        fetch(`admin?accion=eliminarMetodoPagoAjax&id=${id}`)
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    showToast(data.message, 'ok');
                    const filaParaEliminar = document.querySelector(`button[onclick="eliminarMetodo('${id}')"]`).closest('tr');
                    if (filaParaEliminar) {
                        filaParaEliminar.style.transition = 'opacity 0.5s, transform 0.5s';
                        filaParaEliminar.style.opacity = '0';
                        filaParaEliminar.style.transform = 'translateX(20px)';
                        setTimeout(() => filaParaEliminar.remove(), 500);
                    }
                } else {
                    showToast(data.message, 'error');
                }
            });
    };

    // Función para mostrar notificaciones (toast)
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
