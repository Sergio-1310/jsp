async function openEditModal(id) {
    try {
        const res = await fetch(`pedidos?accion=obtenerComentarioAjax&id=${id}`);
        if (!res.ok) throw new Error('No se pudo obtener la reseña (HTTP ' + res.status + ')');
        const data = await res.json();
        if (!data.id) throw new Error('La reseña no fue encontrada');
        document.getElementById('edit-comment-id').value = data.id || '';
        document.getElementById('edit-asunto').value = data.asunto || '';
        document.getElementById('edit-descripcion').value = data.descripcion || '';
        document.getElementById('edit-modal').classList.remove('hidden');
        document.getElementById('edit-modal').classList.add('flex');
    } catch (err) {
        alert('Error cargando reseña: ' + err.message);
    }
}

function closeEditModal() {
    document.getElementById('edit-modal').classList.add('hidden');
    document.getElementById('edit-modal').classList.remove('flex');
}

async function submitEdit() {
    const id = document.getElementById('edit-comment-id').value;
    const asunto = document.getElementById('edit-asunto').value.trim();
    const descripcion = document.getElementById('edit-descripcion').value.trim();
    if (!id || !asunto || !descripcion) {
        alert('Completa asunto y descripción');
        return;
    }
    const params = new URLSearchParams();
    params.append('accion', 'editarComentarioAjax');
    params.append('id', id);
    params.append('asunto', asunto);
    params.append('descripcion', descripcion);
    try {
        const res = await fetch('pedidos', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        if (!res.ok) throw new Error('Respuesta del servidor: ' + res.status);
        const data = await res.json();
        if (data.status === 'ok') {
            alert(data.message);
            closeEditModal();
            location.reload();
        } else {
            alert(data.message || 'No se pudo actualizar');
        }
    } catch (err) {
        alert('Error en servidor: ' + err.message);
    }
}
