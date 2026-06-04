<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%
    Usuario user_nav = (Usuario) session.getAttribute("usuario");
    CarritoDAO cDao_nav = new CarritoDAO();
    ProductoDAO pDao_nav = new ProductoDAO();
    List<Producto> productos_nav = pDao_nav.listar();
    List<Categoria> categorias_nav = pDao_nav.listarCategorias();
    List<CarritoItem> cartItems_nav;
    if (user_nav != null) {
        cartItems_nav = cDao_nav.listar(user_nav.getId());
    } else {
        cartItems_nav = (List<CarritoItem>) session.getAttribute("guestCart");
        if (cartItems_nav == null) cartItems_nav = new java.util.ArrayList<>();
    }
    double total_nav = 0; %>

<script src="js/theme.js"></script>

<nav class="sticky top-0 z-50 bg-ink-900/90 backdrop-blur-md border-b border-ink-700 px-6 flex items-center h-16 w-full">
    <!-- Lado Izquierdo (Logo) -->
    <div class="flex-1 flex justify-start">
        <div class="font-display text-xl font-800 tracking-widest text-volt cursor-pointer" onclick="location.href='productos.jsp'">TECHSTORE</div>
    </div>

    <!-- Centro (Categorías + Buscador) -->
    <div class="flex items-center gap-4 max-w-2xl w-full justify-center">
        <!-- BOTÓN CATEGORÍAS -->
        <div class="relative flex-shrink-0">
            <button onclick="toggleCategoriesDropdown(event)" class="flex items-center gap-2 px-4 py-2 bg-ink-800 border border-ink-600 rounded-full text-sm font-bold text-ink-300 hover:text-volt hover:border-volt/50 transition-all">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path></svg>
                Categorías
            </button>
            <div id="categories-dropdown" class="hidden absolute top-full left-0 mt-2 w-56 bg-ink-800 border border-ink-600 rounded-2xl shadow-2xl overflow-hidden z-50 animate-fade-up">
                <div class="py-2">
                <a href="categorias.jsp?page=1" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors font-bold uppercase tracking-tighter">Ver todo</a>
                    <div class="h-px bg-ink-700 mx-3 my-1"></div>
                    <% for(Categoria c : categorias_nav) { %>
                    <a href="categorias.jsp?id_categoria=<%= c.getId() %>" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors">
                        <%= c.getNombre() %>
                    </a>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- BUSCADOR -->
        <div class="flex-1 max-w-md relative group">
            <div class="relative">
                <input type="text" id="nav-search" placeholder="¿Qué tecnología buscas hoy?" 
                       class="w-full bg-ink-800 border border-ink-600 rounded-full py-2 px-5 pr-12 text-sm text-ink-100 focus:border-volt/50 transition-all outline-none"
                       oninput="handleLiveSearch(this.value)" onkeydown="if(event.key==='Enter') performSearch()">
                <button onclick="performSearch()" class="absolute right-4 top-1/2 -translate-y-1/2 text-ink-400 hover:text-volt transition-colors">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
                </button>
            </div>
            <div id="search-results-dropdown" class="hidden absolute top-full left-0 right-0 mt-2 bg-ink-800 border border-ink-600 rounded-2xl shadow-2xl overflow-hidden z-50">
                <div id="results-list" class="max-h-64 overflow-y-auto divide-y divide-ink-700"></div>
            </div>
        </div>
    </div>

    <!-- Lado Derecho (Iconos) -->
    <div class="flex-1 flex items-center gap-5 justify-end">
        <div class="relative">
            <div class="flex items-center gap-2 group cursor-pointer" onclick="<%= user_nav == null ? "location.href='login.jsp'" : "toggleUserDropdown(event)" %>">
                <div class="w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-ink-300 group-hover:text-volt group-hover:border-volt/50 transition-all">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path></svg>
                </div>
                <div class="hidden md:block">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest leading-none"><%= user_nav != null ? "Cuenta" : "Bienvenido" %></p>
                    <p class="text-xs text-ink-100 font-bold group-hover:text-volt transition-colors truncate max-w-[100px]"><%= user_nav != null ? user_nav.getNombre() : "Ingresar" %></p>
                </div>
            </div>
            <% if(user_nav != null) { %>
            <div id="user-dropdown" class="hidden absolute top-full right-0 mt-3 w-56 bg-ink-800 border border-ink-600 rounded-2xl shadow-2xl overflow-hidden z-50 animate-fade-up">
                <div class="px-5 py-4 bg-ink-700/30">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-1">Usuario</p>
                    <p class="text-sm font-bold text-ink-50 truncate"><%= user_nav.getNombre() %> <%= user_nav.getApellido() %></p>
                </div>
                <div class="px-5 py-2 flex items-center justify-between bg-ink-700/10">
                    <span class="text-[9px] text-ink-400 font-900 uppercase tracking-widest">TEMA</span>
                    <div class="flex items-center gap-2">
                        <span id="label-noche" class="text-[8px] font-900 uppercase tracking-tighter transition-colors">NOCHE</span>
                        <button onclick="toggleTheme(event)" id="theme-toggle" class="relative w-8 h-4 bg-ink-600 rounded-full transition-colors focus:outline-none">
                            <div id="theme-ball" class="absolute top-0.5 left-0.5 w-3 h-3 bg-volt rounded-full transition-transform duration-200"></div>
                        </button>
                        <span id="label-dia" class="text-[8px] font-900 uppercase tracking-tighter transition-colors">DIA</span>
                    </div>
                </div>
                <div class="h-px bg-ink-600 mx-3"></div>
                <div class="py-2">
                    <a href="pedidos.jsp" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"></path></svg> Mis pedidos</a>
                    <a href="resenas.jsp" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"></path></svg> Mis reseñas</a>
                    <a href="perfil.jsp" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path></svg> Mi perfil</a>
                </div>
                <div class="h-px bg-ink-600 mx-3"></div>
                <a href="ControladorUsuario?accion=Salir" class="flex items-center gap-3 px-5 py-3 text-xs text-red-400 font-bold hover:bg-red-500/10 transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path></svg> Cerrar sesión</a>
            </div>
            <% } %>
        </div>
        <button onclick="document.getElementById('cart-sidebar').classList.add('open'); updateSidebarTotal();" class="relative w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-ink-300 hover:text-volt hover:border-volt/50 transition-all">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"></path></svg>
            <span id="cart-count-badge" class="<%= cartItems_nav.size() > 0 ? "" : "hidden" %> absolute -top-1 -right-1 bg-volt text-ink-950 text-[10px] font-900 w-4.5 h-4.5 flex items-center justify-center rounded-full border-2 border-ink-900 animate-pop"><%= cartItems_nav.size() %></span>
        </button>
    </div>
</nav>

<div id="cart-sidebar" class="cart-sidebar fixed right-0 top-0 bottom-0 w-80 bg-ink-800 border-l border-ink-600 z-50 flex flex-col shadow-2xl">
    <div class="p-6 border-b border-ink-600 flex justify-between items-center">
        <span class="font-display font-800 text-lg">TU CARRITO</span>
        <button onclick="document.getElementById('cart-sidebar').classList.remove('open')" class="text-ink-400 hover:text-ink-50 transition-colors">×</button>
    </div>
    <div id="sidebar-items-container" class="flex-1 overflow-y-auto p-4 space-y-4">
        <% for(CarritoItem item : cartItems_nav) { 
            Producto pData = pDao_nav.buscarPorId(item.getIdProducto());
            int stockMax = (pData != null) ? Math.min(pData.getStock(), 10) : 10;
        %>
        <div class="sidebar-cart-item flex gap-3 items-start border-b border-ink-700 pb-3" data-prod-id="<%= item.getIdProducto() %>">
            <input type="checkbox" class="sidebar-item-checkbox w-4 h-4 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt mt-1" <%= item.isSeleccionado() ? "checked" : "" %> onchange="syncSidebarSelection('<%= item.getId() != null ? item.getId() : item.getIdProducto() %>', this.checked)">
            <div class="w-12 h-12 bg-ink-700 rounded-xl flex items-center justify-center flex-shrink-0 font-display text-xl text-ink-500 select-none mt-1">
                <%= item.getNombre().charAt(0) %>
            </div>
            <div class="flex-1 min-w-0">
                <div class="flex justify-between items-start gap-2">
                    <div class="text-sm font-bold truncate text-ink-50"><%= item.getNombre() %></div>
                    <button onclick="deleteSidebarItem(this, '<%= item.getId() != null ? item.getId() : item.getIdProducto() %>')" class="text-ink-500 hover:text-red-400 transition-colors" title="Eliminar">
                        <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" /></svg>
                    </button>
                </div>
                <div class="flex items-center justify-between mt-2">
                    <select onchange="updateSidebarQty(this, '<%= item.getId() != null ? item.getId() : item.getIdProducto() %>', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-[10px] rounded px-1 py-0.5 focus:border-volt outline-none">
                        <% for(int s=1; s <= stockMax; s++) { %>
                            <option value="<%= s %>" <%= (item.getCantidad() == s) ? "selected" : "" %>><%= s %> u.</option>
                        <% } %>
                    </select>
                    <div class="text-volt font-bold text-sm sidebar-item-subtotal" data-price="<%= item.getPrecio() %>" data-subtotal="<%= item.getSubtotal() %>">S/ <%= item.getSubtotal() %></div>
                </div>
            </div>
        </div>
        <% } %>
    </div>
    <div class="p-6 border-t border-ink-600 bg-ink-900/50">
        <div class="flex justify-between mb-4"><span class="text-ink-300 text-sm">Total estimado:</span><span id="sidebar-total-val" class="text-volt font-display font-800 text-xl">S/ 0.00</span></div>
        <a href="carrito.jsp" class="block w-full text-center bg-volt text-ink-950 py-3 rounded-xl font-display font-800 tracking-wide hover:bg-volt-dark transition-all uppercase">Comprar ahora</a>
    </div>
</div>

<script>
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
    
    function handleCheckout() { if(<%= user_nav == null %>) { alert("Inicia sesión para finalizar tu compra."); window.location.href = 'login.jsp'; return false; } return true; }

    const products_nav = [ <% for(Producto p_nav : productos_nav) { %> { id: '<%= p_nav.getId() %>', nombre: '<%= (p_nav.getNombre() != null ? p_nav.getNombre().replace("'", "\\'") : "") %>', precio: '<%= p_nav.getPrecio() %>' }, <% } %> ];

    function handleLiveSearch(val) {
        const q = val.toLowerCase().trim();
        const d = document.getElementById('search-results-dropdown');
        const l = document.getElementById('results-list');
        if (q.length < 2) { d.classList.add('hidden'); return; }
        const f = products_nav.filter(p => p.nombre.toLowerCase().includes(q)).slice(0, 5);
        if (f.length > 0) {
            l.innerHTML = f.map(p => `<div class="px-4 py-3 hover:bg-ink-700 cursor-pointer transition-colors" onclick="location.href='detalleProducto.jsp?id=\${p.id}'"><div class="text-sm font-medium text-ink-50">\${p.nombre}</div><div class="text-xs text-volt font-bold mt-0.5">S/ \${p.precio}</div></div>`).join('');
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

            // Ocultar carrusel y título si hay una búsqueda activa
            const carousel = document.getElementById('carousel-section');
            const title = document.getElementById('products-title');
            if(carousel) carousel.classList.toggle('hidden', q !== '');
            if(title) title.classList.toggle('hidden', q !== '');
        } else if(q !== "") { window.location.href = 'productos.jsp?search=' + encodeURIComponent(q); }
        document.getElementById('search-results-dropdown').classList.add('hidden');
    }

    function addToCart(id) {
        fetch('ControladorCarrito?accion=agregar&id=' + id)
        .then(res => res.json())
        .then(data => {
            if(data.status === 'ok') {
                const item = data.item;
                let row = document.querySelector(`.sidebar-cart-item[data-prod-id="${item.idProducto}"]`);
                
                if (row) {
                    // Si ya existe, solo actualizamos cantidad y subtotal
                    const select = row.querySelector('select');
                    select.value = item.cantidad;

                    // Si estaba deseleccionado, lo volvemos a seleccionar al añadirlo de nuevo
                    const cb = row.querySelector('.sidebar-item-checkbox');
                    if(!cb.checked) {
                        cb.checked = true;
                        syncSidebarSelection(item.id, true);
                    }

                    const subElem = row.querySelector('.sidebar-item-subtotal');
                    subElem.dataset.subtotal = item.subtotal;
                    subElem.textContent = 'S/ ' + item.subtotal.toFixed(2);
                } else {
                    // Si es nuevo, creamos el HTML y lo inyectamos
                    const container = document.getElementById('sidebar-items-container');
                    const stockMax = Math.min(item.stock || 10, 10);
                    const html = `
                        <div class="sidebar-cart-item flex gap-3 items-start border-b border-ink-700 pb-3" data-prod-id="\${item.idProducto}">
                            <input type="checkbox" class="sidebar-item-checkbox w-4 h-4 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt mt-1" checked onchange="updateSidebarTotal()">
                            <div class="w-12 h-12 bg-ink-700 rounded-xl flex items-center justify-center flex-shrink-0 font-display text-xl text-ink-500 select-none mt-1">
                                \${item.nombre.charAt(0)}
                            </div>
                            <div class="flex-1 min-w-0">
                                <div class="flex justify-between items-start gap-2">
                                    <div class="text-sm font-bold truncate text-ink-50">\${item.nombre}</div>
                                    <button onclick="deleteSidebarItem(this, '\${item.id}')" class="text-ink-500 hover:text-red-400 transition-colors">
                                        <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" /></svg>
                                    </button>
                                </div>
                                <div class="flex items-center justify-between mt-2">
                                    <select onchange="updateSidebarQty(this, '\${item.id}', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-[10px] rounded px-1 py-0.5 focus:border-volt outline-none">
                                        \${Array.from({length: stockMax}, (_, i) => i + 1).map(num => `<option value="\${num}" \${num === item.cantidad ? 'selected' : ''}>\${num} u.</option>`).join('')}
                                    </select>
                                    <div class="text-volt font-bold text-sm sidebar-item-subtotal" data-price="\${item.precio}" data-subtotal="\${item.subtotal}">S/ \${item.subtotal.toFixed(2)}</div>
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

    function updateSidebarTotal() {
        const items = document.querySelectorAll('.sidebar-cart-item');
        let total = 0;
        let count = 0;
        items.forEach(item => {
            const cb = item.querySelector('.sidebar-item-checkbox');
            if (cb.checked) {
                total += parseFloat(item.querySelector('.sidebar-item-subtotal').dataset.subtotal);
            }
            count++;
        });
        const totalElem = document.getElementById('sidebar-total-val');
        if(totalElem) totalElem.textContent = 'S/ ' + total.toFixed(2);

        // Actualizar el número del carrito (badge) dinámicamente
        const badge = document.getElementById('cart-count-badge');
        if(badge) {
            badge.textContent = count;
            badge.classList.toggle('hidden', count === 0);
        }
    }

    function updateSidebarQty(select, id, val) {
        fetch('ControladorCarrito?accion=actualizar&id=' + id + '&cantidad=' + val)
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
        fetch('ControladorCarrito?accion=eliminar&id=' + id + '&ajax=true')
        .then(res => res.text()).then(data => {
            if(data.trim() === 'ok') {
                btn.closest('.sidebar-cart-item').remove();
                updateSidebarTotal();
            }
        });
    }

    function syncSidebarSelection(id, estado) {
        fetch('ControladorCarrito?accion=seleccionar&id=' + id + '&estado=' + estado)
        .then(() => updateSidebarTotal());
    }

    function updateQty(id, val) { fetch('ControladorCarrito?accion=actualizar&id=' + id + '&cantidad=' + val).then(() => location.reload()); }
    document.addEventListener('DOMContentLoaded', () => {
        updateSidebarTotal();
        updateThemeUI();
    });
</script>