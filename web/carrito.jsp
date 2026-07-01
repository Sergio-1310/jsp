<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty usuario}"><c:redirect url="login.jsp"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Mi Carrito</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-7xl mx-auto py-12 px-6">
        <h1 class="font-display text-4xl font-800 text-volt mb-10">CARRITO DE COMPRAS</h1>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8 items-start">
            <!-- CONTENIDO DEL CARRITO (IZQUIERDA) -->
            <div class="lg:col-span-2 space-y-4">
                <div class="flex items-center justify-between bg-ink-800/50 p-4 rounded-2xl border border-ink-700 mb-2">
                    <label class="flex items-center gap-3 cursor-pointer">
                        <input type="checkbox" id="select-all" class="w-5 h-5 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt" onchange="toggleAll(this)">
                        <span class="text-sm font-semibold uppercase tracking-wider text-ink-300">Seleccionar todo</span>
                    </label>
                    <a href="productos.jsp" class="text-xs text-ink-400 hover:text-ink-50 transition-colors">← Seguir comprando</a>
                </div>

                <div class="space-y-3">
                    <c:choose>
                        <c:when test="${empty items_c}">
                        <div class="bg-ink-800 border border-ink-600 rounded-3xl p-20 text-center text-ink-400 italic">
                            Tu carrito está vacío.
                        </div>
                        </c:when>
                        <c:otherwise>
                        <c:forEach var="i" items="${items_c}">
                        <div class="cart-item bg-ink-800 border border-ink-600 p-5 rounded-3xl flex items-center gap-4 transition-all hover:border-ink-500" 
                             data-price="${i.precio}" data-id="${i.id}">
                            <input type="checkbox" class="item-checkbox w-5 h-5 rounded border-ink-600 bg-ink-700 text-volt focus:ring-volt" ${i.seleccionado ? 'checked' : ''} onchange="syncSelection('${i.id}', this.checked)">
                            
                            <div class="w-20 h-20 bg-ink-700 rounded-2xl flex items-center justify-center overflow-hidden flex-shrink-0 font-display text-3xl text-ink-500 select-none">
                                <c:choose>
                                    <c:when test="${not empty i.imagen}">
                                        <img src="img/${i.imagen}" alt="${i.nombre}" class="w-full h-full object-cover">
                                    </c:when>
                                    <c:otherwise>${fn:substring(i.nombre, 0, 1)}</c:otherwise>
                                </c:choose>
                            </div>
                            
                            <div class="flex-1 min-w-0">
                                <h3 class="font-bold text-lg text-ink-50 truncate">${i.nombre}</h3>
                                <div class="flex items-center gap-4 mt-2">
                                    <select onchange="updateQty(this, '${i.id}', this.value)" class="bg-ink-700 border border-ink-600 text-ink-100 text-sm rounded-lg px-2 py-1 focus:border-volt outline-none">
                                        <c:forEach var="s" begin="1" end="10">
                                            <option value="${s}" ${i.cantidad == s ? 'selected' : ''}>${s} unid.</option>
                                        </c:forEach>
                                    </select>
                                    <span class="text-ink-400 text-sm">S/ ${i.precio} c/u</span>
                                </div>
                            </div>

                            <div class="text-right flex flex-col items-end gap-2">
                                <span class="subtotal-val font-display font-800 text-xl text-volt" data-raw-subtotal="${i.subtotal}">
                                    S/ ${i.subtotal}
                                </span>
                                <button onclick="deleteItem(this, '${i.id}')" class="p-2 text-ink-500 hover:text-red-400 transition-colors" title="Eliminar">
                                    <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-4v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                                    </svg>
                                </button>
                            </div>
                        </div>
                        </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- RESUMEN DE ORDEN (DERECHA) -->
            <div class="lg:col-span-1">
                <div class="bg-ink-800 border border-ink-600 rounded-3xl p-6 sticky top-24">
                    <h2 class="font-display text-xl font-800 text-ink-50 mb-6 uppercase tracking-wider border-b border-ink-700 pb-4">Resumen de orden</h2>
                    
                    <div class="space-y-4 mb-8">
                        <div class="flex justify-between text-ink-300">
                            <span>Productos seleccionados</span>
                            <span id="summary-count" class="font-bold text-ink-50">0</span>
                        </div>
                        <div class="flex justify-between items-end border-t border-ink-700 pt-4">
                            <span class="text-ink-400 text-sm uppercase">Monto Total</span>
                            <span id="summary-total" class="font-display text-3xl font-800 text-volt">S/ 0.00</span>
                        </div>
                    </div>

                    <form action="carrito" method="POST">
                        <input type="hidden" name="accion" value="prepararCheckout">
                        <button type="submit" ${empty items_c ? 'disabled' : ''}
                                class="w-full py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 text-lg hover:bg-volt-dark transition-all transform hover:scale-[1.02] disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100">
                            REALIZAR COMPRA
                        </button>
                    </form>
                    <p class="text-[10px] text-ink-500 text-center mt-4 uppercase tracking-widest">TechStore S.A.C. — Transacción segura</p>
                </div>
            </div>
        </div>
    </div>

    <script src="js/carrito.js" defer></script>
    <%@ include file="footer.jsp" %>
</body>
</html>