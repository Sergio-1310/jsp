function openCatModal(modo, data = {}) {
    const modal = document.getElementById('modal-cat');
    const title = document.getElementById('cat-modal-title');
    const inputModo = document.getElementById('cat-modo');
    const inputId = document.getElementById('cat-id');
    const inputNombre = document.getElementById('cat-nombre');

    if (modo === 'nuevo') {
        title.innerText = 'Nueva Categoría';
        inputModo.value = 'nuevo';
        // Aquí asignamos el ID que viene desde el servidor (${proximoId})
        inputId.value = data.id || ''; 
        inputNombre.value = '';
    } else {
        title.innerText = 'Editar Categoría';
        inputModo.value = 'edit';
        inputId.value = data.id || '';
        inputNombre.value = data.nombre || '';
    }

    modal.classList.remove('hidden');
    modal.classList.add('flex');
}

function deleteCat(id) {
    if (confirm('¿Estás seguro de que deseas eliminar esta categoría? Si tiene productos asociados, la operación podría fallar.')) {
        window.location.href = `admin?accion=eliminarCategoria&id=${id}`;
    }
}

function closeModal(id) {
    const modal = document.getElementById(id);
    if (modal) {
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    }
}

// Cerrar modal al hacer clic fuera
window.onclick = function(event) {
    const modal = document.getElementById('modal-cat');
    if (event.target === modal) closeModal('modal-cat');
};