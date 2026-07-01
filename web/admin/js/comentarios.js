document.addEventListener('DOMContentLoaded', function () {
    const selectEstado = document.getElementById('select-estado');
    const inputBusqueda = document.getElementById('input-busqueda');
    const tableBody = document.getElementById('table-body');

    selectEstado.addEventListener('change', filtrarTabla);
    inputBusqueda.addEventListener('input', filtrarTabla);

    window.toggleComentario = function (id, estadoActual) {
        const nuevoEstado = estadoActual === 'ACTIVO' ? 'INACTIVO' : 'ACTIVO';
        fetch('admin', {
            method: 'POST',
            body: new URLSearchParams({
                accion: 'cambiarEstadoComentario',
                id: id,
                estado: nuevoEstado
            })
        })
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    window.location.reload();
                } else {
                    alert(data.message || 'Error al cambiar el estado del comentario.');
                }
            });
    };

    window.eliminarComentario = function (id) {
        if (!confirm('¿Seguro que deseas eliminar este comentario? Esta acción no se puede deshacer.')) return;
        fetch('admin', {
            method: 'POST',
            body: new URLSearchParams({
                accion: 'eliminarComentario',
                id: id
            })
        })
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    window.location.reload();
                } else {
                    alert(data.message || 'Error al eliminar el comentario.');
                }
            });
    };

    function filtrarTabla() {
        const filtro = selectEstado.value;
        const query = inputBusqueda.value.toLowerCase();
        const rows = tableBody.querySelectorAll('tr');
        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            const estado = row.querySelector('td:nth-child(6)').textContent.trim();
            const muestra = (filtro === '' || estado === filtro) && text.includes(query);
            row.style.display = muestra ? '' : 'none';
        });
    }
});
