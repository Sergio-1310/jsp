document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('checkoutForm');

    if (form) {
        form.addEventListener('submit', (e) => {
            // Buscamos los radios seleccionados en el DOM (están fuera del form)
            const dir = document.querySelector('input[name="idDireccion"]:checked');
            const pay = document.querySelector('input[name="idMetodoPago"]:checked');

            if (!dir) {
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
            document.getElementById('idDireccionFinal').value = dir.value;
            document.getElementById('idMetodoPagoFinal').value = pay.value;
        });
    }
});