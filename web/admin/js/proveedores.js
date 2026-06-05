window.openProvModal = function(mode, data = null) {
    const modal = document.getElementById('modal-prov');
    const title = document.getElementById('prov-modal-title');
    const inputId = document.getElementById('prov-id');
    const inputNombre = document.getElementById('prov-nombre');
    const inputContacto = document.getElementById('prov-contacto');
    const inputTelefono = document.getElementById('prov-telefono');
    const inputEmail = document.getElementById('prov-email');
    const inputModo = document.getElementById('prov-modo');

    if (mode === 'editar') {
        title.innerText = 'Editar Proveedor';
        inputId.value = data.id;
        inputNombre.value = data.nombre;
        inputContacto.value = data.contacto;
        inputTelefono.value = data.telefono;
        inputEmail.value = data.email;
        inputModo.value = 'edit';
    } else {
        title.innerText = 'Nuevo Proveedor';
        inputId.value = data.id;
        inputNombre.value = '';
        inputContacto.value = '';
        inputTelefono.value = '';
        inputEmail.value = '';
        inputModo.value = 'nuevo';
    }

    modal.classList.remove('hidden');
    modal.classList.add('flex');
};

window.closeModal = function(id) {
    const m = document.getElementById(id);
    if(m) {
        m.classList.add('hidden');
        m.classList.remove('flex');
    }
};