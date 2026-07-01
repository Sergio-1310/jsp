document.addEventListener('DOMContentLoaded', function () {
    const modal = document.getElementById('modal-envio');
    const form = document.getElementById('form-envio');
    const selectEstado = document.getElementById('select-estado');
    const inputBusqueda = document.getElementById('input-busqueda');
    const tableBody = document.getElementById('table-body');
    const formIdEnvio = document.getElementById('form-id-envio');
    const formIdEnvioDisplay = document.getElementById('form-id-envio-display');
    const formIdPedidoDisplay = document.getElementById('form-id-pedido-display');
    const formEstadoEnvio = document.getElementById('form-estado-envio');

    window.abrirModalEditarEnvio = function (id) {
        fetch(`admin?accion=obtenerEnvioJson&id=${id}`)
            .then(response => response.json())
            .then(data => {
                modal.classList.remove('hidden');
                modal.classList.add('flex');
                formIdEnvio.value = data.id;
                formIdEnvioDisplay.value = data.id;
                formIdPedidoDisplay.value = data.idPedido;
                formEstadoEnvio.value = data.estado;
            });
    };

    form.addEventListener('submit', function (e) {
        e.preventDefault();
        const formData = new FormData(form);
        fetch('admin', { method: 'POST', body: formData })
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    window.location.reload();
                } else {
                    alert(data.message || 'Error al actualizar el estado del envío.');
                }
            });
    });

    selectEstado.addEventListener('change', filtrarTabla);
    inputBusqueda.addEventListener('input', filtrarTabla);

    function filtrarTabla() {
        const filtro = selectEstado.value;
        const query = inputBusqueda.value.toLowerCase();
        const rows = tableBody.querySelectorAll('tr');
        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            const estado = row.querySelector('td:nth-child(4)').textContent.trim();
            const muestra = (filtro === '' || estado === filtro) && text.includes(query);
            row.style.display = muestra ? '' : 'none';
        });
    }

    window.cerrarModalEnvio = function () {
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    };
});
