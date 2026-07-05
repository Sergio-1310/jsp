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
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <script src="js/resenas.js"></script>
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
                <c:when test="${not empty productosConResenas}">
                <c:forEach var="pr" items="${productosConResenas}">
            <div class="bg-ink-800 border border-ink-700 rounded-[2rem] p-6 md:p-8 shadow-xl transition-all hover:border-volt/30">
                <!-- Cabecera: el producto -->
                <div class="flex flex-col sm:flex-row gap-6 pb-6 border-b border-ink-700/70 mb-6">
                    <div class="w-20 h-20 sm:w-24 sm:h-24 bg-ink-700 border border-ink-700 rounded-2xl flex items-center justify-center overflow-hidden flex-shrink-0">
                        <c:choose>
                            <c:when test="${not empty pr.producto.imagen && pr.producto.imagen ne 'null'}">
                                <img src="img/${pr.producto.imagen}" alt="${pr.producto.nombre}" class="w-full h-full object-cover">
                            </c:when>
                            <c:otherwise>
                                <span class="font-display text-4xl font-800 text-ink-500 select-none">
                                    ${fn:substring(pr.producto.nombre, 0, 1)}
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="flex-1 flex flex-col justify-center">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Producto</span>
                        <a href="productos?id=${pr.producto.id}" class="text-ink-50 font-bold text-lg hover:text-volt transition-colors" title="Ver producto">
                            ${pr.producto.nombre}
                        </a>
                        <span class="text-ink-500 text-xs mt-1">
                            ${fn:length(pr.resenas)} reseña<c:if test="${fn:length(pr.resenas) ne 1}">s</c:if> escrita<c:if test="${fn:length(pr.resenas) ne 1}">s</c:if>
                        </span>
                    </div>
                </div>

                <!-- Todas las reseñas que escribí de este producto -->
                <div class="space-y-4">
                    <c:forEach var="r" items="${pr.resenas}">
                    <div class="bg-ink-900/50 rounded-2xl p-5 border border-ink-700/50">
                        <div class="flex flex-col md:flex-row justify-between gap-2 mb-3">
                            <div class="flex items-center gap-2">
                                <div class="w-2 h-2 rounded-full bg-volt"></div>
                                <h4 class="text-volt font-display font-800 text-sm uppercase">${r.asunto}</h4>
                            </div>
                            <p class="text-ink-300 text-xs"><fmt:formatDate value="${r.fecha}" pattern="dd/MM/yyyy HH:mm"/></p>
                        </div>
                        <p class="text-ink-100 text-sm leading-relaxed italic">
                            "${r.descripcion}"
                        </p>
                        <div class="mt-4 flex justify-between items-center">
                            <span class="px-3 py-1 bg-volt/5 border border-volt/10 text-volt/60 rounded-full text-[10px] font-bold uppercase tracking-widest">
                                ${r.estado}
                            </span>
                            <a href="#" onclick="return openEditComentario('${r.id}');" class="text-xs text-ink-400 hover:text-volt font-bold transition-colors flex items-center gap-2">
                                <i class="fas fa-edit"></i> Editar
                            </a>

                        </div>
                    </div>
                    </c:forEach>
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
    <!-- Modal de edición (requerido por js/resenas.js) -->
    <div id="review-edit-modal" class="hidden fixed inset-0 bg-ink-950/70 items-center justify-center z-50">
        <div class="bg-ink-800 border border-ink-700 rounded-[2rem] w-full max-w-lg p-6 md:p-8 dark:bg-ink-800">
            <div class="flex items-start justify-between mb-6">
                <div>
                    <h3 class="text-ink-50 font-display font-800 text-xl">Editar reseña</h3>
                    <p class="text-ink-400 text-sm mt-1">Actualiza asunto y descripción.</p>
                </div>
                <button type="button" class="text-ink-300 hover:text-ink-50" onclick="(function(){const m=document.getElementById('review-edit-modal'); if(m){m.classList.add('hidden'); m.classList.remove('flex');}})();">✕</button>
            </div>

            <input id="modal-edit-id" type="hidden" value="" />

            <div class="space-y-4">
                <div>
                    <label class="block text-ink-300 text-xs font-bold uppercase tracking-widest mb-2" for="modal-edit-asunto">Asunto</label>
                    <input id="modal-edit-asunto" type="text" class="w-full bg-ink-900/50 border border-ink-700 rounded-2xl px-4 py-3 text-ink-50" maxlength="80" />
                </div>
                <div>
                    <label class="block text-ink-300 text-xs font-bold uppercase tracking-widest mb-2" for="modal-edit-descripcion">Descripción</label>
                    <textarea id="modal-edit-descripcion" rows="5" class="w-full bg-ink-900/50 border border-ink-700 rounded-2xl px-4 py-3 text-ink-50" maxlength="500"></textarea>
                </div>
            </div>

            <div class="mt-6 flex items-center justify-end gap-3">
                <button type="button" class="px-5 py-3 rounded-2xl border border-ink-700 text-ink-300 hover:text-ink-50 hover:bg-ink-900/20 dark:hover:bg-ink-900/20" onclick="(function(){const m=document.getElementById('review-edit-modal'); if(m){m.classList.add('hidden'); m.classList.remove('flex');}})();">Cancelar</button>
                <button type="button" class="px-6 py-3 rounded-2xl bg-volt text-ink-950 font-display font-800 hover:bg-volt-dark" onclick="submitEditComentario();">Guardar</button>
            </div>
        </div>
    </div>

    <%@ include file="footer.jsp" %>
</body>
</html>

