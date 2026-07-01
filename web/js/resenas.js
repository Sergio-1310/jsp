async function openEditComentario(comentarioId) {
    try {
        if (!comentarioId) return;
        // Cargar reseña para editar
        const params = new URLSearchParams();
        params.append('accion', 'obtenerComentarioAjax');
        params.append('id', comentarioId);

        const res = await fetch('pedidos', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        if (!res.ok) throw new Error('No se pudo obtener la reseña');

        const data = await res.json();
        if (!data || !data.id) {
            alert('No se pudo cargar la reseña');
            return;
        }

        const modal = document.getElementById('review-edit-modal');
        if (!modal) {
            alert('No hay modal de edición configurado (id=review-edit-modal).');
            return;
        }

        const asunto = document.getElementById('modal-edit-asunto');
        const descripcion = document.getElementById('modal-edit-descripcion');
        const inputId = document.getElementById('modal-edit-id');
        if (asunto) asunto.value = data.asunto || '';
        if (descripcion) descripcion.value = data.descripcion || '';
        if (inputId) inputId.value = data.id;

        modal.classList.remove('hidden');
        modal.classList.add('flex');
    } catch (err) {
        alert('Error abriendo edición: ' + err.message);
    }
}

async function submitEditComentario() {
    try {
        const id = document.getElementById('modal-edit-id')?.value;
        const asunto = document.getElementById('modal-edit-asunto')?.value?.trim();
        const descripcion = document.getElementById('modal-edit-descripcion')?.value?.trim();

        if (!id) {
            alert('ID de reseña inválido');
            return;
        }
        if (!asunto || !descripcion) {
            alert('Completa asunto y descripción');
            return;
        }

        const params = new URLSearchParams();
        params.append('accion', 'editarComentarioAjax');
        params.append('id', id);
        params.append('asunto', asunto);
        params.append('descripcion', descripcion);

        const res = await fetch('pedidos', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });

        if (!res.ok) throw new Error('Respuesta del servidor: ' + res.status);
        const data = await res.json();

        if (data.status === 'ok') {
            alert(data.message || 'Reseña actualizada');
            const modal = document.getElementById('review-edit-modal');
            if (modal) {
                modal.classList.add('hidden');
                modal.classList.remove('flex');
            }
            location.reload();
        } else {
            alert(data.message || 'Error al actualizar reseña');
        }
    } catch (err) {
        alert('Error guardando edición: ' + err.message);
    }
}


