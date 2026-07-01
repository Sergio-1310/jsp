<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Usuarios - TechStore</title>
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
    <c:set var="paginaActiva" value="usuarios" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Gestión de <span class="text-volt">Usuarios</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Administra el acceso y los roles de los usuarios del sistema.</p>
            </div>
            <button id="btn-abrir-modal" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Agregar Usuario
            </button>
        </div>

        <!-- Buscador -->
        <div class="mb-8">
            <form action="admin" method="GET" id="search-form" class="flex gap-4">
                <input type="hidden" name="accion" value="usuarios">
                <input type="text" name="q" id="search-input" value="${q}" placeholder="Buscar por nombre, apellido o email..." class="flex-grow bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </form>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Usuario</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Contacto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Rol</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="u" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${u.nombre} ${u.apellido}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">DNI: ${u.dni}</div>
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${u.email}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">${u.telefono}</div>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold 
                                    ${u.rol == 'ADMIN' ? 'bg-volt/20 text-volt' : (u.rol == 'EMPLEADO' ? 'bg-cyan-500/20 text-cyan-400' : 'bg-ink-700 text-ink-300')}">
                                    ${u.rol}
                                </span>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold ${u.estado == 'ACTIVO' ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}">
                                    ${u.estado}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="abrirModalEditarUsuario('${u.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                        <i class="fas fa-pen-nib text-sm"></i>
                                    </button>
                                    <c:if test="${u.rol != 'ADMIN' && u.rol != 'EMPLEADO' && sessionScope.usuario.id != u.id}">
                                        <c:set var="confirmMsg" value="${u.estado == 'ACTIVO' ? '¿Seguro que deseas INHABILITAR a ' : '¿Seguro que deseas HABILITAR a '}" />
                                        <c:set var="icon" value="${u.estado == 'ACTIVO' ? 'fa-user-slash' : 'fa-user-check'}" />
                                        <c:set var="color" value="${u.estado == 'ACTIVO' ? 'hover:text-red-500 hover:border-red-500/30' : 'hover:text-green-500 hover:border-green-500/30'}" />
                                        <button title="${u.estado == 'ACTIVO' ? 'Inhabilitar' : 'Habilitar'} Usuario" onclick="if(confirm('${confirmMsg}${u.nombre}?')) window.location.href='admin?accion=cambiarEstadoUsuario&id=${u.id}'" 
                                                class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 ${color} border border-ink-700 transition-all">
                                            <i class="fas ${icon} text-sm"></i>
                                        </button>
                                        <button title="Eliminar Usuario Permanentemente" onclick="if(confirm('¡ADVERTENCIA!\n¿Estás seguro de que deseas ELIMINAR PERMANENTEMENTE a ${u.nombre}?\nEsta acción no se puede deshacer.')) window.location.href='admin?accion=eliminarUsuario&id=${u.id}'" 
                                                class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
                                            <i class="fas fa-trash-alt text-sm"></i>
                                        </button>
                                    </c:if>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal para Nuevo Usuario -->
    <div id="modal-nuevo-usuario" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalNuevoUsuario()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>

            <h2 class="font-display text-3xl font-800 italic mb-8">
                <span id="modal-title-accion">Registrar</span> <span class="text-volt">Usuario</span>
            </h2>

            <form id="form-nuevo-usuario" class="space-y-6">
                <input type="hidden" name="accion" value="guardarUsuarioAjax">
                <input type="hidden" name="modo" value="new">
                <input type="hidden" name="id" id="form-id-usuario">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <!-- Nombre -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombres</label>
                        <input type="text" name="nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" placeholder="Ej: Juan" pattern="[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\s]+" oninvalid="this.setCustomValidity('El nombre solo puede contener letras.')" oninput="this.setCustomValidity('')">
                    </div>

                    <!-- Apellido -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Apellidos</label>
                        <input type="text" name="apellido" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" placeholder="Ej: Pérez" pattern="[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\s]+" oninvalid="this.setCustomValidity('El apellido solo puede contener letras.')" oninput="this.setCustomValidity('')">
                    </div>

                    <!-- DNI -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">DNI</label>
                        <input type="text" name="dni" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" maxlength="8" minlength="8" pattern="\d{8}" oninvalid="this.setCustomValidity('El DNI debe tener 8 dígitos.')" oninput="this.setCustomValidity('')">
                    </div>

                    <!-- Teléfono -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Teléfono</label>
                        <input type="text" name="telefono" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" maxlength="9" minlength="9" pattern="9\d{8}" oninvalid="this.setCustomValidity('Debe ser un celular válido (9 dígitos, empieza con 9).')" oninput="this.setCustomValidity('')">
                    </div>
                </div>

                <!-- Email -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Correo Electrónico</label>
                    <input type="email" name="email" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" placeholder="usuario@dominio.com" pattern="[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}" oninvalid="this.setCustomValidity('Ingrese un correo electrónico válido.')" oninput="this.setCustomValidity('')">
                </div>

                <!-- Contraseña -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Contraseña</label>
                    <input type="password" name="contrasena" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" placeholder="Dejar en blanco para no cambiar" minlength="8" pattern="^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$" oninvalid="this.setCustomValidity('Mín. 8 caracteres, 1 mayúscula, 1 número y 1 símbolo.')" oninput="this.setCustomValidity('')">
                </div>

                <!-- Rol -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Rol Asignado</label>
                    <div class="relative">
                        <select name="rol" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 pr-12 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none shadow-sm">
                            <option value="CLIENTE">CLIENTE</option>
                            <option value="ADMIN">ADMIN</option>
                            <option value="EMPLEADO">EMPLEADO</option>
                        </select>
                        <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center pr-4 text-ink-500">
                            <i class="fas fa-chevron-down"></i>
                        </div>
                    </div>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">Registrar Usuario</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>

    <script src="${pageContext.request.contextPath}/admin/js/usuarios-modal.js" defer></script>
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
            html.classList.toggle('dark');
            localStorage.setItem('theme', html.classList.contains('dark') ? 'dark' : 'light');
            updateThemeUI();
        }
        document.addEventListener('DOMContentLoaded', updateThemeUI);

        // Búsqueda en tiempo real
        const searchInput = document.getElementById('search-input');
        const tableBody = document.getElementById('table-body');
        let searchTimeout;

        searchInput.addEventListener('input', function () {
            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(() => {
                const query = searchInput.value;
                const url = new URL(window.location);
                url.searchParams.set('accion', 'usuarios');
                url.searchParams.set('q', query);
                
                fetch(url)
                    .then(response => response.text())
                    .then(html => {
                        const parser = new DOMParser();
                        const doc = parser.parseFromString(html, 'text/html');
                        tableBody.innerHTML = doc.getElementById('table-body').innerHTML;
                    });
            }, 300);
        });
    </script>
</body>
</html>