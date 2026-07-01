<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html> 
<html>
<head>
    <title>TechStore - Admin Dashboard</title>
    <%@ include file="../logo.jsp" %>
    <script>
        // Detección inmediata para evitar el flash blanco
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="bg-ink-950 text-ink-50 flex min-h-screen font-sans">
    <%-- Se define la página activa para que el sidebar la resalte --%>
    <c:set var="paginaActiva" value="dashboard" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <!-- Main Content -->
    <div class="flex-1 p-8">
        <header class="flex justify-between items-center mb-10">
            <h2 class="font-display text-3xl font-800 italic">Panel de <span class="text-volt underline decoration-ink-700 underline-offset-8">Control</span></h2>
            <div class="bg-ink-800 px-4 py-2 rounded-2xl border border-ink-700 flex items-center gap-3">
                <div class="text-right">
                    <p class="text-[10px] text-ink-400 uppercase font-bold tracking-tighter">Admin Account</p>
                    <p class="text-sm font-bold text-ink-100">${usuario.nombre} ${usuario.apellido}</p>
                </div>
                <div class="w-8 h-8 bg-ink-900 rounded-full flex items-center justify-center text-volt border border-ink-700">
                    <i class="fas fa-user-shield text-xs"></i>
                </div>
            </div>
        </header>

        <!-- Stats Cards -->
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-6">
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Total Productos</div>
                <div class="text-3xl font-display font-800 text-volt">${totalProductos}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Usuarios</div>
                <div class="text-3xl font-display font-800 text-volt">${totalUsuarios}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Pedidos Totales</div>
                <div class="text-3xl font-display font-800 text-volt">${totalPedidos}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Pedidos Pendientes</div>
                <div class="text-3xl font-display font-800 text-volt">${pedidosPendientes}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Ventas Mes</div>
                <div class="text-3xl font-display font-800 text-volt">S/ <fmt:formatNumber value="${ventasMes}" type="number" minFractionDigits="2" maxFractionDigits="2"/></div>
            </div>
        </div>
        
        <div class="mt-10">
            <div class="bg-ink-800 p-8 rounded-[2rem] border border-ink-700 shadow-sm">
                <h3 class="font-display text-xl font-800 mb-4 flex items-center gap-3">
                    <span class="w-1.5 h-6 bg-volt rounded-full"></span>
                    Últimos ingresos de inventario
                </h3>
                <div class="overflow-x-auto">
                    <table class="min-w-full text-left border-collapse">
                        <thead class="bg-ink-900/40">
                            <tr>
                                <th class="p-3 text-ink-500 uppercase text-[10px] tracking-[0.25em]">ID</th>
                                <th class="p-3 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Fecha</th>
                                <th class="p-3 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Proveedor</th>
                                <th class="p-3 text-ink-500 uppercase text-[10px] tracking-[0.25em]">Total</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-ink-700/50">
                            <c:forEach var="row" items="${ultimosIngresosInventario}">
                                <tr class="hover:bg-ink-900/30">
                                    <td class="p-3 font-mono text-ink-100">${row.id}</td>
                                    <td class="p-3 text-ink-200"><fmt:formatDate value="${row.fecha}" pattern="dd/MM/yyyy"/></td>
                                    <td class="p-3 text-ink-200">${row.proveedor}</td>
                                    <td class="p-3 text-volt">S/ <fmt:formatNumber value="${row.total}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty ultimosIngresosInventario}">
                                <tr>
                                    <td colspan="4" class="p-4 text-ink-500">No hay ingresos recientes disponibles.</td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script>
        function updateThemeUI() {
            const isDark = document.documentElement.classList.contains('dark');
            const ball = document.getElementById('theme-ball');
            const labelDia = document.getElementById('label-dia');
            const labelNoche = document.getElementById('label-noche');
            
            if(ball) ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';

            if(labelDia && labelNoche) {
                if(isDark) {
                    labelNoche.classList.add('text-volt');
                    labelNoche.classList.remove('text-ink-500');
                    labelDia.classList.add('text-ink-500');
                    labelDia.classList.remove('text-volt');
                } else {
                    labelDia.classList.add('text-volt');
                    labelDia.classList.remove('text-ink-500');
                    labelNoche.classList.add('text-ink-500');
                    labelNoche.classList.remove('text-volt');
                }
            }
        }

        function toggleTheme(e) {
            if(e) e.stopPropagation();
            const html = document.documentElement;
            if (html.classList.contains('dark')) {
                html.classList.remove('dark');
                localStorage.setItem('theme', 'light');
            } else {
                html.classList.add('dark');
                localStorage.setItem('theme', 'dark');
            }
            updateThemeUI();
        }

        document.addEventListener('DOMContentLoaded', updateThemeUI);
    </script>
</body>
</html>