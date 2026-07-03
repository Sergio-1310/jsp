<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<script src="js/theme.js"></script>
<link rel="icon" href="img/logo.jpg" type="image/png">

<nav class="sticky top-0 z-50 bg-ink-900/90 backdrop-blur-md border-b border-ink-700 px-6 flex items-center h-16 w-full">
    <!-- Lado Izquierdo (Logo) -->
    <div class="flex-1 flex justify-start">
        <div class="font-display text-xl font-800 tracking-widest text-volt cursor-pointer" onclick="location.href='productos'">TECHSTORE</div>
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
                <a href="categorias?page=1" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors font-bold uppercase tracking-tighter">Ver todo</a>
                    <div class="h-px bg-ink-700 mx-3 my-1"></div>
                    <c:forEach var="c" items="${categorias}">
                    <a href="categorias?id_categoria=${c.id}" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors">
                        ${c.nombre}
                    </a>
                    </c:forEach>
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
            <div class="flex items-center gap-2 group cursor-pointer" onclick="${empty usuario ? 'location.href=\'login.jsp\'' : 'toggleUserDropdown(event)'}">
                <div class="w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-ink-300 group-hover:text-volt group-hover:border-volt/50 transition-all">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path></svg>
                </div>
                <div class="hidden md:block">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest leading-none">${not empty usuario ? 'Cuenta' : 'Bienvenido'}</p>
                    <p class="text-xs text-ink-100 font-bold group-hover:text-volt transition-colors truncate max-w-[100px]">${not empty usuario ? usuario.nombre : 'Ingresar'}</p>
                </div>
            </div>
            <c:if test="${not empty usuario}">
            <div id="user-dropdown" class="hidden absolute top-full right-0 mt-3 w-56 bg-ink-800 border border-ink-600 rounded-2xl shadow-2xl overflow-hidden z-50 animate-fade-up">
                <div class="px-5 py-4 bg-ink-700/30">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-1">Usuario</p>
                    <p class="text-sm font-bold text-ink-50 truncate">${usuario.nombre} ${usuario.apellido}</p>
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
                    <a href="pedidos?accion=verMisPedidos" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"></path></svg> Mis pedidos</a>
                    <a href="pedidos?accion=misResenas" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"></path></svg> Mis reseñas</a>
                    <a href="perfil" class="flex items-center gap-3 px-5 py-2.5 text-xs text-ink-300 hover:bg-ink-700 hover:text-volt transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path></svg> Mi perfil</a>
                </div>
                <div class="h-px bg-ink-600 mx-3"></div>
                <a href="auth?accion=Salir" class="flex items-center gap-3 px-5 py-3 text-xs text-red-400 font-bold hover:bg-red-500/10 transition-colors"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path></svg> Cerrar sesión</a>
            </div>
            </c:if>
        </div>
        <button onclick="location.href='favoritos?accion=ver'" class="relative w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-ink-300 hover:text-volt hover:border-volt/50 transition-all" title="Mis favoritos">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 21s-6.716-4.35-9.428-8.09C.688 10.318 1.1 6.6 4.05 4.99c2.16-1.18 4.79-.62 6.2 1.28.4.53.68 1.1.75 1.28.07-.18.35-.75.75-1.28 1.41-1.9 4.04-2.46 6.2-1.28 2.95 1.61 3.36 5.33 1.48 7.92C18.716 16.65 12 21 12 21z"/>
            </svg>
            <span id="fav-count-badge" class="hidden absolute -top-1 -right-1 bg-volt text-ink-950 text-[10px] font-900 w-4.5 h-4.5 flex items-center justify-center rounded-full border-2 border-ink-900 animate-pop">0</span>
        </button>
        <button onclick="document.getElementById('cart-sidebar').classList.add('open'); updateSidebarTotal();" class="relative w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-ink-300 hover:text-volt hover:border-volt/50 transition-all">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"></path></svg>
            <c:set var="cartSize" value="${not empty usuario ? fn:length(items_c) : fn:length(guestCart)}" />
            <span id="cart-count-badge" class="${cartSize > 0 ? '' : 'hidden'} absolute -top-1 -right-1 bg-volt text-ink-950 text-[10px] font-900 w-4.5 h-4.5 flex items-center justify-center rounded-full border-2 border-ink-900 animate-pop">${cartSize}</span>
        </button>
    </div>
