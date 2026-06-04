function toggleAll(master) {
    const checkboxes = document.querySelectorAll('.item-checkbox');
    fetch('ControladorCarrito?accion=seleccionarTodo&estado=' + master.checked)
    .then(() => {
        checkboxes.forEach(cb => cb.checked = master.checked);
        updateSummary();
    });
}

function updateSummary() {
    const items = document.querySelectorAll('.cart-item');
    if (items.length === 0) {
        const container = document.querySelector('.lg\\:col-span-2 .space-y-3');
        if(container) container.innerHTML = '<div class="bg-ink-800 border border-ink-600 rounded-3xl p-20 text-center text-ink-400 italic">Tu carrito está vacío.</div>';
        const btnComprar = document.querySelector('button[name="accion"][value="comprar"]');
        if(btnComprar) btnComprar.disabled = true;
    }
    
    let count = 0;
    let total = 0;

    items.forEach(item => {
        const cb = item.querySelector('.item-checkbox');
        if (cb.checked) {
            count++;
            const subtotalVal = item.querySelector('.subtotal-val');
            if(subtotalVal) {
                const subtotal = parseFloat(subtotalVal.dataset.rawSubtotal);
                total += subtotal;
            }
        }
    });

    const countElem = document.getElementById('summary-count');
    const totalElem = document.getElementById('summary-total');
    if(countElem) countElem.textContent = count;
    if(totalElem) totalElem.textContent = 'S/ ' + total.toFixed(2);
}

function syncSelection(id, estado) {
    fetch('ControladorCarrito?accion=seleccionar&id=' + id + '&estado=' + estado)
    .then(() => updateSummary());
}

function updateQty(select, id, val) {
    fetch('ControladorCarrito?accion=actualizar&id=' + id + '&cantidad=' + val)
    .then(res => res.text()).then(data => {
        if(data.trim() === 'ok') {
            const row = select.closest('.cart-item');
            const price = parseFloat(row.dataset.price);
            const newSub = price * parseInt(val);
            const subElem = row.querySelector('.subtotal-val');
            subElem.dataset.rawSubtotal = newSub;
            subElem.textContent = 'S/ ' + newSub.toFixed(2);
            updateSummary();
        }
    });
}

function deleteItem(btn, id) {
    fetch('ControladorCarrito?accion=eliminar&id=' + id + '&ajax=true')
    .then(res => res.text()).then(data => {
        if(data.trim() === 'ok') {
            btn.closest('.cart-item').remove();
            updateSummary();
            
            const badge = document.getElementById('cart-count-badge');
            if(badge) {
                let currentCount = parseInt(badge.textContent) - 1;
                badge.textContent = currentCount;
                if(currentCount <= 0) badge.classList.add('hidden');
            }
        }
    });
}

// Inicializar resumen al cargar
window.addEventListener('load', updateSummary);