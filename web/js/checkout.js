document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('checkoutForm');

    if (form) {
        form.addEventListener('submit', (e) => {
            // Buscamos el valor de la dirección del input oculto actualizado por el modal
            const dirId = document.getElementById('idDireccionActual').value;
            const pay = document.querySelector('input[name="idMetodoPago"]:checked');

            if (!dirId) {
                e.preventDefault();
                alert("Por favor, selecciona una dirección de envío.");
                return;
            }
            if (!pay) {
                e.preventDefault();
                alert("Por favor, selecciona un método de pago.");
                return;
            }

            // Asignamos los valores a los campos ocultos que SÍ están dentro del form
            document.getElementById('idDireccionFinal').value = dirId;
            document.getElementById('idMetodoPagoFinal').value = pay.value;
        });
    }
});

window.openModal = function(id) {
    const m = document.getElementById(id);
    if (m) {
        m.classList.remove('hidden');
        m.classList.add('flex');
    }
};

window.closeModal = function(id) {
    const m = document.getElementById(id);
    if (m) {
        m.classList.add('hidden');
        m.classList.remove('flex');
    }
};

window.selectAddress = function(id, text, city) {
    document.getElementById('idDireccionActual').value = id;
    document.getElementById('selected-address-text').innerText = text;
    document.getElementById('selected-address-city').innerText = city;
    closeModal('modal-addresses');
};