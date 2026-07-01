<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Proveedores - TechStore</title>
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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex font-sans">
    <c:set var="paginaActiva" value="proveedores" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Gestión de <span class="text-volt">Proveedores</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Administra los proveedores de tus productos.</p>
            </div>
            <button id="btn-abrir-modal" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Agregar Proveedor
            </button>
        </div>

        <!-- Buscador (funcionalidad JS para filtrar en cliente) -->
        <div class="mb-8">
            <form id="search-form" class="flex gap-4" onsubmit="return false;">
                <input type="text" id="search-input" placeholder="Buscar por nombre, contacto o email..." class="flex-grow bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </form>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Proveedor</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Contacto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="p" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${p.nombre}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">${p.id}</div>
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${p.contacto}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">${p.email} | ${p.telefono}</div>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold ${p.estado == 'ACTIVO' ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}">
                                    ${p.estado}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="abrirModalEditarProveedor('${p.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                        <i class="fas fa-pen-nib text-sm"></i>
                                    </button>
                                    <c:set var="confirmMsg" value="${p.estado == 'ACTIVO' ? '¿Seguro que deseas INHABILITAR a ' : '¿Seguro que deseas HABILITAR a '}" />                                    <c:set var="icon" value="${p.estado == 'ACTIVO' ? 'fa-user-slash' : 'fa-user-check'}" />
                                    <c:set var="color" value="${p.estado == 'ACTIVO' ? 'hover:text-red-500 hover:border-red-500/30' : 'hover:text-green-500 hover:border-green-500/30'}" />
                                    <button title="${p.estado == 'ACTIVO' ? 'Inhabilitar' : 'Habilitar'} Proveedor" onclick="if(confirm('${confirmMsg}${p.nombre}?')) window.location.href='admin?accion=cambiarEstadoProveedor&id=${p.id}'" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 ${color} border border-ink-700 transition-all">
                                        <i class="fas ${icon} text-sm"></i>
                                    </button>
                                    <button title="Eliminar Proveedor Permanentemente" onclick="if(confirm('¡ADVERTENCIA!\n¿Estás seguro de que deseas ELIMINAR PERMANENTEMENTE a ${p.nombre}?\nEsta acción solo funcionará si el proveedor no tiene productos asociados.')) window.location.href='admin?accion=eliminarProveedor&id=${p.id}'" 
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

    <!-- Modal para Proveedor -->
    <div id="modal-proveedor" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalProveedor()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-8">
                <span id="modal-title-accion">Registrar</span> <span class="text-volt">Proveedor</span>
            </h2>

            <form id="form-proveedor" class="space-y-6">
                <input type="hidden" name="accion" value="guardarProveedorAjax">
                <input type="hidden" name="modo" value="new">
                
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID Proveedor</label>
                    <input type="text" name="id" id="form-id-proveedor" readonly required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 font-mono opacity-50 cursor-not-allowed">
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre de la Empresa</label>
                        <input type="text" name="nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" placeholder="Ej: Tech Distribuciones S.A.C.">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre del Contacto</label>
                        <input type="text" name="contacto" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" placeholder="Ej: Ana Torres" pattern="[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\s]+" oninvalid="this.setCustomValidity('Solo puede contener letras.')" oninput="this.setCustomValidity('')">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Teléfono</label>
                        <input type="text" name="telefono" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" maxlength="9" minlength="9" pattern="\d{9}" oninvalid="this.setCustomValidity('El teléfono debe tener 9 dígitos.')" oninput="this.setCustomValidity('')">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Email</label>
                        <input type="email" name="email" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none" placeholder="contacto@empresa.com" pattern="[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}" oninvalid="this.setCustomValidity('Ingrese un correo válido.')" oninput="this.setCustomValidity('')">
                    </div>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">Registrar Proveedor</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>

    <!-- Notificaciones de resultado de eliminación -->
    <c:if test="${not empty param.res}">
        <c:set var="isOk" value="${param.res == 'del_ok'}" />
        <div id="toast-notif" class="fixed bottom-10 right-10 flex items-center gap-4 p-5 rounded-[1.5rem] shadow-2xl border toast-anim z-50 
            ${isOk ? 'bg-volt text-ink-950 border-volt/40' : 'bg-red-500 text-white border-red-400 shadow-red-900/20'}">
            <div class="w-10 h-10 rounded-full ${isOk ? 'bg-black/10' : 'bg-white/20'} flex items-center justify-center">
                <i class="fas ${isOk ? 'fa-check' : 'fa-triangle-exclamation'}"></i>
            </div>
            <div>
                <p class="font-display font-900 text-xs tracking-[0.2em] uppercase">
                    ${isOk ? '¡Operación Exitosa!' : '¡Acción Denegada!'}
                </p>
                <p class="text-[11px] font-bold opacity-90 leading-tight">
                    <c:choose>
                        <c:when test="${param.res == 'del_ok'}">El proveedor se ha eliminado correctamente.</c:when>
                        <c:when test="${param.res == 'del_error'}">No se puede eliminar un proveedor que tiene productos asociados.</c:when>
                    </c:choose>
                </p>
            </div>
        </div>
    </c:if>

    <script src="${pageContext.request.contextPath}/admin/js/proveedores-modal.js" defer></script>
    <script>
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
        document.addEventListener('DOMContentLoaded', updateThemeUI);

        // Búsqueda en tiempo real (filtrado del lado del cliente)
        const searchInput = document.getElementById('search-input');
        const tableBody = document.getElementById('table-body');
        const rows = tableBody.getElementsByTagName('tr');

        searchInput.addEventListener('input', function () {
            const query = searchInput.value.toLowerCase();
            for (let i = 0; i < rows.length; i++) {
                const cells = rows[i].getElementsByTagName('td');
                const providerName = cells[0].textContent.toLowerCase();
                const contactInfo = cells[1].textContent.toLowerCase();
                if (providerName.includes(query) || contactInfo.includes(query)) {
                    rows[i].style.display = "";
                } else {
                    rows[i].style.display = "none";
                }
            }
        });

        // Animación de salida para el toast de eliminación
        const toast = document.getElementById('toast-notif');
        if (toast) {
            setTimeout(() => {
                toast.style.transition = 'all 0.6s cubic-bezier(0.4, 0, 0.2, 1)';
                toast.style.opacity = '0';
                toast.style.transform = 'translateX(100px)';
                setTimeout(() => {
                    toast.remove();
                    window.history.replaceState({}, document.title, window.location.pathname);
                }, 600);
            }, 5000);
        }
    </script>
</body>
</html>