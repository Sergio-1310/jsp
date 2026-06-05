function openUserModal(modo, data = {}) {
    const modal = document.getElementById('modal-user');
    const title = document.getElementById('user-modal-title');
    const inputModo = document.getElementById('user-modo');
    const inputId = document.getElementById('user-id');
    const inputRol = document.getElementById('user-rol');
    const inputNombre = document.getElementById('user-nombre');
    const inputApellido = document.getElementById('user-apellido');
    const inputEmail = document.getElementById('user-email');
    const inputDni = document.getElementById('user-dni');
    const inputTel = document.getElementById('user-telefono');
    const divPass = document.getElementById('div-pass');

    if (modo === 'nuevo') {
        title.innerText = 'Nuevo Usuario';
        inputModo.value = 'nuevo';
        inputId.value = data.id || '';
        inputNombre.value = '';
        inputApellido.value = '';
        inputEmail.value = '';
        inputDni.value = '';
        inputTel.value = '';
        inputRol.value = 'CLIENTE';
        divPass.style.display = 'block';
    } else {
        title.innerText = 'Editar Usuario';
        inputModo.value = 'edit';
        inputId.value = data.id || '';
        inputNombre.value = data.nombre || '';
        inputApellido.value = data.apellido || '';
        inputEmail.value = data.email || '';
        inputDni.value = data.dni || '';
        inputTel.value = data.telefono || '';
        inputRol.value = data.rol || 'CLIENTE';
        divPass.style.display = 'none'; // No se permite editar contraseña desde aquí
    }

    modal.classList.remove('hidden');
    modal.classList.add('flex');
}

function deleteUser(id) {
    if (confirm('¿Eliminar permanentemente a este usuario? Esta acción no se puede deshacer.')) {
        window.location.href = `admin?accion=eliminarUsuario&id=${id}`;
    }
}

function closeModal(id) {
    const modal = document.getElementById(id);
    if (modal) {
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    }
}

window.onclick = function(event) {
    const modal = document.getElementById('modal-user');
    if (event.target === modal) closeModal('modal-user');
};