<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty p}"><c:redirect url="productos"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>${p.nombre} - TechStore</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <main class="max-w-6xl mx-auto px-6 py-12">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-12 mb-20">
            <!-- Imagen del Producto -->
            <div class="bg-ink-800 border border-ink-600 rounded-3xl aspect-square flex items-center justify-center overflow-hidden font-display text-9xl text-ink-600">
                <c:choose>
                    <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                    <c:otherwise>${fn:substring(p.nombre, 0, 1)}</c:otherwise>
                </c:choose>
            </div>

            <!-- Info del Producto -->
            <div class="flex flex-col justify-center">
                <span class="text-xs font-900 text-volt uppercase tracking-[0.2em] mb-2">${not empty p.categoria ? p.categoria.nombre : "Sin Categoría"}</span>
                <h1 class="font-display text-4xl font-800 text-ink-100 mb-4">${p.nombre}</h1>
                <p class="text-ink-300 leading-relaxed mb-6">${p.descripcion}</p>

                

                <div class="font-display text-5xl font-800 text-volt mb-8">S/ ${p.precio}</div>

                <div class="flex items-center gap-6 p-6 bg-ink-800 border border-ink-600 rounded-2xl">
                    <div class="flex flex-col">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-2">Cantidad</span>
                        <select id="qty-selector" class="bg-ink-700 border border-ink-500 rounded-lg px-3 py-2 text-sm outline-none focus:border-volt">
                            <c:forEach var="v" begin="1" end="${p.stock < 10 ? p.stock : 10}">
                                <option value="${v}">${v}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="flex-1">
                        <p class="text-xs font-bold mb-3 ${p.stock < 10 ? 'text-yellow-400' : 'text-ink-400'}">
                            <c:choose>
                                <c:when test="${p.stock == 0}">
                                    <span class="text-red-400">Producto agotado</span>
                                </c:when>
                                <c:when test="${p.stock < 10}">
                                    Solo ${p.stock} unidades disponibles
                                </c:when>
                                <c:otherwise>
                                    Más de 10 unidades disponibles
                                </c:otherwise>
                            </c:choose>
                        </p>
                        <c:choose>
                            <c:when test="${p.stock > 0}">
                                <button onclick="addToCart('${p.id}')" class="w-full bg-volt text-ink-950 py-3 rounded-xl font-display font-800 hover:bg-volt-dark transition-all">AÑADIR AL CARRITO</button>
                            </c:when>
                            <c:otherwise>
                                <button disabled class="w-full bg-ink-700 text-ink-500 py-3 rounded-xl font-display font-800 cursor-not-allowed">SIN STOCK</button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>

        <!-- Comentarios -->
        <div class="border-t border-ink-700 pt-12">
            <h2 class="font-display text-2xl font-800 mb-8 uppercase tracking-widest">Reseñas de clientes</h2>
            
            <div id="comments-container" class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <c:forEach var="c" items="${comentarios}" varStatus="status">
                <div class="comment-item bg-ink-800/50 border border-ink-700 p-6 rounded-2xl ${status.index >= 6 ? 'hidden' : ''}">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <p class="text-sm font-bold text-ink-100">${c.usuario.nombre} ${c.usuario.apellido}</p>
                            <p class="text-[10px] text-ink-500"><fmt:formatDate value="${c.fecha}" pattern="dd MMM, yyyy"/></p>
                        </div>
                    </div>
                    <p class="text-volt text-xs font-bold uppercase mb-2">${c.asunto}</p>
                    <p class="text-sm text-ink-300 italic">"${c.descripcion}"</p>
                </div>
                </c:forEach>
            </div>

            <c:choose>
                <c:when test="${fn:length(comentarios) > 6}">
            <div class="mt-10 text-center">
                <button id="btn-load-more" onclick="showAllComments()" class="text-xs font-900 text-ink-400 border border-ink-600 px-8 py-3 rounded-full hover:text-ink-50 hover:border-volt transition-all">MOSTRAR MÁS COMENTARIOS</button>
            </div>
                </c:when>
                <c:when test="${empty comentarios}">
                <p class="text-center text-ink-500 italic py-10 border border-dashed border-ink-700 rounded-3xl">Aún no hay reseñas para este producto.</p>
                </c:when>
            </c:choose>
        </div>
    </main>

    <script>
        function showAllComments() {
            document.querySelectorAll('.comment-item.hidden').forEach(el => el.classList.remove('hidden'));
            document.getElementById('btn-load-more').style.display = 'none';
        }
    </script>
    <%@ include file="footer.jsp" %>
</body>
</html>