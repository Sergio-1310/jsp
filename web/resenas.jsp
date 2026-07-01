<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mis Reseñas - TechStore</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-4xl mx-auto py-12 px-6">
        <header class="mb-10">
            <h1 class="font-display text-4xl font-800 text-ink-50 uppercase tracking-tight">Mis <span class="text-volt">Reseñas</span></h1>
            <p class="text-ink-400 mt-2">Aquí puedes ver todos los comentarios que has compartido.</p>
        </header>

        <div class="grid grid-cols-1 gap-6">
            <c:choose>
                <c:when test="${not empty resenas}">
                <c:forEach var="r" items="${resenas}">
            <div class="bg-ink-800 border border-ink-700 rounded-[2rem] p-6 md:p-8 shadow-xl transition-all hover:border-volt/30 flex flex-col sm:flex-row gap-6">
                <!-- Imagen/Placeholder del Producto -->
                <div class="w-20 h-20 sm:w-24 sm:h-24 bg-ink-700 border border-ink-700 rounded-2xl flex items-center justify-center overflow-hidden flex-shrink-0">
                    <c:choose>
                        <c:when test="${not empty r.imagen && r.imagen ne 'null'}">
                            <img src="img/${r.imagen}" alt="${r.producto_nombre}" class="w-full h-full object-cover">
                        </c:when>
                        <c:otherwise>
                            <span class="font-display text-4xl font-800 text-ink-500 select-none">
                                ${fn:substring(r.producto_nombre, 0, 1)}
                            </span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Contenido de la Reseña -->
                    <div class="flex-1">
                        <div class="flex justify-end mb-2">
                            <button class="text-xs px-3 py-1 border border-ink-600 rounded-full" onclick="openEditModal('${r.id}')">Editar</button>
                        </div>
                    <div class="flex flex-col md:flex-row justify-between gap-2 mb-4">
                        <div class="flex-1">
                            <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Producto</span>
                            <h3 class="text-ink-50 font-bold text-lg">${r.producto_nombre}</h3>
                        </div>
                        <div class="md:text-right">
                            <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Fecha</span>
                            <p class="text-ink-300 text-xs"><fmt:formatDate value="${r.fecha}" pattern="dd/MM/yyyy HH:mm"/></p>
                        </div>
                    </div>

                    <div class="bg-ink-900/50 rounded-2xl p-5 border border-ink-700/50">
                        <div class="flex items-center gap-2 mb-3">
                            <div class="w-2 h-2 rounded-full bg-volt"></div>
                            <h4 class="text-volt font-display font-800 text-sm uppercase">${r.asunto}</h4>
                        </div>
                        <p class="text-ink-100 text-sm leading-relaxed italic">
                            "${r.descripcion}"
                        </p>
                    </div>
                    
                    <div class="mt-4 flex justify-end">
                        <span class="px-3 py-1 bg-volt/5 border border-volt/10 text-volt/60 rounded-full text-[10px] font-bold uppercase tracking-widest">
                            ${r.estado}
                        </span>
                    </div>
                </div>
            </div>
                </c:forEach>
                </c:when>
                <c:otherwise>
            <div class="text-center py-20 bg-ink-800 border border-ink-700 rounded-[3rem]">
                <div class="w-20 h-20 bg-ink-700 rounded-full flex items-center justify-center mx-auto mb-6">
                    <svg class="w-10 h-10 text-ink-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"></path></svg>
                </div>
                <h2 class="font-display text-2xl font-800 text-ink-50 mb-2">Aún no has escrito reseñas</h2>
                <p class="text-ink-400 mb-8">¡Tus opiniones ayudan a otros compradores a elegir mejor!</p>
                <a href="pedidos?accion=verMisPedidos" class="inline-block bg-volt text-ink-950 px-10 py-4 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">VER MIS COMPRAS</a>
            </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
    <!-- Edit review modal -->
    <div id="edit-modal" class="fixed inset-0 bg-black/60 hidden items-center justify-center z-50">
        <div class="bg-ink-900 rounded-3xl w-full max-w-2xl p-6 mx-4">
            <div class="flex justify-between items-center mb-4">
                <h3 class="text-ink-50 font-bold text-lg">Editar reseña</h3>
                <button onclick="closeEditModal()" class="text-ink-400">Cerrar</button>
            </div>
            <input type="hidden" id="edit-comment-id">
            <input type="text" id="edit-asunto" placeholder="Asunto" class="w-full mb-3 p-3 rounded-lg bg-ink-800 border border-ink-700" />
            <textarea id="edit-descripcion" rows="5" placeholder="Descripción" class="w-full p-3 rounded-lg bg-ink-800 border border-ink-700 mb-3"></textarea>
            <div class="flex justify-end gap-3">
                <button onclick="submitEdit()" class="bg-volt text-ink-950 px-6 py-2 rounded-2xl">GUARDAR</button>
                <button onclick="closeEditModal()" class="px-6 py-2 rounded-2xl border border-ink-600">CANCELAR</button>
            </div>
        </div>
    </div>

    <script src="js/resenas.js"></script>
    <%@ include file="footer.jsp" %>
</body>
</html>