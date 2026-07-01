function updateThemeUI() {
    const isDark = document.documentElement.classList.contains('dark');
    const ball = document.getElementById('theme-ball');
    const labelDia = document.getElementById('label-dia');
    const labelNoche = document.getElementById('label-noche');
    
    if(ball) {
        ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';
    }

    if(labelDia && labelNoche) {
        if(isDark) {
            labelNoche.classList.add('text-volt');
            labelNoche.classList.remove('text-ink-500');
            labelDia.classList.add('text-ink-500');
            labelDia.classList.remove('text-volt');
        } else {
            labelDia.classList.add('text-volt');
            labelDia.classList.remove('text-ink-500');
            labelNoche.classList.add('text-ink-500');
            labelNoche.classList.remove('text-volt');
        }
    }
}

function toggleTheme(e) {
    if(e) e.stopPropagation();
    const html = document.documentElement;
    if (html.classList.contains('dark')) {
        html.classList.remove('dark');
        localStorage.setItem('theme', 'light');
    } else {
        html.classList.add('dark');
        localStorage.setItem('theme', 'dark');
    }
    updateThemeUI();
}

function toggleUserDropdown(e) { 
    if(e) e.stopPropagation(); 
    const d = document.getElementById('user-dropdown'); 
    const c = document.getElementById('categories-dropdown');
    if(c) c.classList.add('hidden');
    if(d) d.classList.toggle('hidden'); 
}

function toggleCategoriesDropdown(e) {
    if(e) e.stopPropagation();
    const d = document.getElementById('categories-dropdown');
    const u = document.getElementById('user-dropdown');
    if(u) u.classList.add('hidden');
    if(d) d.classList.toggle('hidden');
}

window.addEventListener('click', () => {
    const u = document.getElementById('user-dropdown');
    if (u && !u.classList.contains('hidden')) u.classList.add('hidden');
    const c = document.getElementById('categories-dropdown');
    if (c && !c.classList.contains('hidden')) c.classList.add('hidden');
});

function handleCheckout() { 
    if(!window.isLoggedIn) { 
        alert("Inicia sesión para finalizar tu compra."); 
        window.location.href = 'login.jsp'; 
        return false; 
    } 
    return true; 
}

function handleLiveSearch(val) {
    const q = val.toLowerCase().trim();
    const d = document.getElementById('search-results-dropdown');
    const l = document.getElementById('results-list');
    if (q.length < 2) { d.classList.add('hidden'); return; }
    
    const products_nav = window.navProducts || [];
    const f = products_nav.filter(p => p.nombre.toLowerCase().includes(q)).slice(0, 5);
    
    if (f.length > 0) {
        l.innerHTML = f.map(p => `
            <div class="px-4 py-3 hover:bg-ink-700 cursor-pointer transition-colors flex items-center gap-3" onclick="location.href='productos?id=${p.id}'">
                <div class="w-8 h-8 bg-ink-900 rounded flex items-center justify-center overflow-hidden font-bold text-ink-500">
                    ${p.imagen ? `<img src="img/${p.imagen}" class="w-full h-full object-cover">` : p.nombre.charAt(0)}
                </div>
                <div>
                    <div class="text-sm font-medium text-ink-50">${p.nombre}</div>
                    <div class="text-xs text-volt font-bold mt-0.5">S/ ${p.precio}</div>
                </div>
            </div>`).join('');
        d.classList.remove('hidden');
    } else { d.classList.add('hidden'); }
}

function selectSuggestion(name) { document.getElementById('nav-search').value = name; performSearch(); }

function performSearch() {
    const q = document.getElementById('nav-search').value.toLowerCase().trim();
    const cards = document.querySelectorAll('.product-card');
    if(cards.length > 0) {
        cards.forEach(c => {
            const n = c.getAttribute('data-name') || ""; const d = c.getAttribute('data-desc') || "";
            c.style.display = (n.includes(q) || d.includes(q)) ? 'block' : 'none';
        });
        const s = document.getElementById('search-status'); const t = document.getElementById('search-term');
        if(s) s.classList.toggle('hidden', q === ''); if(t) t.innerText = q;
        const carousel = document.getElementById('carousel-section');
        const title = document.getElementById('products-title');
        if(carousel) carousel.classList.toggle('hidden', q !== '');
        if(title) title.classList.toggle('hidden', q !== '');
    } else if(q !== "") { window.location.href = 'productos?search=' + encodeURIComponent(q); }
    document.getElementById('search-results-dropdown').classList.add('hidden');
}

