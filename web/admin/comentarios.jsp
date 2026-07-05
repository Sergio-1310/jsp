<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Comentarios - TechStore</title>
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
    <c:set var="paginaActiva" value="comentarios" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Gestión de <span class="text-volt">Comentarios</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Modera los comentarios de los clientes sobre los productos.</p>
            </div>
        </div>

        <!-- Buscador y Filtros -->
        <div class="mb-8 flex flex-col md:flex-row gap-4">
            <form action="admin" method="GET" class="flex-grow">
                <input type="hidden" name="accion" value="comentarios">
                <input type="text" name="q" value="${q}" placeholder="Buscar por asunto, usuario, producto..." class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </form>
            <form action="admin" method="GET" class="flex-shrink-0">
                 <input type="hidden" name="accion" value="comentarios">
                 <select name="estado" onchange="this.form.submit()" class="w-full md:w-64 bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                    <option value="" ${empty estado ? 'selected' : ''}>-- Todos los Estados --</option>
                    <option value="ACTIVO" ${estado == 'ACTIVO' ? 'selected' : ''}>Activos</option>
                    <option value="INACTIVO" ${estado == 'INACTIVO' ? 'selected' : ''}>Inactivos</option>
                 </select>
            </form>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">ID</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Comentario</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Usuario / Producto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Fecha</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="c" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-sm text-ink-400">
                                ${c.id}
                            </td>
                            <td class="p-6 max-w-sm">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${c.asunto}</div>
                                <div class="text-xs text-ink-400 mt-1 line-clamp-2">${c.descripcion}</div>
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${c.usuario.nombre} ${c.usuario.apellido}</div>
                                <div class="text-[11px] text-ink-500 mt-1">Sobre: ${c.producto.nombre}</div>
                            </td>
                            <td class="p-6 font-mono text-sm text-ink-400">
                                <fmt:formatDate value="${c.fecha}" pattern="dd/MM/yyyy HH:mm"/>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold 
                                    ${c.estado == 'ACTIVO' ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}">
                                    ${c.estado}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <c:set var="confirmMsg" value="${c.estado == 'ACTIVO' ? '¿Seguro que deseas DESACTIVAR este comentario?' : '¿Seguro que deseas ACTIVAR este comentario?'}" />
                                    <c:set var="icon" value="${c.estado == 'ACTIVO' ? 'fa-eye-slash' : 'fa-eye'}" />
                                    <c:set var="color" value="${c.estado == 'ACTIVO' ? 'hover:text-yellow-400 hover:border-yellow-400/30' : 'hover:text-green-400 hover:border-green-400/30'}" />
                                    <button onclick="toggleComentario('${c.id}', '${c.estado}')" title="${c.estado == 'ACTIVO' ? 'Desactivar' : 'Activar'}" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 ${color} border border-ink-700 transition-all">
                                        <i class="fas ${icon} text-sm"></i>
                                    </button>
                                    <button title="Eliminar Comentario" onclick="eliminarComentario('${c.id}')" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
                                        <i class="fas fa-trash-alt text-sm"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty lista}">
                        <tr>
                            <td colspan="5" class="p-10 text-center text-ink-500 italic">No se encontraron comentarios con los filtros actuales.</td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Contenedor para Toasts -->
    <div id="toast-container" class="fixed top-10 right-10 z-[100] space-y-3"></div>
    <script src="${pageContext.request.contextPath}/admin/js/comentarios.js" defer></script>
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
    </script>
</body>
</html>