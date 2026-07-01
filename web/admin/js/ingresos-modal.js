(function() {
    const modal = document.getElementById('modal-ingreso');
    const form = document.getElementById('form-ingreso');
    let guardadoExitoso = false;
    let cachedData = {}; // Variable para almacenar los datos del modal

    // Esta función será llamada desde ingresos.jsp cuando los datos estén listos
    window.initializeModal = function(data) {
        cachedData = data;
        document.getElementById('btn-abrir-modal')?.addEventListener('click', prepararModal);
    };

    function prepararModal() {
        form.reset();
        guardadoExitoso = false;

        const prodSelect = form.querySelector('select[name="id_producto"]');
        prodSelect.innerHTML = '<option value="" disabled selected>Seleccione un producto...</option>' 
            + (cachedData.productos || []).map(p => `<option value="${p.id}">${p.nombre} (Stock: ${p.stock})</option>`).join('');

        const provSelect = form.querySelector('select[name="id_proveedor"]');
        provSelect.innerHTML = '<option value="" disabled selected>Seleccione un proveedor...</option>'
            + (cachedData.proveedores || []).map(p => `<option value="${p.id}">${p.nombre}</option>`).join('');

        modal.classList.remove('hidden');
    }

    window.cerrarModalIngreso = function() {
        modal?.classList.add('hidden');
        if (guardadoExitoso) {
            window.location.reload();
        }
    };

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        
        const submitButton = form.querySelector('button[type="submit"]');
        const buttonSpan = submitButton.querySelector('span');
        const originalButtonText = buttonSpan.textContent;

        const formData = new FormData(form);
        submitButton.disabled = true;
        buttonSpan.textContent = 'GUARDANDO...';

        try {
            const response = await fetch('admin', { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                guardadoExitoso = true;
                // Reseteamos el formulario para permitir registros múltiples sin cerrar
                form.reset();
            } else {
                showToast(result.message, 'error');
            }
        } catch (error) {
            showToast('Error de conexión. No se pudo procesar la solicitud.', 'error');
        } finally {
            submitButton.disabled = false;
            buttonSpan.textContent = originalButtonText;
        }
    });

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
        setTimeout(() => {
            toast.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(20px)';
            setTimeout(() => toast.remove(), 500);
        }, 5000);
    }
})();