document.addEventListener('DOMContentLoaded', function () {
    const modal = document.getElementById('modal-metodo');
    const btnAbrir = document.getElementById('btn-abrir-modal');
    const form = document.getElementById('form-metodo');
    const title = document.getElementById('modal-title-accion');
    const btnText = document.getElementById('modal-button-text');
    const inputId = document.getElementById('form-id-metodo');
    const inputNombre = document.getElementById('form-nombre-metodo');

    btnAbrir.addEventListener('click', function () {
        abrirModalMetodo('new');
    });

    form.addEventListener('submit', function (e) {
        e.preventDefault();
        const formData = new FormData(form);

        fetch('admin', {
            method: 'POST',
            body: formData
        })
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    window.location.reload();
                } else {
                    alert(data.message || 'Error al guardar el método de pago.');
                }
            });
    });

    window.abrirModalEditarMetodo = function (id) {
        fetch(`admin?accion=obtenerMetodoPagoJson&id=${id}`)
            .then(response => response.json())
            .then(data => {
                abrirModalMetodo('edit');
                inputId.value = data.id;
                inputNombre.value = data.nombre;
            });
    };

    function abrirModalMetodo(modo) {
        modal.classList.remove('hidden');
        modal.classList.add('flex');
        title.textContent = modo === 'edit' ? 'Editar' : 'Registrar';
        btnText.textContent = modo === 'edit' ? 'Actualizar Método' : 'Guardar Método';
        form.querySelector('input[name="modo"]').value = modo;
        if (modo === 'new') {
            inputId.value = '';
            inputNombre.value = '';
        }
    }

    window.cerrarModalMetodo = function () {
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    };
});
