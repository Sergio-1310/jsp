<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario user_c = (Usuario) session.getAttribute("usuario");
    if(user_c == null) { response.sendRedirect("login.jsp"); return; }
    CarritoDAO cDao_c = new CarritoDAO();
    ProductoDAO pDao_c = new ProductoDAO();
    List<CarritoItem> items_c = cDao_c.listar(user_c.getId());
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Mi Carrito</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { theme: { extend: { colors: { 
            ink: { 950:'#080810', 900:'#0f0f1a', 800:'#161625', 700:'#1e1e30', 600:'#28283e', 500:'#3a3a54', 400:'#5a5a7a', 300:'#8888aa', 100:'#d8d8ee' },
            volt: { DEFAULT:'#c8ff00', dark:'#a0cc00' }
        }, fontFamily: { display:['Syne'], body:['Mulish'] } } } }
    </script>
    <style>
        body { background: #080810; color: #d8d8ee; font-family: 'Mulish'; }
        select option { background: #1e1e30; color: #d8d8ee; }
    </style>
</head>
<body class="bg-ink-950 text-ink-100 font-body min-h-screen pb-20">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-7xl mx-auto py-12 px-6">
        <h1 class="font-display text-4xl font-800 text-volt mb-10">CARRITO DE COMPRAS</h1>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8 items-start">
            <!-- CONTENIDO DEL CARRITO (IZQUIERDA) -->
            <div class="lg:col-span-2 space-y-4">
                <div class="flex items-center justify-between bg-ink-800/50 p-4 rounded-2xl border border-ink-700 mb-2">
                    <label class="flex items-center gap-3 cursor-pointer">
                        <input type="checkbox" id="select-all" class="w-5 h-5 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt" onchange="toggleAll(this)">
                        <span class="text-sm font-semibold uppercase tracking-wider text-ink-300">Seleccionar todo</span>
                    </label>
                    <a href="productos.jsp" class="text-xs text-ink-400 hover:text-white transition-colors">← Seguir comprando</a>
                </div>

                <div class="space-y-3">
                    <% if(items_c.isEmpty()) { %>
                        <div class="bg-ink-800 border border-ink-600 rounded-3xl p-20 text-center text-ink-400 italic">
                            Tu carrito está vacío.
                        </div>
                    <% } else { %>
                        <% for(CarritoItem i : items_c) { 
                            Producto pData = pDao_c.buscarPorId(i.getIdProducto());
                            int stockMax = (pData != null) ? Math.min(pData.getStock(), 10) : 10;
                        %>
                        <div class="cart-item bg-ink-800 border border-ink-600 p-5 rounded-3xl flex items-center gap-4 transition-all hover:border-ink-500" 
                             data-price="<%= i.getPrecio() %>" data-id="<%= i.getId() %>">
                            <input type="checkbox" class="item-checkbox w-5 h-5 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt" <%= i.isSeleccionado() ? "checked" : "" %> onchange="syncSelection('<%= i.getId() %>', this.checked)">
                            
                            <div class="w-20 h-20 bg-ink-700 rounded-2xl flex items-center justify-center flex-shrink-0 font-display text-3xl text-ink-500 select-none">
                                <%= i.getNombre().charAt(0) %>
                            </div>
                            
                            <div class="flex-1 min-w-0">
                                <h3 class="font-bold text-lg text-white truncate"><%= i.getNombre() %></h3>
                                <div class="flex items-center gap-4 mt-2">
                                    <select onchange="updateQty(this, '<%= i.getId() %>', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-sm rounded-lg px-2 py-1 focus:border-volt outline-none">
                                        <% for(int s=1; s <= stockMax; s++) { %>
                                            <option value="<%= s %>" <%= (i.getCantidad() == s) ? "selected" : "" %>><%= s %> unid.</option>
                                        <% } %>
                                    </select>
                                    <span class="text-ink-400 text-sm">S/ <%= i.getPrecio() %> c/u</span>
                                </div>
                            </div>

                            <div class="text-right flex flex-col items-end gap-2">
                                <span class="subtotal-val font-display font-800 text-xl text-volt" data-raw-subtotal="<%= i.getSubtotal() %>">
                                    S/ <%= i.getSubtotal() %>
                                </span>
                                <button onclick="deleteItem(this, '<%= i.getId() %>')" class="p-2 text-ink-500 hover:text-red-400 transition-colors" title="Eliminar">
                                    <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                                    </svg>
                                </button>
                            </div>
                        </div>
                        <% } %>
                    <% } %>
                </div>
            </div>

            <!-- RESUMEN DE ORDEN (DERECHA) -->
            <div class="lg:col-span-1">
                <div class="bg-ink-800 border border-ink-600 rounded-3xl p-6 sticky top-24">
                    <h2 class="font-display text-xl font-800 text-white mb-6 uppercase tracking-wider border-b border-ink-700 pb-4">Resumen de orden</h2>
                    
                    <div class="space-y-4 mb-8">
                        <div class="flex justify-between text-ink-300">
                            <span>Productos seleccionados</span>
                            <span id="summary-count" class="font-bold text-white">0</span>
                        </div>
                        <div class="flex justify-between items-end border-t border-ink-700 pt-4">
                            <span class="text-ink-400 text-sm uppercase">Monto Total</span>
                            <span id="summary-total" class="font-display text-3xl font-800 text-volt">S/ 0.00</span>
                        </div>
                    </div>

                    <form action="checkout.jsp" method="POST">
                        <button type="submit" <%= items_c.isEmpty() ? "disabled" : "" %> 
                                class="w-full py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 text-lg hover:bg-volt-dark transition-all transform hover:scale-[1.02] disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100">
                            REALIZAR COMPRA
                        </button>
                    </form>
                    <p class="text-[10px] text-ink-500 text-center mt-4 uppercase tracking-widest">TechStore S.A.C. — Transacción segura</p>
                </div>
            </div>
        </div>
    </div>

    <script>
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
                    const subtotal = parseFloat(item.querySelector('.subtotal-val').dataset.rawSubtotal);
                    total += subtotal;
                }
            });

            document.getElementById('summary-count').textContent = count;
            document.getElementById('summary-total').textContent = 'S/ ' + total.toFixed(2);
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
                    
                    // Actualizar el contador del navbar si existe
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
        window.onload = updateSummary;
    </script>
</body>
</html>