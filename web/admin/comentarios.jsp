<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Comentarios - TechStore</title>
    <%@ include file="../logo.jsp" %>
    <script>
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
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
                    Moderación de <span class="text-volt">Comentarios</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Revisa, oculta o elimina los comentarios de productos cuando sea necesario.</p>
            </div>
        </div>

        <div class="mb-8 flex flex-col md:flex-row gap-4">
            <div class="flex-grow">
                <input type="text" id="input-busqueda" placeholder="Buscar por producto, usuario o texto del comentario..." class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </div>
            <div class="w-full md:w-64">
                <select id="select-estado" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                    <option value="">Todos los estados</option>
                    <option value="ACTIVO">ACTIVOS</option>
                    <option value="INACTIVO">OCULTOS</option>
                </select>
            </div>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">ID</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Producto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Usuario</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Comentario</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Fecha</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="c" items="${comentarios}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-volt">${c.id}</td>
                            <td class="p-6">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${c.producto_nombre}</div>
                            </td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${c.usuarioNombre} ${c.usuarioApellido}</div>
                            </td>
                            <td class="p-6">
                                <div class="text-ink-100 font-medium">${c.asunto}</div>
                                <p class="text-sm text-ink-400 mt-2 line-clamp-3">${c.descripcion}</p>
                            </td>
                            <td class="p-6 font-mono text-ink-400 text-sm">
                                <fmt:formatDate value="${c.fecha}" pattern="dd/MM/yyyy HH:mm"/>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold ${c.estado == 'ACTIVO' ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}">
                                    ${c.estado}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="toggleComentario('${c.id}', '${c.estado}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                        <i class="fas ${c.estado == 'ACTIVO' ? 'fa-eye-slash' : 'fa-eye'} text-sm"></i>
                                    </button>
                                    <button onclick="eliminarComentario('${c.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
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

    <script src="${pageContext.request.contextPath}/admin/js/comentarios.js" defer></script>
</body>
</html>
