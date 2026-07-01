<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty usuario}"><c:redirect url="login.jsp"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mis Pedidos - TechStore</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-5xl mx-auto py-12 px-6">
        <header class="mb-10">
            <h1 class="font-display text-4xl font-800 text-ink-50 uppercase tracking-tight">Historial de <span class="text-volt">Pedidos</span></h1>
            <p class="text-ink-400 mt-2">Gestiona y revisa el detalle de todas tus compras.</p>
        </header>

        <div class="space-y-8">
            <c:choose>
                <c:when test="${not empty pedidos}">
                <c:forEach var="p" items="${pedidos}">
            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] overflow-hidden shadow-xl transition-all hover:border-volt/30">
                <!-- Cabecera de la tarjeta -->
                <div class="p-6 md:p-8 border-b border-ink-700 flex flex-wrap justify-between items-center gap-4 bg-ink-900/30">
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">ID Pedido</span>
                        <h3 class="font-mono font-bold text-ink-50 text-lg">#${p.id}</h3>
                    </div>
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Fecha</span>
                        <p class="text-ink-100 font-semibold text-sm"><fmt:formatDate value="${p.fecha}" pattern="dd/MM/yyyy HH:mm"/></p>
                    </div>
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Estado</span>
                        <span class="px-4 py-1.5 bg-volt/10 border border-volt/20 text-volt rounded-full text-[10px] font-900 uppercase tracking-wider">${p.estado}</span>
                    </div>
                    <div class="text-right">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Total Pagado</span>
                        <p class="text-volt font-display font-800 text-2xl">S/ <fmt:formatNumber value="${p.monto}" pattern="#,##0.00"/></p>
                    </div>
                </div>

                <!-- Detalle del Pedido -->
                <div class="p-6 md:p-8 grid grid-cols-1 lg:grid-cols-2 gap-8">
                    <!-- Columna: Productos -->
                    <div>
                        <h4 class="text-ink-50 font-bold mb-4 flex items-center gap-2 text-sm uppercase tracking-widest">
                            <svg class="w-4 h-4 text-volt" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"/></svg>
                            Artículos Comprados
                        </h4>
                        <div class="mb-4">
                            <button class="text-xs font-900 text-ink-400 border border-ink-600 px-4 py-2 rounded-full hover:text-ink-50 hover:border-volt transition-all" onclick="openOrderModal('${p.id}')">VER ARTÍCULOS</button>
                        </div>
                        <div class="space-y-3">
                            <c:forEach var="det" items="${p.detalles}">
                                <div class="flex justify-between items-center bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                                    <span class="text-ink-100 text-sm font-medium">${det.nombre} <span class="text-ink-500 ml-2">x${det.cantidad}</span></span>
                                    <span class="text-ink-50 font-bold text-sm">S/ <fmt:formatNumber value="${det.precio * det.cantidad}" pattern="#,##0.00"/></span>
                                </div>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- Columna: Envío y Pago -->
                    <div class="space-y-6">
                        <div class="bg-ink-900/50 p-6 rounded-3xl border border-ink-600">
                            <h4 class="text-ink-400 text-[10px] font-900 uppercase tracking-[0.2em] mb-3">Dirección de Destino</h4>
                            <p class="text-ink-50 font-bold">${p.direccion}</p>
                            <p class="text-ink-300 text-sm">${p.ciudad}</p>
                            <c:if test="${not empty p.referencia}"><p class="text-ink-500 text-xs italic mt-2">Ref: ${p.referencia}</p></c:if>
                        </div>
                        <div class="bg-ink-900/50 p-6 rounded-3xl border border-ink-600">
                            <h4 class="text-ink-400 text-[10px] font-900 uppercase tracking-[0.2em] mb-3">Método de Pago</h4>
                            <div class="flex items-center gap-3">
                                <div class="w-8 h-8 bg-volt/10 rounded-lg flex items-center justify-center text-volt"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z"/></svg></div>
                                <p class="text-ink-50 font-semibold text-sm">${p.metodo_pago}</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
                </c:forEach>
                </c:when>
                <c:otherwise>
            <div class="text-center py-20 bg-ink-800 border border-ink-600 rounded-[3rem]">
                <div class="w-20 h-20 bg-ink-700 rounded-full flex items-center justify-center mx-auto mb-6">
                    <svg class="w-10 h-10 text-ink-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"/></svg>
                </div>
                <h2 class="font-display text-2xl font-800 text-ink-50 mb-2">Aún no tienes pedidos</h2>
                <p class="text-ink-400 mb-8">¡Explora nuestra tienda y encuentra la tecnología que necesitas!</p>
                <a href="productos.jsp" class="inline-block bg-volt text-ink-950 px-10 py-4 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">VER CATÁLOGO</a>
            </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
    <!-- Order details modal -->
    <div id="order-modal" class="fixed inset-0 bg-black/60 hidden items-center justify-center z-50">
        <div class="bg-ink-900 rounded-3xl w-full max-w-3xl p-6 mx-4">
            <div class="flex justify-between items-center mb-4">
                <h3 class="text-ink-50 font-bold text-lg">Detalle del pedido <span id="modal-order-id" class="font-mono text-ink-400 ml-2"></span></h3>
                <button onclick="closeOrderModal()" class="text-ink-400">Cerrar</button>
            </div>
            <div id="modal-order-content" class="space-y-3 max-h-72 overflow-auto mb-4"></div>
            <div id="modal-review-form" class="hidden">
                <h4 class="text-ink-300 text-sm mb-2">Dejar reseña para: <span id="modal-product-name" class="text-ink-50 font-bold"></span></h4>
                <input type="hidden" id="modal-pedido-detalle-id">
                <input type="text" id="modal-asunto" placeholder="Asunto" class="w-full mb-3 p-3 rounded-lg bg-ink-800 border border-ink-700" />
                <textarea id="modal-descripcion" rows="4" placeholder="Escribe tu reseña..." class="w-full p-3 rounded-lg bg-ink-800 border border-ink-700 mb-3"></textarea>
                <div class="flex justify-end gap-3">
                    <button onclick="submitReview()" class="bg-volt text-ink-950 px-6 py-2 rounded-2xl">ENVIAR RESEÑA</button>
                    <button onclick="hideReviewForm()" class="px-6 py-2 rounded-2xl border border-ink-600">CANCELAR</button>
                </div>
            </div>
        </div>
    </div>

    <script src="js/pedidos.js"></script>
    <%@ include file="footer.jsp" %>
</body>
</html>
