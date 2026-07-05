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
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">ID Ingreso</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Proveedor</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Detalles</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-center">Fecha</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <!-- El contenido inicial se renderiza en el servidor. A partir de aquí, cada interacción del usuario
                     reescribe este tbody vía JS, sin recargar la página. -->
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="i" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group" data-id="${i.id}">
                            <td class="p-6 font-mono font-bold text-volt text-sm">
                                #${i.id}
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${i.proveedor.nombre}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">#${i.proveedor.id}</div>
                            </td>
                            <td class="p-6">
                                <div class="flex items-center gap-6">
                                    <div>
                                        <div class="text-[10px] text-ink-400 uppercase tracking-widest">Total Unidades</div>
                                        <div class="font-bold text-ink-100">${i.cantidad} uds.</div>
                                    </div>
                                    <div>
                                        <div class="text-[10px] text-volt/80 uppercase tracking-widest">Total Compra</div>
                                        <div class="font-display font-800 text-volt text-lg italic">S/ <fmt:formatNumber value="${i.total}" minFractionDigits="2" maxFractionDigits="2"/></div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 text-center font-mono text-sm text-ink-400">
                                <fmt:formatDate value="${i.fecha}" pattern="dd/MM/yyyy HH:mm"/>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex items-center justify-end gap-3">
                                    <button onclick="observarIngreso('${i.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all" title="Observar">
                                        <i class="fas fa-eye text-sm"></i>
                                    </button>

                                    <button onclick="editarIngreso('${i.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all" title="Editar">
                                        <i class="fas fa-edit text-sm"></i>
                                    </button>

                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal para Nuevo Ingreso -->
    <div id="modal-ingreso" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-3xl max-h-[95vh] overflow-y-auto relative">
            <button onclick="cerrarModalIngreso()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-8">
                Registrar <span class="text-volt">Ingreso de Stock</span>
            </h2>

            <form id="form-ingreso" class="space-y-6">
                <input type="hidden" name="accion" value="guardarIngresoAjax">
                <input type="hidden" name="modo" id="form-modo" value="new">
                <input type="hidden" name="id_ingreso" id="form-id-ingreso" value="">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <!-- ID de Ingreso -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID de Ingreso</label>
                        <input type="text" id="input-id-ingreso" readonly class="w-full bg-ink-900/50 border border-ink-700 rounded-2xl py-4 px-6 text-ink-400 focus:border-volt/50 outline-none cursor-not-allowed font-mono" placeholder="Cargando...">
                    </div>

                    <!-- Proveedor -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Proveedor</label>
                        <div class="flex gap-3">
                            <div class="relative flex-1">
                                <input type="text" id="input-buscar-proveedor" placeholder="Seleccione un proveedor" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                                <div id="suggestions-proveedor" class="hidden fixed z-[120] max-h-64 overflow-y-auto bg-ink-900 border border-ink-700 rounded-xl shadow-2xl"></div>
                            </div>
                            <button type="button" id="btn-abrir-picker-proveedor" class="w-14 h-14 bg-volt text-ink-950 rounded-2xl font-display font-800 text-2xl hover:bg-volt-dark transition-all flex items-center justify-center" title="Elegir proveedor">+</button>
                            <select name="id_proveedor" required class="hidden"></select>
                        </div>
                    </div>
                </div>

                <!-- Sección Producto de Ingreso -->
                <div class="border-t border-ink-700/50 pt-6 mt-6">
                    <div class="flex justify-between items-center mb-6">
                        <h3 class="font-display text-lg font-800 tracking-wider text-ink-200 uppercase">
                            Producto de Ingreso
                        </h3>
                        <button type="button" id="btn-add-fila" class="text-volt font-display font-800 text-[11px] tracking-wider hover:text-volt-dark transition-all flex items-center gap-2 select-none uppercase">
                            <i class="fas fa-plus"></i> Añadir fila
                        </button>
                    </div>

                    <!-- Cabeceras de tabla para pantallas grandes -->
                    <div class="hidden md:grid grid-cols-12 gap-4 px-4 mb-2 text-[10px] font-900 text-ink-500 uppercase tracking-wider">
                        <div class="col-span-6">Producto</div>
                        <div class="col-span-2">Cantidad</div>
                        <div class="col-span-3">Costo Lote (S/)</div>
                        <div class="col-span-1 text-center">Acción</div>
                    </div>

                    <!-- Contenedor para las filas dinámicas -->
                    <div id="contenedor-filas" class="space-y-4 max-h-[35vh] overflow-y-auto pr-2">
                        <!-- Las filas se inyectarán con JS -->
                    </div>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-xs tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.01] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">PROCESAR COMPRA E INCREMENTAR STOCK</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal superpuesto para seleccionar o crear un proveedor desde el registro de ingresos -->
    <div id="modal-seleccionar-proveedor" class="hidden fixed inset-0 z-[60] flex items-center justify-center p-4 bg-black/70 backdrop-blur-sm">
        <div class="w-full max-w-xl max-h-[78vh] bg-ink-800 border border-ink-700 rounded-[2rem] p-6 shadow-2xl overflow-y-auto relative">
            <button onclick="cerrarModalProveedorIngreso()" class="absolute top-5 right-5 w-9 h-9 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <div class="mb-6 pr-10">
                <h3 class="font-display text-xl font-800 italic">
                    Seleccionar o <span class="text-volt">crear proveedor</span>
                </h3>
                <p class="text-ink-400 mt-2 text-sm">Busca un proveedor existente o registra uno nuevo sin salir del proceso de ingreso.</p>
            </div>

            <div class="grid grid-cols-1 gap-4">
                <div class="border border-ink-700 rounded-2xl overflow-hidden bg-ink-900/40">
                    <button type="button" class="accordion-trigger w-full flex items-center justify-between px-4 py-4 text-left" data-target="panel-proveedores">
                        <span class="font-display text-sm uppercase tracking-[0.2em] text-ink-400">Proveedores registrados</span>
                        <span class="text-ink-500 text-lg transition-transform" id="icon-proveedores">▾</span>
                    </button>
                    <div id="panel-proveedores" class="px-4 pb-4 space-y-3">
                        <div class="flex items-center justify-between mb-2">
                            <span id="count-proveedores-picker" class="text-xs text-ink-500">0 proveedores</span>
                        </div>
                        <input type="text" id="input-busqueda-proveedor-picker" placeholder="Buscar por nombre o contacto..." class="w-full bg-ink-800 border border-ink-700 rounded-xl py-3 px-3 text-ink-100 focus:border-volt/50 outline-none">
                        <div id="lista-proveedores-picker" class="space-y-2 max-h-[24vh] overflow-y-auto pr-1"></div>
                    </div>
                </div>

                <div class="border border-ink-700 rounded-2xl overflow-hidden bg-ink-900/40">
                    <button type="button" class="accordion-trigger w-full flex items-center justify-between px-4 py-4 text-left" data-target="panel-crear-proveedor">
                        <span class="font-display text-sm uppercase tracking-[0.2em] text-ink-400">Crear proveedor rápido</span>
                        <span class="text-ink-500 text-lg transition-transform" id="icon-crear-proveedor">▸</span>
                    </button>
                    <div id="panel-crear-proveedor" class="hidden px-4 pb-4">
                        <form id="form-proveedor-ingreso" class="space-y-3">
                            <input type="hidden" name="accion" value="guardarProveedorAjax">
                            <input type="hidden" name="modo" value="new">
                            <input type="text" name="nombre" required placeholder="Nombre de la empresa" class="w-full bg-ink-800 border border-ink-700 rounded-xl py-3 px-3 text-ink-100 focus:border-volt/50 outline-none">
                            <input type="text" name="contacto" required placeholder="Nombre del contacto" class="w-full bg-ink-800 border border-ink-700 rounded-xl py-3 px-3 text-ink-100 focus:border-volt/50 outline-none">
                            <input type="tel" name="telefono" placeholder="Teléfono" class="w-full bg-ink-800 border border-ink-700 rounded-xl py-3 px-3 text-ink-100 focus:border-volt/50 outline-none">
                            <input type="email" name="email" placeholder="Correo electrónico" class="w-full bg-ink-800 border border-ink-700 rounded-xl py-3 px-3 text-ink-100 focus:border-volt/50 outline-none">
                            <button type="submit" class="w-full bg-volt text-ink-950 py-3 rounded-xl font-display font-800 text-xs tracking-[0.2em] hover:bg-volt-dark transition-all uppercase">
                                Crear proveedor
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal superpuesto para seleccionar un producto desde el registro de ingresos -->
    <div id="modal-seleccionar-producto" class="hidden fixed inset-0 z-[70] flex items-center justify-center p-4 bg-black/70 backdrop-blur-sm">
        <div class="w-full max-w-2xl max-h-[80vh] bg-ink-800 border border-ink-700 rounded-[2rem] p-6 shadow-2xl overflow-y-auto relative">
            <button onclick="cerrarModalProductoIngreso()" class="absolute top-5 right-5 w-9 h-9 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <div class="mb-6 pr-10">
                <h3 class="font-display text-xl font-800 italic">
                    Seleccionar <span class="text-volt">producto</span>
                </h3>
                <p class="text-ink-400 mt-2 text-sm">Escribe para buscar y selecciona el producto que vas a ingresar.</p>
            </div>

            <input type="text" id="input-busqueda-producto-picker" placeholder="Buscar producto por nombre..." class="w-full bg-ink-900 border border-ink-700 rounded-xl py-3 px-4 text-ink-100 focus:border-volt/50 outline-none">
            <div id="lista-productos-picker" class="mt-4 space-y-2 max-h-[48vh] overflow-y-auto pr-1"></div>
        </div>
    </div>

    <!-- Modal para Detalle de Ingreso (Observar) -->
    <div id="modal-detalle-ingreso" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalDetalle()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-2">
                Detalle del <span class="text-volt">Ingreso</span>
            </h2>
            <div id="detalle-cabecera" class="mb-6 font-mono text-sm text-ink-400 flex flex-col md:flex-row md:gap-6">
                <!-- Se poblará dinámicamente: ID, Proveedor, Fecha -->
            </div>

            <div class="bg-ink-900/40 border border-ink-700 rounded-2xl overflow-hidden shadow-inner">
                <table class="w-full text-left border-collapse">
                    <thead class="bg-ink-950/50">
                        <tr>
                            <th class="p-4 border-b border-ink-700 font-display text-[9px] uppercase tracking-wider text-ink-500">Producto</th>
                            <th class="p-4 border-b border-ink-700 font-display text-[9px] uppercase tracking-wider text-ink-500 text-center">Cantidad</th>
                            <th class="p-4 border-b border-ink-700 font-display text-[9px] uppercase tracking-wider text-ink-500 text-right">Costo Unit.</th>
                            <th class="p-4 border-b border-ink-700 font-display text-[9px] uppercase tracking-wider text-ink-500 text-right">Total Lote</th>
                        </tr>
                    </thead>
                    <tbody id="detalle-tabla-body" class="divide-y divide-ink-800 text-sm">
                        <!-- Las filas de productos se inyectarán aquí -->
                    </tbody>
                </table>
            </div>

            <div class="mt-6 flex justify-end">
                <button onclick="cerrarModalDetalle()" class="bg-ink-900 border border-ink-700 text-ink-200 px-6 py-3 rounded-xl font-bold hover:bg-ink-700 hover:text-white transition-all text-xs">
                    Cerrar Detalle
                </button>
            </div>
        </div>
    </div>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>

    <!-- 1. Cargar el script del modal PRIMERO para que sus funciones estén disponibles -->
    <script src="${pageContext.request.contextPath}/admin/js/ingresos-modal.js" defer></script>
    <!-- 2. Cargar el script de la página DESPUÉS -->    <script>
        window.ADMIN_URL = '${pageContext.request.contextPath}/admin';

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
                        const idIngresoText = cells[0].textContent.toLowerCase();
                        const proveedorText = cells[1].textContent.toLowerCase();
                        
                        // El ID del proveedor está en el segundo div de la segunda celda
                        const proveedorIdEnFila = cells[1].querySelector('div:last-child').textContent.trim().substring(1);

                        // Comprobar si la fila coincide con la búsqueda y el filtro
                        const matchesSearch = idIngresoText.includes(searchQuery) || proveedorText.includes(searchQuery);
                        const matchesFilter = proveedorIdQuery === "" || proveedorIdEnFila === proveedorIdQuery;

                        if (matchesSearch && matchesFilter) {
                            rows[i].style.display = "";
                            visibleRows++;
                        } else {
                            rows[i].style.display = "none";
                        }
                    }
                }
            }

            inputBusqueda.addEventListener('input', filterTable);
            selectProveedor.addEventListener('change', filterTable);





            // Cargar proveedores en el filtro (y datos para el modal)
            fetch(`${window.ADMIN_URL}?accion=datosParaModalIngreso`) // Usamos la acción unificada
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