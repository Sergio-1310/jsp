<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Ingresos - TechStore</title>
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
    <script src="${pageContext.request.contextPath}/js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .option-style {
            background-color: #1a1d2d; /* bg-ink-800 */
            color: #e4e4e7; /* text-ink-100 */
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex font-sans">
    <c:set var="paginaActiva" value="ingresos" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Historial de <span class="text-volt">Ingresos</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Registra y consulta las entradas de stock de productos.</p>
            </div>
            <button id="btn-abrir-modal" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Registrar Ingreso
            </button>
        </div>

        <!-- Buscador y filtro ahora controlados 100% por JS (sin recarga) -->
        <div class="mb-8 flex flex-col md:flex-row gap-4">
            <div class="flex-grow">
                <input type="text" id="input-busqueda" placeholder="Buscar por producto o proveedor..." class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </div>
            <div class="flex-shrink-0">
                 <select id="filter-proveedor" class="w-full md:w-64 bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                    <!-- Opciones se cargarán con JS -->
                 </select>
            </div>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Producto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Proveedor</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Detalles</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Fecha</th>
                    </tr>
                </thead>
                <!-- El contenido inicial se renderiza en el servidor (soporta enlaces directos
                     con ?q=...&proveedor=...). A partir de aquí, cada interacción del usuario
                     reescribe este tbody vía JS, sin recargar la página. -->
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="i" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${i.producto.nombre}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">#${i.producto.id}</div>
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${i.proveedor.nombre}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">#${i.proveedor.id}</div>
                            </td>
                            <td class="p-6">
                                <div class="flex items-center gap-6">
                                    <div>
                                        <div class="text-[10px] text-ink-400 uppercase tracking-widest">Cantidad</div>
                                        <div class="font-bold text-ink-100">${i.cantidad} uds.</div>
                                    </div>
                                    <div>
                                        <div class="text-[10px] text-ink-400 uppercase tracking-widest">Costo Unit.</div>
                                        <div class="font-bold text-ink-100">S/ <fmt:formatNumber value="${i.precioCompra}" minFractionDigits="2" maxFractionDigits="2"/></div>
                                    </div>
                                    <div>
                                        <div class="text-[10px] text-volt/80 uppercase tracking-widest">Total Ingreso</div>
                                        <div class="font-display font-800 text-volt text-lg italic">S/ <fmt:formatNumber value="${i.total}" minFractionDigits="2" maxFractionDigits="2"/></div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 text-right font-mono text-sm text-ink-400">
                                <fmt:formatDate value="${i.fecha}" pattern="dd/MM/yyyy HH:mm"/>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal para Nuevo Ingreso -->
    <div id="modal-ingreso" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalIngreso()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-8">
                Registrar <span class="text-volt">Ingreso de Stock</span>
            </h2>

            <form id="form-ingreso" class="space-y-6">
                <input type="hidden" name="accion" value="guardarIngresoAjax">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <!-- Producto -->
                    <div class="space-y-2 md:col-span-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Producto</label>
                        <select name="id_producto" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none appearance-none"></select>
                    </div>

                    <!-- Proveedor -->
                    <div class="space-y-2 md:col-span-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Proveedor</label>
                        <select name="id_proveedor" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none appearance-none"></select>
                    </div>

                    <!-- Cantidad -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Cantidad Ingresada</label>
                        <input type="number" name="cantidad" required min="1" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" placeholder="Ej: 50">
                    </div>

                    <!-- Precio Compra -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Costo Unitario (S/)</label>
                        <input type="number" name="precio_compra" required step="0.01" min="0" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" placeholder="Ej: 120.50">
                    </div>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">Confirmar Ingreso</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>

    <!-- 1. Cargar el script del modal PRIMERO para que sus funciones estén disponibles -->
    <script src="${pageContext.request.contextPath}/admin/js/ingresos-modal.js" defer></script>
    <!-- 2. Cargar el script de la página DESPUÉS -->    <script>
        function updateThemeUI() {
            const isDark = document.documentElement.classList.contains('dark');
            const ball = document.getElementById('theme-ball');
            if(ball) ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';
        }
        function toggleTheme(e) {
            if(e) e.stopPropagation();
            document.documentElement.classList.toggle('dark');
            localStorage.setItem('theme', document.documentElement.classList.contains('dark') ? 'dark' : 'light');
            updateThemeUI();
        }

        document.addEventListener('DOMContentLoaded', () => {
            updateThemeUI();
            let modalData = {}; // Variable para guardar los datos para el modal

            const inputBusqueda = document.getElementById('input-busqueda');
            const selectProveedor = document.getElementById('filter-proveedor');
            const tablaBody = document.getElementById('table-body');
            const rows = tablaBody.getElementsByTagName('tr');

            // --- Lógica de filtrado en tiempo real (CLIENT-SIDE) ---
            function filterTable() {
                const searchQuery = inputBusqueda.value.toLowerCase();
                const proveedorIdQuery = selectProveedor.value;
                let visibleRows = 0;

                for (let i = 0; i < rows.length; i++) {
                    const cells = rows[i].getElementsByTagName('td');
                    if (cells.length > 1) { // Asegurarse de que es una fila de datos
                        const productoText = cells[0].textContent.toLowerCase();
                        const proveedorText = cells[1].textContent.toLowerCase();
                        
                        // El ID del proveedor está en el segundo div de la segunda celda
                        const proveedorIdEnFila = cells[1].querySelector('div:last-child').textContent.trim().substring(1);

                        // Comprobar si la fila coincide con la búsqueda y el filtro
                        const matchesSearch = productoText.includes(searchQuery) || proveedorText.includes(searchQuery);
                        const matchesFilter = proveedorIdQuery === "" || proveedorIdEnFila === proveedorIdQuery;

                        if (matchesSearch && matchesFilter) {
                            rows[i].style.display = "";
                            visibleRows++;
                        } else {
                            rows[i].style.display = "none";
                        }
                    }
                }
                // Opcional: mostrar un mensaje si no hay resultados
                // (requeriría añadir un elemento específico para el mensaje)
            }

            inputBusqueda.addEventListener('input', filterTable);
            selectProveedor.addEventListener('change', filterTable);

            // Cargar proveedores en el filtro (y datos para el modal)
            fetch('admin?accion=datosParaModalIngreso') // Usamos la acción unificada
                .then(response => response.json())
                .then(data => { // Ahora recibimos un objeto con 'productos' y 'proveedores'
                    modalData = data;

                    let options = '<option value="">-- Filtrar por Proveedor --</option>';
                    data.proveedores.forEach(function(p) {
                        // Ya no necesitamos pre-seleccionar, el filtro es en vivo
                        options += '<option value="' + p.id + '" class="option-style">' + p.nombre + '</option>';
                    });
                    selectProveedor.innerHTML = options;

                    // Pasamos los datos al script del modal una vez que están listos
                    if (window.initializeModal) window.initializeModal(modalData);
                });
        });
    </script>
</body>
</html>