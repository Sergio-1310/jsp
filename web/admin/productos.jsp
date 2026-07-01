<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Productos - TechStore</title>
    <%@ include file="../logo.jsp" %>
    <script>
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex font-sans">
    <!-- Sidebar con el mismo estilo del Navbar -->
    <%-- Se define la página activa para que el sidebar la resalte --%>
    <c:set var="paginaActiva" value="productos" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Inventario <span class="text-volt">TechStore</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Administra y controla el catálogo de productos activos.</p>
            </div>
            <button id="btn-abrir-modal" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Agregar Producto
            </button>
        </div>

        <!-- Buscador -->
        <div class="mb-8">
            <form action="admin" method="GET" id="search-form" class="flex gap-4">
                <input type="hidden" name="accion" value="productos">
                <input type="text" name="q" id="search-input" value="${param.q}" placeholder="Buscar por nombre de producto..." class="flex-grow bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </form>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Info</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Producto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Precio</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="p" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 text-[10px] font-mono text-ink-500">#${p.id}</td>
                            <td class="p-6">
                                <div class="flex items-center gap-4">
                                    <div class="w-12 h-12 bg-ink-900 rounded-xl flex items-center justify-center overflow-hidden border border-ink-700 group-hover:border-volt/30 transition-colors">
                                        <c:choose>
                                            <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                                            <c:otherwise><span class="text-volt font-display text-lg">${p.nombre.charAt(0)}</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div>
                                        <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${p.nombre}</div>
                                        <div class="text-[11px] text-ink-500 truncate w-48 mt-1 uppercase tracking-tighter">${p.descripcion}</div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 font-display font-800 text-volt text-lg italic">S/ ${p.precio}</td>
                            <td class="p-6">
                                <div class="flex flex-col gap-1">
                                    <span class="text-[10px] font-bold text-ink-400 uppercase tracking-widest">${p.stock} Disponibles</span>
                                    <div class="w-24 h-1.5 bg-ink-900 rounded-full overflow-hidden border border-ink-700">
                                        <div class="h-full ${p.stock < 5 ? 'bg-red-500' : 'bg-volt'} opacity-80" style="width: ${p.stock > 100 ? 100 : p.stock}%"></div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                <button onclick="abrirModalEditarProducto('${p.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                    <i class="fas fa-pen-nib text-sm"></i>
                                </button>
                                <button 
                                   onclick="if(confirm('¿Seguro?')) window.location.href='admin?accion=eliminarProducto&id=${p.id}'" 
                                   class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
                                    <i class="fas fa-trash-alt text-sm"></i>
                                </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal para Nuevo Producto -->
    <div id="modal-nuevo-producto" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-4xl max-h-[90vh] overflow-y-auto relative">
            <!-- Botón de Cierre -->
            <button onclick="cerrarModalNuevoProducto()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-8">
                <span id="modal-title-accion">Registrar</span> <span class="text-volt">Producto</span>
            </h2>

            <form id="form-nuevo-producto" action="admin" method="POST" enctype="multipart/form-data" class="space-y-8">
                <input type="hidden" name="accion" value="guardarAjax">
                <input type="hidden" name="modo" value="new">
                
                <!-- Contenedor para notificaciones del modal -->
                <div id="modal-notification" class="hidden p-4 rounded-2xl text-sm font-bold"></div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
                    <!-- ID -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID del Producto</label>
                        <input type="text" id="form-id-producto" name="id" value="" readonly required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-mono opacity-50 cursor-not-allowed">
                    </div>
                    
                    <!-- Nombre -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre Comercial</label>
                        <input type="text" name="nombre" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none"
                               placeholder="Ej: Teclado Mecánico RGB">
                    </div>

                    <!-- Proveedor -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Proveedor</label>
                        <select name="id_proveedor" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <%-- Los proveedores se cargarán dinámicamente --%>
                        </select>
                    </div>

                    <!-- Categoría -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Categoría</label>
                        <select name="id_categoria" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <%-- Las categorías se cargarán dinámicamente --%>
                        </select>
                    </div>

                    <!-- Precio -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Precio Venta (S/)</label>
                        <input type="number" step="0.01" name="precio" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-bold">
                    </div>

                    <!-- Precio Compra -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Precio Compra (S/)</label>
                        <input type="number" step="0.01" name="precio_compra" value="0.00" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-bold"
                               placeholder="Costo del proveedor">
                    </div>

                    <!-- Stock -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Stock Inicial</label>
                        <input type="number" name="stock" value="1" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
                    </div>
                </div>

                <!-- Imagen -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Imagen del Producto</label>
                    <input type="file" name="imagen" accept="image/*" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 file:bg-volt file:border-none file:rounded-lg file:px-4 file:py-1 file:mr-4 file:text-ink-950 file:font-bold">
                </div>

                <!-- Descripcion -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Descripción Detallada</label>
                    <textarea name="descripcion" rows="3" required
                              class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none resize-none"></textarea>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">Registrar Producto</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>

    <!-- Sistema de Notificaciones Mejorado -->
    <c:if test="${not empty param.res}">
        <c:set var="isOk" value="${param.res == 'ok'}" />
        <div id="toast-notif" class="fixed bottom-10 right-10 flex items-center gap-4 p-5 rounded-[1.5rem] shadow-2xl border toast-anim z-50 
            ${isOk ? 'bg-volt text-ink-950 border-volt/40' : 'bg-red-500 text-white border-red-400 shadow-red-900/20'}">
            <div class="w-10 h-10 rounded-full ${isOk ? 'bg-black/10' : 'bg-white/20'} flex items-center justify-center">
                <i class="fas ${isOk ? 'fa-check' : 'fa-triangle-exclamation'}"></i>
            </div>
            <div>
                <p class="font-display font-900 text-xs tracking-[0.2em] uppercase">
                    ${isOk ? '¡Operación Exitosa!' : '¡Error Detectado!'}
                </p>
                <p class="text-[11px] font-bold opacity-90 leading-tight">
                    <c:choose>
                        <c:when test="${param.res == 'ok'}">El producto se ha guardado correctamente en la base de datos.</c:when>
                        <c:when test="${param.res == 'error_db'}">Error de base de datos. Verifica la estructura de las tablas.</c:when>
                        <c:otherwise>Hubo un fallo crítico en el servidor al procesar la solicitud.</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </div>
    </c:if>
    <script src="admin/js/productos-modal.js" defer></script>

    <script>
        function updateThemeUI() {
            const isDark = document.documentElement.classList.contains('dark');
            const ball = document.getElementById('theme-ball');
            const labelDia = document.getElementById('label-dia');
            const labelNoche = document.getElementById('label-noche');
            
            if(ball) ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';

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

        document.addEventListener('DOMContentLoaded', updateThemeUI);

        // Animación de salida para el toast
        const toast = document.getElementById('toast-notif');
        if (toast) {
            setTimeout(() => {
                toast.style.transition = 'all 0.6s cubic-bezier(0.4, 0, 0.2, 1)';
                toast.style.opacity = '0';
                toast.style.transform = 'translateX(100px)';
                setTimeout(() => toast.remove(), 600);
            }, 5000);
        }

        // Búsqueda en tiempo real
        const searchInput = document.getElementById('search-input');
        const tableBody = document.getElementById('table-body');
        let searchTimeout;

        searchInput.addEventListener('input', function () {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(() => {
                const query = searchInput.value;
                // Usamos la URL actual y añadimos los parámetros de búsqueda
                const url = new URL(window.location);
                url.searchParams.set('accion', 'productos'); // Aseguramos la acción
                url.searchParams.set('q', query);
                
                fetch(url)
                    .then(response => response.text())
                    .then(html => {
                        const parser = new DOMParser();
                        const doc = parser.parseFromString(html, 'text/html');
                        tableBody.innerHTML = doc.getElementById('table-body').innerHTML;
                    });
            }, 300); // Espera 300ms después de dejar de teclear para buscar
        });
    </script>
</body>
</html>