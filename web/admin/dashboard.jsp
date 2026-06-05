<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>TechStore - Admin Dashboard</title>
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
<body class="bg-ink-950 text-ink-50 flex flex-col min-h-screen font-sans">
    <jsp:include page="navbar_admin.jsp" />

    <!-- Main Content (Ajustado para el Sidebar fijo) -->
    <main class="flex-1 p-8 md:ml-64 mt-6">

        <!-- Stats Cards -->
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Total Productos</div>
                <div class="text-3xl font-display font-800 text-volt">${totalProductos}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Usuarios</div>
                <div class="text-3xl font-display font-800 text-volt">${totalUsuarios}</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2 text-nowrap">Pedidos (Sim)</div>
                <div class="text-3xl font-display font-800 text-volt">12</div>
            </div>
            <div class="bg-ink-800 p-6 rounded-[1.5rem] border border-ink-700 hover:border-volt/30 transition-all">
                <div class="text-[10px] text-ink-400 uppercase font-bold tracking-widest mb-2">Ventas Mes</div>
                <div class="text-3xl font-display font-800 text-volt">S/ 4,500</div>
            </div>
        </div>
        
        <div class="mt-10 bg-ink-800 p-8 rounded-[2rem] border border-ink-700">
            <h3 class="font-display text-xl font-800 mb-4 flex items-center gap-3">
                <span class="w-1.5 h-6 bg-volt rounded-full"></span>
                Actividad del Sistema
            </h3>
            <p class="text-ink-400 text-sm">Próximamente: Gráficas de ventas e indicadores de rendimiento en tiempo real.</p>
        </div>
    </main>

</body>
</html>