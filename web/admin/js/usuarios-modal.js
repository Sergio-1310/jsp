document.addEventListener('DOMContentLoaded', () => {
    const modal = document.getElementById('modal-nuevo-usuario');
    const modalTitle = document.getElementById('modal-title-accion');
    const modalButtonText = document.getElementById('modal-button-text');
    const form = document.getElementById('form-nuevo-usuario');
    let usuarioGuardadoExitosamente = false;

    const rolSelector = document.getElementById('rol-selector');
    const rolSeleccionado = document.getElementById('rol-seleccionado');
    const rolOptions = document.getElementById('rol-options');
    const rolHidden = document.getElementById('rol-hidden');

    document.getElementById('btn-abrir-modal')?.addEventListener('click', () => prepararModal('new'));

    if (rolSelector) {
        rolSelector.addEventListener('click', () => {
            rolOptions?.classList.toggle('hidden');
        });
    }

    if (rolOptions) {
        rolOptions.querySelectorAll('button[data-rol]').forEach(option => {
            option.addEventListener('click', () => {
                const rol = option.getAttribute('data-rol');
                if (!rol) return;
                if (rolSeleccionado) rolSeleccionado.textContent = rol;
                if (rolHidden) rolHidden.value = rol;
                rolOptions.classList.add('hidden');
            });
        });
    }

    document.addEventListener('click', (e) => {
        if (!rolSelector || !rolOptions) return;
        if (rolSelector.contains(e.target) || rolOptions.contains(e.target)) return;
        rolOptions.classList.add('hidden');
    });

    async function prepararModal(modo, idUsuario = null) {
        form.reset();
        form.querySelector('input[name="modo"]').value = modo;
        usuarioGuardadoExitosamente = false;
        
        const passInput = form.querySelector('input[name="contrasena"]');

        try {
            if (modo === 'new') {
                modalTitle.textContent = 'Registrar';
                modalButtonText.textContent = 'Registrar Usuario';
                form.querySelector('input[name="id"]').value = '';
                passInput.required = true;
                passInput.placeholder = "Contraseña requerida";
            } else {
                modalTitle.textContent = 'Editar';
                modalButtonText.textContent = 'Actualizar Usuario';
                passInput.required = false;
                passInput.placeholder = "Dejar en blanco para no cambiar";

                const response = await fetch(`admin?accion=obtenerUsuarioJson&id=${idUsuario}`);
                const u = await response.json();

                form.querySelector('input[name="id"]').value = u.id;
                form.querySelector('input[name="nombre"]').value = u.nombre;
                form.querySelector('input[name="apellido"]').value = u.apellido;
                form.querySelector('input[name="dni"]').value = u.dni;
                form.querySelector('input[name="telefono"]').value = u.telefono;
                form.querySelector('input[name="email"]').value = u.email;
                if (rolSeleccionado) rolSeleccionado.textContent = u.rol;
                if (rolHidden) rolHidden.value = u.rol;
            }
            modal.classList.remove('hidden');
        } catch (error) {
            console.error('Error al preparar el modal de usuario:', error);
            alert('No se pudo abrir el formulario. Inténtalo de nuevo.');
        }
    }

    window.cerrarModalNuevoUsuario = function() {
        modal?.classList.add('hidden');
        if (usuarioGuardadoExitosamente) {
            // Solo recargamos si es un usuario nuevo, para que aparezca en la lista.
            const modo = form.querySelector('input[name="modo"]').value;
            if (modo === 'new') {
                window.location.reload();
            }
        }
    }

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        const modo = form.querySelector('input[name="modo"]').value;
        const buttonText = (modo === 'new') ? 'Registrar Usuario' : 'Actualizar Usuario';

        const formData = new FormData(form);
        const submitButton = form.querySelector('button[type="submit"]');
        submitButton.disabled = true;
        submitButton.querySelector('span').textContent = 'GUARDANDO...';

        try {
            const response = await fetch('admin', { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                usuarioGuardadoExitosamente = true;
                if (modo === 'new') {
                    // Limpia el formulario para un posible nuevo registro, no cierra el modal.
                    form.reset();
                } else {
                    actualizarFilaUsuario(result.usuario);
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

    window.abrirModalEditarUsuario = (id) => {
        prepararModal('edit', id);
    };

    function actualizarFilaUsuario(usuario) {
        // Esta función es opcional pero mejora mucho la experiencia de usuario.
        // Busca la fila del usuario en la tabla y actualiza sus datos sin recargar la página.
        const fila = document.querySelector(`button[onclick="abrirModalEditarUsuario('${usuario.id}')"]`).closest('tr');
        if (!fila) return;

        fila.cells[0].querySelector('div:first-child').textContent = `${usuario.nombre} ${usuario.apellido}`;
        fila.cells[0].querySelector('div:last-child').textContent = `DNI: ${usuario.dni}`;

        fila.cells[1].querySelector('div:first-child').textContent = usuario.email;
        fila.cells[1].querySelector('div:last-child').textContent = usuario.telefono;

        const rolSpan = fila.cells[2].querySelector('span');
        rolSpan.textContent = usuario.rol;
        rolSpan.className = 'px-3 py-1 rounded-lg text-xs font-bold ';
        if (usuario.rol === 'ADMIN') rolSpan.className += 'bg-volt/20 text-volt';
        else if (usuario.rol === 'EMPLEADO') rolSpan.className += 'bg-cyan-500/20 text-cyan-400';
        else rolSpan.className += 'bg-ink-700 text-ink-300';

        // Podrías también actualizar el estado si lo manejas dinámicamente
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