</nav>

<div id="cart-sidebar" class="cart-sidebar fixed right-0 top-16 bottom-0 w-80 bg-ink-800 border-l border-ink-600 z-50 flex flex-col shadow-2xl">
    <div class="p-6 border-b border-ink-600 flex justify-between items-center">
        <span class="font-display font-800 text-lg">TU CARRITO</span>
        <button onclick="document.getElementById('cart-sidebar').classList.remove('open')" class="text-ink-400 hover:text-ink-50 transition-colors">×</button>
    </div>
    <div id="sidebar-items-container" class="flex-1 overflow-y-auto p-4 space-y-4">
        <c:forEach var="item" items="${not empty usuario ? items_c : guestCart}">
        <div class="sidebar-cart-item flex gap-3 items-start border-b border-ink-700 pb-3" data-prod-id="${item.idProducto}">
            <input type="checkbox" class="sidebar-item-checkbox w-4 h-4 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt mt-1" ${item.seleccionado ? 'checked' : ''} onchange="syncSidebarSelection('${not empty item.id ? item.id : item.idProducto}', this.checked)">
            <div class="w-12 h-12 bg-ink-700 rounded-xl flex items-center justify-center flex-shrink-0 font-display text-xl text-ink-500 overflow-hidden select-none mt-1">
                <c:choose>
                    <c:when test="${not empty item.imagen}">
                        <img src="img/${item.imagen}" alt="${item.nombre}" class="w-full h-full object-cover">
                    </c:when>
                    <c:otherwise>${fn:substring(item.nombre, 0, 1)}</c:otherwise>
                </c:choose>
            </div>
            <div class="flex-1 min-w-0">
                <div class="flex justify-between items-start gap-2">
                    <div class="text-sm font-bold truncate text-ink-50">${item.nombre}</div>
                    <button onclick="deleteSidebarItem(this, '${not empty item.id ? item.id : item.idProducto}')" class="text-ink-500 hover:text-red-400 transition-colors" title="Eliminar">
                        <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" /></svg>
                    </button>
                </div>
                <div class="flex items-center justify-between mt-2">
                    <select onchange="updateSidebarQty(this, '${not empty item.id ? item.id : item.idProducto}', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-[10px] rounded px-1 py-0.5 focus:border-volt outline-none">
                        <c:forEach var="s" begin="1" end="10">
                            <option value="${s}" ${item.cantidad == s ? 'selected' : ''}>${s} u.</option>
                        </c:forEach>
                    </select>
                    <div class="text-volt font-bold text-sm sidebar-item-subtotal" data-price="${item.precio}" data-subtotal="${item.subtotal}">
                        S/ <fmt:formatNumber value="${item.subtotal}" pattern="#,##0.00"/>
                    </div>
                </div>
            </div>
        </div>
        </c:forEach>
    </div>
    <div class="p-6 border-t border-ink-600 bg-ink-900/50">
        <div class="flex justify-between mb-4"><span class="text-ink-300 text-sm">Total estimado:</span><span id="sidebar-total-val" class="text-volt font-display font-800 text-xl">S/ 0.00</span></div>
        <a href="carrito" class="block w-full text-center bg-volt text-ink-950 py-3 rounded-xl font-display font-800 tracking-wide hover:bg-volt-dark transition-all uppercase">Comprar ahora</a>
    </div>
</div>

<script>
    // Variables globales necesarias para navbar.js
    window.isLoggedIn = ${not empty usuario};
    
    window.navProducts = [ 
        <c:forEach var="p" items="${productos}" varStatus="loop">
            { id: '${p.id}', nombre: '${fn:replace(p.nombre, "'", "\\'")}', precio: '${p.precio}', imagen: '${p.imagen}' }
            <c:if test="${!loop.last}">,</c:if>
        </c:forEach>
    ];
</script>

<!-- Carga del archivo externo -->
<script src="js/navbar.js" defer></script>
<script src="js/favoritos.js" defer></script>