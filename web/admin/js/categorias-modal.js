document.addEventListener('DOMContentLoaded', () => {
    const modal = document.getElementById('modal-categoria');
    const modalTitle = document.getElementById('modal-title-accion');
    const modalButtonText = document.getElementById('modal-button-text');
    const form = document.getElementById('form-categoria');
    let guardadoExitoso = false;

    document.getElementById('btn-abrir-modal')?.addEventListener('click', () => prepararModal('new'));

    async function prepararModal(modo, idCategoria = null) {
        form.reset();
        form.querySelector('input[name="modo"]').value = modo;
        guardadoExitoso = false;

        try {
            if (modo === 'new') {
                modalTitle.textContent = 'Registrar';
                modalButtonText.textContent = 'Registrar Categoría';
                // Pedimos el próximo ID al servidor
                const response = await fetch(`admin?accion=proximoIdCategoria`);
                const proximoId = await response.text();
                form.querySelector('input[name="id"]').value = proximoId;
            } else {
                modalTitle.textContent = 'Editar';
                modalButtonText.textContent = 'Actualizar Categoría';

                const response = await fetch(`admin?accion=obtenerCategoriaJson&id=${idCategoria}`);
                const cat = await response.json();

                form.querySelector('input[name="id"]').value = cat.id;
                form.querySelector('input[name="nombre"]').value = cat.nombre;
            }
            modal.classList.remove('hidden');
        } catch (error) {
            console.error('Error al preparar el modal de categoría:', error);
            alert('No se pudo abrir el formulario. Inténtalo de nuevo.');
        }
    }

    window.cerrarModalCategoria = function() {
        modal?.classList.add('hidden');
        if (guardadoExitoso) {
            window.location.reload();
        }
    }

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        const modo = form.querySelector('input[name="modo"]').value;
        const buttonText = (modo === 'new') ? 'Registrar Categoría' : 'Actualizar Categoría';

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
                    // Si es un registro nuevo, limpiamos el formulario y obtenemos el siguiente ID.
                    prepararModal('new');
                } else {
                    // Si es una edición, no hacemos nada, el usuario cierra el modal manualmente.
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

    window.abrirModalEditarCategoria = (id) => {
        prepararModal('edit', id);
    };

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