<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty pedido}"><c:redirect url="productos"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>¡Gracias por tu compra! - TechStore</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <div class="no-print">
        <%@ include file="navbar.jsp" %>
    </div>

    <div class="max-w-3xl mx-auto py-16 px-6 text-center print-container">
        <div class="w-20 h-20 bg-volt/20 text-volt rounded-full flex items-center justify-center mx-auto mb-6 no-print">
            <svg class="w-10 h-10" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="3" d="M5 13l4 4L19 7"/></svg>
        </div>
        <h1 class="font-display text-4xl font-800 text-white mb-4 no-print">¡PEDIDO REALIZADO!</h1>
        <p class="text-ink-300 text-lg mb-12 no-print">Gracias por confiar en <span class="text-volt font-bold">TechStore</span>. Tu pedido está siendo procesado.</p>

            <!-- Estructura de Comprobante Peruano -->
            <div class="bg-ink-800 border border-ink-600 rounded-3xl p-8 text-left shadow-2xl mb-8 relative">
                <!-- Cabecera de Impresión (Solo visible al imprimir) -->
                <div class="hidden print:flex justify-between items-start mb-8 border-b-2 border-black pb-6">
                    <div class="text-left">
                        <h2 class="font-display text-2xl font-800 text-black">TECHSTORE S.A.C.</h2>
                        <p class="text-xs text-black">Av. Tecnología 404, San Isidro - Lima</p>
                        <p class="text-xs text-black">Central: (01) 456-7890 | ventas@techstore.pe</p>
                    </div>
                    <div class="border-2 border-black p-4 text-center min-w-[200px]">
                        <p class="font-bold text-sm">R.U.C. 20600000001</p>
                        <p class="font-bold my-1 text-base uppercase">Boleta de Venta Electrónica</p>
                        <p class="font-mono text-lg font-bold">B001 - ${fn:substring(pedido.id, 2, 10)}</p>
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-y-6 text-sm">
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">ID del Pedido</p>
                        <p class="text-white font-mono font-bold text-lg">#${pedido.id}</p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Fecha</p>
                        <p class="text-white font-semibold"><fmt:formatDate value="${pedido.fecha}" pattern="dd/MM/yyyy HH:mm"/></p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Cliente</p>
                        <p class="text-white">${usuario.nombre} ${usuario.apellido}</p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Estado</p>
                        <span class="px-3 py-1 bg-volt/10 border border-volt/20 text-volt rounded-full text-xs font-bold">${pedido.estado}</span>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Medio de Pago</p>
                        <p class="text-white">${pedido.metodo}</p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Total Pagado</p>
                        <p class="text-volt font-display font-800 text-xl">S/ <fmt:formatNumber value="${pedido.monto}" pattern="#,##0.00"/></p>
                    </div>
                    <div class="col-span-2 border-t border-ink-700 pt-4">
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Dirección de Envío</p>
                        <p class="text-white">${pedido.direccion}, ${pedido.ciudad}</p>
                    </div>
                </div>
                
                <!-- Pie de comprobante para impresión -->
                <div class="hidden print:block mt-8 pt-4 border-t border-black text-[10px] text-center italic">
                    <p>Representación impresa de la Boleta de Venta Electrónica.</p>
                    <p>Consulte su documento en: https://techstore.pe/consultas</p>
                </div>
            </div>

            <div class="bg-ink-900 border border-ink-700 rounded-3xl p-6 text-left print:border-black">
                <h3 class="text-white font-bold mb-4 flex items-center gap-2">
                    <svg class="w-5 h-5 text-ink-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"/></svg>
                    Productos en este paquete
                </h3>
                <div class="space-y-3">
                    <c:forEach var="det" items="${detalles}">
                        <div class="flex justify-between items-center text-sm bg-ink-800/50 p-3 rounded-xl border border-ink-700/50">
                            <span class="text-ink-100 font-medium">${det.nombre} <span class="text-ink-500 ml-2">x${det.cantidad}</span></span>
                            <span class="text-white font-bold">S/ <fmt:formatNumber value="${det.subtotal}" pattern="#,##0.00"/></span>
                        </div>
                    </c:forEach>
                </div>
            </div>

        <div class="mt-12 flex flex-col sm:flex-row gap-4 justify-center no-print">
            <a href="productos" class="px-8 py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">SEGUIR COMPRANDO</a>
            <button id="print-button" class="px-8 py-4 border border-ink-600 text-ink-100 rounded-2xl font-display font-800 hover:bg-ink-800 transition-all flex items-center justify-center gap-2">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 17h2a2 2 0 002-2v-4a2 2 0 00-2-2H5a2 2 0 00-2 2v4a2 2 0 002 2h2m2 4h6a2 2 0 002-2v-4a2 2 0 00-2-2H9a2 2 0 00-2 2v4a2 2 0 002 2zm8-12V5a2 2 0 00-2-2H9a2 2 0 00-2 2v4h10z"/></svg>
                IMPRIMIR COMPROBANTE
            </button>
        </div>
    </div>
    <%@ include file="footer.jsp" %>
</body>
<script src="js/pedidoExito.js" defer></script>
</html>
