document.addEventListener('DOMContentLoaded', () => {
    // Confirmación para eliminar dirección
    document.body.addEventListener('click', (event) => {
        if (event.target && event.target.classList.contains('delete-direction-btn')) {
            if (!confirm('¿Estás seguro de que quieres eliminar esta dirección?')) {
                event.preventDefault();
            }
        }
    });

    // Modal editar dirección
    const modal = document.getElementById('edit-direction-modal');
    const closeBtn = document.getElementById('edit-direction-close');
    const idInput = document.getElementById('edit-direction-id');
    const direccionInput = document.getElementById('edit-direction-direccion');
    const ciudadInput = document.getElementById('edit-direction-ciudad');
    const referenciaInput = document.getElementById('edit-direction-referencia');

    function openModalFromButton(btn) {
        idInput.value = btn.dataset.id || '';
        direccionInput.value = btn.dataset.direccion || '';
        ciudadInput.value = btn.dataset.ciudad || '';
        referenciaInput.value = btn.dataset.referencia || '';

        modal.classList.remove('hidden');
        modal.classList.add('flex');
        modal.classList.add('items-center');
        modal.classList.add('justify-center');
    }

    function closeModal() {
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    }

    document.body.addEventListener('click', (event) => {
        const btn = event.target && event.target.closest && event.target.closest('.edit-direction-btn');
        if (btn) {
            openModalFromButton(btn);
        }
    });

    if (closeBtn) {
        closeBtn.addEventListener('click', closeModal);
    }

    if (modal) {
        modal.addEventListener('click', (e) => {
            if (e.target === modal) closeModal();
        });
    }
});