function addToCart(id) {
    fetch('carrito?accion=agregar&id=' + id)
    .then(res => res.json())
    .then(data => {
        if(data.status === 'ok') {
            const item = data.item;
            showToast(`¡${item.nombre} agregado!`);
            let row = document.querySelector(`.sidebar-cart-item[data-prod-id="${item.idProducto}"]`);
            if (row) {
                const select = row.querySelector('select');
                select.value = item.cantidad;
                const cb = row.querySelector('.sidebar-item-checkbox');
                if(!cb.checked) { cb.checked = true; syncSidebarSelection(item.id, true); }
                const subElem = row.querySelector('.sidebar-item-subtotal');
                subElem.dataset.subtotal = item.subtotal;
                subElem.textContent = 'S/ ' + item.subtotal.toFixed(2);
            } else {
                const container = document.getElementById('sidebar-items-container');
                const stockMax = Math.min(item.stock || 10, 10);
                const imgHtml = item.imagen ? `<img src="img/${item.imagen}" class="w-full h-full object-cover">` : item.nombre.charAt(0);
                const html = `
                    <div class="sidebar-cart-item flex gap-3 items-start border-b border-ink-700 pb-3" data-prod-id="${item.idProducto}">
                        <input type="checkbox" class="sidebar-item-checkbox w-4 h-4 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt mt-1" checked onchange="updateSidebarTotal()">
                        <div class="w-12 h-12 bg-ink-700 rounded-xl flex items-center justify-center flex-shrink-0 font-display text-xl text-ink-500 overflow-hidden select-none mt-1">${imgHtml}</div>
                        <div class="flex-1 min-w-0">
                            <div class="flex justify-between items-start gap-2">
                                <div class="text-sm font-bold truncate text-ink-50">${item.nombre}</div>
                                <button onclick="deleteSidebarItem(this, '${item.id}')" class="text-ink-500 hover:text-red-400 transition-colors"><svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" /></svg></button>
                            </div>
                            <div class="flex items-center justify-between mt-2">
                                <select onchange="updateSidebarQty(this, '${item.id}', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-[10px] rounded px-1 py-0.5 focus:border-volt outline-none">
                                    ${Array.from({length: stockMax}, (_, i) => i + 1).map(num => `<option value="${num}" ${num === item.cantidad ? 'selected' : ''}>${num} u.</option>`).join('')}
                                </select>
                                <div class="text-volt font-bold text-sm sidebar-item-subtotal" data-price="${item.precio}" data-subtotal="${item.subtotal}">S/ ${item.subtotal.toFixed(2)}</div>
                            </div>
                        </div>
                    </div>`;
                container.insertAdjacentHTML('afterbegin', html);
            }
            updateSidebarTotal();
            document.getElementById('cart-sidebar').classList.add('open');
        }
    });
}

function showToast(message) {
    const toast = document.createElement('div');
    toast.className = 'fixed bottom-24 left-6 bg-volt text-ink-950 px-6 py-3 rounded-2xl font-bold shadow-2xl z-50 animate-slide-in';
    toast.innerText = message;
    document.body.appendChild(toast);
    setTimeout(() => toast.remove(), 3000);
}

function updateSidebarTotal() {
    const items = document.querySelectorAll('.sidebar-cart-item');
    let total = 0; let count = 0;
    items.forEach(item => {
        const cb = item.querySelector('.sidebar-item-checkbox');
        if (cb.checked) { total += parseFloat(item.querySelector('.sidebar-item-subtotal').dataset.subtotal); }
        count++;
    });
    const totalElem = document.getElementById('sidebar-total-val');
    if(totalElem) totalElem.textContent = 'S/ ' + total.toFixed(2);
    const badge = document.getElementById('cart-count-badge');
    if(badge) { badge.textContent = count; badge.classList.toggle('hidden', count === 0); }
}

function updateSidebarQty(select, id, val) {
    fetch('carrito?accion=actualizar&id=' + id + '&cantidad=' + val)
    .then(res => res.text()).then(data => {
        if(data.trim() === 'ok') {
            const row = select.closest('.sidebar-cart-item');
            const subElem = row.querySelector('.sidebar-item-subtotal');
            const price = parseFloat(subElem.dataset.price);
            const newSub = price * parseInt(val);
            subElem.dataset.subtotal = newSub;
            subElem.textContent = 'S/ ' + newSub.toFixed(2);
            updateSidebarTotal();
        }
    });
}

function deleteSidebarItem(btn, id) {
    fetch('carrito?accion=eliminar&id=' + id + '&ajax=true')
    .then(res => res.text()).then(data => {
        if(data.trim() === 'ok') { btn.closest('.sidebar-cart-item').remove(); updateSidebarTotal(); }
    });
}

function syncSidebarSelection(id, estado) {
    fetch('carrito?accion=seleccionar&id=' + id + '&estado=' + estado).then(() => updateSidebarTotal());
}

function updateQty(id, val) { fetch('carrito?accion=actualizar&id=' + id + '&cantidad=' + val).then(() => location.reload()); }

document.addEventListener('DOMContentLoaded', () => {
    updateSidebarTotal();
    updateThemeUI();
});