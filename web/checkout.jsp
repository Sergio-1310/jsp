<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty usuario}"><c:redirect url="login.jsp"/></c:if>
<c:if test="${empty selectedItems}"><c:redirect url="carrito.jsp"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Finalizar Compra</title>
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
        <h1 class="font-display text-4xl font-800 text-volt mb-10 uppercase tracking-tight">Finalizar Pedido</h1>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-12 items-start">
            <!-- SECCION IZQUIERDA: DATOS -->
            <div class="lg:col-span-2 space-y-10">
                
                <!-- 1. DIRECCIÓN -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">1</span>
                        Dirección de Envío
                    </h2>
                    <c:choose>
                        <c:when test="${empty direcciones}">
                            <button type="button" onclick="openModal('modal-new-address')" 
                                    class="w-full py-8 border-2 border-dashed border-ink-600 rounded-2xl text-ink-400 hover:border-volt hover:text-volt transition-all font-bold flex flex-col items-center gap-2">
                                <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path></svg>
                                Agregar nueva dirección
                            </button>
                            <input type="hidden" id="idDireccionActual" value="">
                        </c:when>
                        <c:otherwise>
                            <c:set var="principal" value="${direcciones[0]}" />
                            <c:forEach var="d" items="${direcciones}"><c:if test="${d.principal}"><c:set var="principal" value="${d}" /></c:if></c:forEach>
                            
                            <div class="flex flex-col md:flex-row md:items-center justify-between bg-ink-800 border border-ink-600 p-6 rounded-2xl gap-4">
                                <div class="flex items-center gap-4">
                                    <div class="w-12 h-12 bg-ink-700 rounded-xl flex items-center justify-center text-volt flex-shrink-0">
                                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"></path></svg>
                                    </div>
                                    <div class="min-w-0">
                                        <p id="selected-address-text" class="font-bold text-white text-lg truncate">${principal.direccion}</p>
                                        <p id="selected-address-city" class="text-sm text-ink-400">${principal.ciudad} - ${principal.referencia}</p>
                                    </div>
                                </div>
                                <div class="flex gap-2 flex-shrink-0">
                                    <button type="button" onclick="openModal('modal-addresses')" class="px-4 py-2 bg-ink-700 text-[10px] font-900 rounded-xl hover:bg-ink-600 transition-colors uppercase tracking-widest">Elegir otra</button>
                                    <button type="button" onclick="openModal('modal-new-address')" class="px-4 py-2 border border-ink-600 text-[10px] font-900 rounded-xl hover:border-volt hover:text-volt transition-colors uppercase tracking-widest">Nueva</button>
                                </div>
                            </div>
                            <input type="hidden" id="idDireccionActual" value="${principal.id}">
                        </c:otherwise>
                    </c:choose>
                </section>

                <!-- 2. PRODUCTOS -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">2</span>
                        Revisión de Productos
                    </h2>
                    <div class="bg-ink-800 border border-ink-600 rounded-3xl overflow-hidden divide-y divide-ink-700">
                        <c:forEach var="i" items="${selectedItems}">
                        <div class="flex items-center gap-4 p-4">
                            <div class="w-12 h-12 bg-ink-700 rounded-lg flex items-center justify-center overflow-hidden text-xl font-display text-ink-500">
                                <c:choose>
                                    <c:when test="${not empty i.imagen}"><img src="img/${i.imagen}" alt="${i.nombre}" class="w-full h-full object-cover"></c:when>
                                    <c:otherwise>${fn:substring(i.nombre, 0, 1)}</c:otherwise>
                                </c:choose>
                            </div>
                            <div class="flex-1">
                                <p class="text-sm font-bold text-white">${i.nombre}</p>
                                <p class="text-xs text-ink-400">${i.cantidad} unidades x S/ ${i.precio}</p>
                            </div>
                            <div class="text-right font-display font-700 text-volt">S/ ${i.subtotal}</div>
                        </div>
                        </c:forEach>
                    </div>
                </section>

                <!-- 3. METODO DE PAGO -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">3</span>
                        Método de Pago
                    </h2>
                    <div class="grid grid-cols-2 md:grid-cols-3 gap-3">
                        <c:forEach var="m" items="${metodos}">
                        <label class="flex items-center gap-3 p-4 bg-ink-800 border border-ink-600 rounded-xl cursor-pointer hover:border-volt/40 transition-all has-[:checked]:border-volt">
                            <input type="radio" name="idMetodoPago" value="${m.id}" class="w-4 h-4 text-volt bg-ink-700 border-ink-600 focus:ring-volt" required>
                            <span class="text-sm font-semibold">${m.nombre}</span>
                        </label>
                        </c:forEach>
                    </div>
                </section>
            </div>

            <!-- RESUMEN (DERECHA) -->
            <div class="lg:col-span-1">
                <div class="bg-ink-800 border border-ink-600 rounded-3xl p-8 sticky top-24 shadow-2xl">
                    <h2 class="font-display text-lg font-800 text-white mb-6 uppercase border-b border-ink-700 pb-4">Resumen de compra</h2>
                    <div class="space-y-4 mb-8">
                        <div class="flex justify-between text-ink-400 text-sm">
                            <span>Subtotal</span>
                            <span>S/ <fmt:formatNumber value="${total * 0.82}" pattern="#,##0.00"/></span>
                        </div>
                        <div class="flex justify-between text-ink-400 text-sm">
                            <span>IGV (18%)</span>
                            <span>S/ <fmt:formatNumber value="${total * 0.18}" pattern="#,##0.00"/></span>
                        </div>
                        <div class="flex justify-between items-end border-t border-ink-700 pt-5">
                            <span class="text-white font-bold uppercase shrink-0">Total a pagar</span>
                            <span class="font-display text-3xl font-800 text-volt whitespace-nowrap ml-2">S/ <fmt:formatNumber value="${total}" pattern="#,##0.00"/></span>
                        </div>
                    </div>

                    <form id="checkoutForm" action="carrito" method="POST">
                        <input type="hidden" name="accion" value="finalizarCompra">
                        <input type="hidden" name="idDireccionFinal" id="idDireccionFinal">
                        <input type="hidden" name="idMetodoPagoFinal" id="idMetodoPagoFinal">
                        <button type="submit" class="w-full py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 text-lg hover:bg-volt-dark transition-all transform hover:scale-[1.02]">
                            CONFIRMAR Y PAGAR
                        </button>
                    </form>
                    <div class="mt-6 flex items-center justify-center gap-2 text-[10px] text-ink-500 uppercase tracking-widest">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/></svg>
                        Pago 100% Seguro
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL: ELEGIR DIRECCIÓN -->
    <div id="modal-addresses" class="hidden fixed inset-0 z-[100] items-center justify-center bg-ink-950/80 backdrop-blur-md p-4">
        <div class="bg-ink-800 border border-ink-600 w-full max-w-md rounded-[2rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-6 border-b border-ink-700 flex justify-between items-center bg-ink-800/50">
                <h4 class="font-display font-800 uppercase tracking-widest text-volt">Tus Direcciones</h4>
                <button onclick="closeModal('modal-addresses')" class="text-ink-400 hover:text-ink-50 text-2xl">&times;</button>
            </div>
            <div class="p-4 max-h-[60vh] overflow-y-auto space-y-3 no-scrollbar">
                <c:forEach var="d" items="${direcciones}">
                <div onclick="selectAddress('${d.id}', '${fn:replace(d.direccion, "'", "\\'")}', '${d.ciudad} - ${fn:replace(d.referencia, "'", "\\'")}')" 
                     class="p-4 bg-ink-900/40 border border-ink-700 rounded-2xl cursor-pointer hover:border-volt/50 hover:bg-ink-700/50 transition-all group">
                    <div class="flex items-center justify-between">
                        <p class="text-sm font-bold text-ink-50 group-hover:text-volt transition-colors">${d.direccion}</p>
                        <c:if test="${d.principal}"><span class="text-[8px] bg-volt/10 text-volt px-2 py-0.5 rounded-md font-900 uppercase">Principal</span></c:if>
                    </div>
                    <p class="text-xs text-ink-500 mt-1">${d.ciudad} - ${d.referencia}</p>
                </div>
                </c:forEach>
            </div>
            <div class="p-6 bg-ink-900/20 border-t border-ink-700">
                <button onclick="closeModal('modal-addresses'); openModal('modal-new-address')" class="w-full py-3 rounded-xl border border-dashed border-ink-600 text-xs font-bold text-ink-400 hover:text-volt hover:border-volt transition-all">+ Agregar nueva dirección</button>
            </div>
        </div>
    </div>

    <!-- MODAL: NUEVA DIRECCIÓN -->
    <div id="modal-new-address" class="hidden fixed inset-0 z-[100] items-center justify-center bg-ink-950/80 backdrop-blur-md p-4">
        <div class="bg-ink-800 border border-ink-600 w-full max-w-md rounded-[2rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-6 border-b border-ink-700 flex justify-between items-center">
                <h4 class="font-display font-800 uppercase tracking-widest text-volt">Nueva Dirección</h4>
                <button onclick="closeModal('modal-new-address')" class="text-ink-400 hover:text-ink-50 text-2xl">&times;</button>
            </div>
            <form action="perfil" method="POST" class="p-6 space-y-4">
                <input type="hidden" name="accion" value="AgregarDireccion">
                <input type="hidden" name="origen" value="checkout">
                <div>
                    <label class="block text-[10px] font-900 text-ink-500 uppercase tracking-widest mb-1.5 ml-1">Dirección</label>
                    <input type="text" name="txtDireccion" required class="w-full bg-ink-700 border border-ink-600 rounded-xl px-4 py-2.5 text-sm text-ink-50 focus:border-volt outline-none transition-colors" placeholder="Av. Principal 123">
                </div>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-[10px] font-900 text-ink-500 uppercase tracking-widest mb-1.5 ml-1">Ciudad</label>
                        <input type="text" name="txtCiudad" required class="w-full bg-ink-700 border border-ink-600 rounded-xl px-4 py-2.5 text-sm text-ink-50 focus:border-volt outline-none" placeholder="Lima">
                    </div>
                    <div>
                        <label class="block text-[10px] font-900 text-ink-500 uppercase tracking-widest mb-1.5 ml-1">Referencia</label>
                        <input type="text" name="txtReferencia" class="w-full bg-ink-700 border border-ink-600 rounded-xl px-4 py-2.5 text-sm text-ink-50 focus:border-volt outline-none" placeholder="Cerca al parque">
                    </div>
                </div>
                <button type="submit" class="w-full py-3 bg-volt text-ink-950 rounded-xl font-display font-800 text-xs hover:bg-volt-dark transition-all mt-4 uppercase">Guardar Dirección</button>
            </form>
        </div>
    </div>

    <script src="js/checkout.js" defer></script>
    <%@ include file="footer.jsp" %>
</body>
</html>
