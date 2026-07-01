async function openOrderModal(orderId) {
    try {
        const res = await fetch(`pedidos?accion=obtenerPedidoAjax&id=${orderId}`);
        if (!res.ok) throw new Error('No se pudo obtener el pedido');
        const data = await res.json();
        document.getElementById('modal-order-id').textContent = `#${data.id}`;
        const content = document.getElementById('modal-order-content');
        content.innerHTML = '';
        (data.detalles || []).forEach(d => {
            const row = document.createElement('div');
            row.className = 'flex justify-between items-center bg-ink-700/30 p-4 rounded-2xl border border-ink-700';
            row.innerHTML = `
                <div>
                    <div class="text-ink-100 text-sm font-medium">${d.nombre} <span class="text-ink-500 ml-2">x${d.cantidad}</span></div>
                    <div class="text-ink-300 text-xs">S/ ${(d.precio * d.cantidad).toFixed(2)}</div>
                </div>
                <div class="flex items-center gap-2">
                    <button class="px-3 py-1 text-xs rounded-full border border-ink-600" onclick="showReviewForm('${d.id}', '${escapeHtml(d.nombre)}')">Dejar reseña</button>
                </div>
            `;
            content.appendChild(row);
        });
        document.getElementById('order-modal').classList.remove('hidden');
        document.getElementById('order-modal').classList.add('flex');
        hideReviewForm();
    } catch (err) {
        alert('Error cargando pedido: ' + err.message);
    }
}

function closeOrderModal() {
    document.getElementById('order-modal').classList.add('hidden');
    document.getElementById('order-modal').classList.remove('flex');
}

function showReviewForm(pedidoDetalleId, productName) {
    document.getElementById('modal-pedido-detalle-id').value = pedidoDetalleId;
    document.getElementById('modal-product-name').textContent = productName;
    document.getElementById('modal-review-form').classList.remove('hidden');
}

function hideReviewForm() {
    document.getElementById('modal-review-form').classList.add('hidden');
    document.getElementById('modal-asunto').value = '';
    document.getElementById('modal-descripcion').value = '';
    document.getElementById('modal-pedido-detalle-id').value = '';
}

async function submitReview() {
    const id_det = document.getElementById('modal-pedido-detalle-id').value;
    const asunto = document.getElementById('modal-asunto').value.trim();
    const descripcion = document.getElementById('modal-descripcion').value.trim();
    if (!id_det || !asunto || !descripcion) {
        alert('Completa asunto y descripción');
        return;
    }
    const params = new URLSearchParams();
    params.append('accion', 'crearComentarioAjax');
    params.append('id_pedido_detalle', id_det);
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
            hideReviewForm();
            closeOrderModal();
            // Optionally refresh page to show new state
            location.reload();
        } else {
            alert(data.message || 'Error al enviar reseña');
        }
    } catch (err) {
        alert('Error en servidor: ' + err.message);
    }
}

function escapeHtml(str) {
    return str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#039;');
}
