<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Reportes - TechStore</title>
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
    <c:set var="paginaActiva" value="reportes" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Reportes de <span class="text-volt">Ventas e Inventario</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Filtra los resultados y exporta un informe en PDF.</p>
            </div>
            <div class="flex flex-wrap gap-3">
                <form method="get" action="admin" class="flex flex-wrap gap-3 items-center">
                    <input type="hidden" name="accion" value="reportes">
                    <input type="hidden" name="categoria" value="${categoria}" />
                    <input type="hidden" name="proveedor" value="${proveedor}" />
                    <input type="hidden" name="estado_pedido" value="${estado_pedido}" />
                    <input type="hidden" name="limite_stock" value="${limite_stock}" />
                    <button type="submit" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                        Actualizar
                    </button>
                </form>
                <form method="get" action="admin" class="flex flex-wrap gap-3 items-center">
                    <input type="hidden" name="accion" value="exportReportPdf">
                    <input type="hidden" name="fecha_inicio" value="${fecha_inicio}" />
                    <input type="hidden" name="fecha_fin" value="${fecha_fin}" />
                    <input type="hidden" name="periodo" value="${periodo}" />
                    <input type="hidden" name="categoria" value="${categoria}" />
                    <input type="hidden" name="proveedor" value="${proveedor}" />
                    <input type="hidden" name="estado_pedido" value="${estado_pedido}" />
                    <input type="hidden" name="limite_stock" value="${limite_stock}" />
                    <button type="submit" class="bg-ink-700 text-ink-200 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-ink-600 transition-all uppercase">
                        Exportar PDF
                    </button>
                </form>
            </div>
        </div>

        <div class="grid grid-cols-1 xl:grid-cols-[360px_1fr] gap-8 mb-12">
            <section class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl">
                <h3 class="font-display text-xl font-800 mb-6">Filtros</h3>
                <form method="get" action="admin" class="space-y-5">
                    <input type="hidden" name="accion" value="reportes" />
                    <div class="grid grid-cols-1 gap-5">
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Fecha inicio</label>
                            <input type="date" name="fecha_inicio" value="${fecha_inicio}" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none" />
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Fecha fin</label>
                            <input type="date" name="fecha_fin" value="${fecha_fin}" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none" />
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Agrupar por</label>
                            <select name="periodo" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none">
                                <option value="dia" ${periodo eq 'dia' ? 'selected' : ''}>Día</option>
                                <option value="semana" ${periodo eq 'semana' ? 'selected' : ''}>Semana</option>
                                <option value="mes" ${periodo eq 'mes' ? 'selected' : ''}>Mes</option>
                                <option value="año" ${periodo eq 'año' ? 'selected' : ''}>Año</option>
                            </select>
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Categoría</label>
                            <select name="categoria" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none">
                                <option value="">Todas</option>
                                <c:forEach var="c" items="${categorias}">
                                    <option value="${c.id}" ${categoria == c.id ? 'selected' : ''}>${c.nombre}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Proveedor</label>
                            <select name="proveedor" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none">
                                <option value="">Todos</option>
                                <c:forEach var="p" items="${proveedores}">
                                    <option value="${p.id}" ${proveedor == p.id ? 'selected' : ''}>${p.nombre}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Estado pedido</label>
                            <select name="estado_pedido" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none">
                                <option value="">Todos</option>
                                <option value="PAGADO" ${estado_pedido == 'PAGADO' ? 'selected' : ''}>Pagado</option>
                                <option value="ENVIADO" ${estado_pedido == 'ENVIADO' ? 'selected' : ''}>Enviado</option>
                                <option value="ENTREGADO" ${estado_pedido == 'ENTREGADO' ? 'selected' : ''}>Entregado</option>
                                <option value="CANCELADO" ${estado_pedido == 'CANCELADO' ? 'selected' : ''}>Cancelado</option>
                            </select>
                        </div>
                        <div>
                            <label class="text-[10px] uppercase tracking-[0.25em] text-ink-500">Límite Stock Bajo</label>
                            <input type="number" name="limite_stock" min="1" value="${limite_stock != null ? limite_stock : 10}" class="w-full rounded-2xl bg-ink-900 border border-ink-700 py-3 px-4 text-ink-100 outline-none" />
                        </div>
                        <div class="pt-4">
                            <button type="submit" class="w-full bg-volt text-ink-950 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] uppercase hover:bg-volt-dark transition-all">Aplicar filtros</button>
                        </div>
                    </div>
                </form>
            </section>

            <section class="space-y-8">
                <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl">
                    <h3 class="font-display text-xl font-800 mb-6">Ventas por periodo</h3>
                    <div class="overflow-x-auto">
                        <table class="min-w-full text-left border-collapse">
                            <thead class="bg-ink-900/40">
                                <tr>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Periodo</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Ventas</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Total</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-ink-700/50">
                                <c:forEach var="row" items="${ventasReporte}">
                                    <tr class="hover:bg-ink-900/30">
                                        <td class="p-4 font-mono text-ink-100"><fmt:formatDate value="${row.periodo}" pattern="yyyy-MM-dd"/></td>
                                        <td class="p-4 text-ink-200">${row.ventas}</td>
                                        <td class="p-4 text-volt">S/ <fmt:formatNumber value="${row.total}" type="currency" currencySymbol="" minFractionDigits="2" maxFractionDigits="2"/></td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty ventasReporte}">
                                    <tr>
                                        <td colspan="3" class="p-4 text-ink-500">No hay datos para el rango seleccionado.</td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl">
                    <h3 class="font-display text-xl font-800 mb-6">Productos más vendidos</h3>
                    <div class="overflow-x-auto">
                        <table class="min-w-full text-left border-collapse">
                            <thead class="bg-ink-900/40">
                                <tr>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">ID</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Nombre</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Categoría</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Cantidad</th>
                                    <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Ventas</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-ink-700/50">
                                <c:forEach var="row" items="${topProductos}">
                                    <tr class="hover:bg-ink-900/30">
                                        <td class="p-4 font-mono text-ink-100">${row.id}</td>
                                        <td class="p-4 text-ink-200">${row.nombre}</td>
                                        <td class="p-4 text-ink-200">${row.categoria}</td>
                                        <td class="p-4 text-ink-200">${row.cantidad}</td>
                                        <td class="p-4 text-volt">S/ <fmt:formatNumber value="${row.ventas}" type="currency" currencySymbol="" minFractionDigits="2" maxFractionDigits="2"/></td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty topProductos}">
                                    <tr>
                                        <td colspan="5" class="p-4 text-ink-500">No hay productos vendidos en el rango seleccionado.</td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
            <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl overflow-x-auto">
                <h3 class="font-display text-xl font-800 mb-6">Productos con stock bajo</h3>
                <table class="min-w-full text-left border-collapse">
                    <thead class="bg-ink-900/40">
                        <tr>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">ID</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Nombre</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Stock</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Categoría</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Proveedor</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-ink-700/50">
                        <c:forEach var="row" items="${productosBajoStock}">
                            <tr class="hover:bg-ink-900/30">
                                <td class="p-4 font-mono text-ink-100">${row.id}</td>
                                <td class="p-4 text-ink-200">${row.nombre}</td>
                                <td class="p-4 text-volt">${row.stock}</td>
                                <td class="p-4 text-ink-200">${row.categoria}</td>
                                <td class="p-4 text-ink-200">${row.proveedor}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty productosBajoStock}">
                            <tr>
                                <td colspan="5" class="p-4 text-ink-500">No hay productos con stock bajo.</td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl overflow-x-auto">
                <h3 class="font-display text-xl font-800 mb-6">Stock Actual</h3>
                <table class="min-w-full text-left border-collapse">
                    <thead class="bg-ink-900/40">
                        <tr>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">ID</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Nombre</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Stock</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Categoría</th>
                            <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Proveedor</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-ink-700/50">
                        <c:forEach var="row" items="${stockActual}">
                            <tr class="hover:bg-ink-900/30">
                                <td class="p-4 font-mono text-ink-100">${row.id}</td>
                                <td class="p-4 text-ink-200">${row.nombre}</td>
                                <td class="p-4 text-volt">${row.stock}</td>
                                <td class="p-4 text-ink-200">${row.categoria}</td>
                                <td class="p-4 text-ink-200">${row.proveedor}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty stockActual}">
                            <tr>
                                <td colspan="5" class="p-4 text-ink-500">No hay stock disponible para la selección.</td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-8 shadow-2xl overflow-x-auto mt-8">
            <h3 class="font-display text-xl font-800 mb-6">Ingresos de Inventario</h3>
            <table class="min-w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">ID</th>
                        <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Fecha</th>
                        <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Proveedor</th>
                        <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Total</th>
                        <th class="p-4 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Cantidad</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-ink-700/50">
                    <c:forEach var="row" items="${ingresosInventario}">
                        <tr class="hover:bg-ink-900/30">
                            <td class="p-4 font-mono text-ink-100">${row.id}</td>
                            <td class="p-4 text-ink-200"><fmt:formatDate value="${row.fecha}" pattern="dd/MM/yyyy"/></td>
                            <td class="p-4 text-ink-200">${row.proveedor}</td>
                            <td class="p-4 text-volt">S/ <fmt:formatNumber value="${row.total}" type="currency" currencySymbol="" minFractionDigits="2" maxFractionDigits="2"/></td>
                            <td class="p-4 text-ink-200">${row.cantidad}</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty ingresosInventario}">
                        <tr>
                            <td colspan="5" class="p-4 text-ink-500">No hay ingresos de inventario en el rango seleccionado.</td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>

    </main>

</body>
</html>
