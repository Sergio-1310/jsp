<%@page import="java.sql.*, conexion.Conexion, modelo.*, java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario user = (Usuario) session.getAttribute("usuario");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    Conexion con = new Conexion();
    // Consulta para obtener la cabecera del pedido, monto y destino
    String sqlPedidos = "SELECT p.id, p.fecha, p.estado, pag.monto, mp.nombre as metodo_pago, " +
                        "d.direccion, d.ciudad, d.referencia " +
                        "FROM pedidos p " +
                        "LEFT JOIN pagos pag ON p.id = pag.id_pedido " +
                        "LEFT JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id " +
                        "LEFT JOIN envios e ON p.id = e.id_pedido " +
                        "LEFT JOIN direcciones d ON e.id_direccion = d.id " +
                        "WHERE p.id_usuario = ? " +
                        "ORDER BY p.fecha DESC";

    String sqlDetalles = "SELECT pd.cantidad, pd.precio, pr.nombre " +
                         "FROM pedidos_detalle pd " +
                         "JOIN productos pr ON pd.id_producto = pr.id " +
                         "WHERE pd.id_pedido = ?";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mis Pedidos - TechStore</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { theme: { extend: { colors: { 
            ink: { 950:'#080810', 900:'#0f0f1a', 800:'#161625', 700:'#1e1e30', 600:'#28283e', 500:'#3a3a54', 400:'#5a5a7a', 300:'#8888aa', 100:'#d8d8ee' },
            volt: { DEFAULT:'#c8ff00', dark:'#a0cc00' }
        }, fontFamily: { display:['Syne'], body:['Mulish'] } } } }
    </script>
    <style>body { background: #080810; color: #d8d8ee; font-family: 'Mulish'; }</style>
</head>
<body class="bg-ink-950 min-h-screen pb-20">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-5xl mx-auto py-12 px-6">
        <header class="mb-10">
            <h1 class="font-display text-4xl font-800 text-white uppercase tracking-tight">Historial de <span class="text-volt">Pedidos</span></h1>
            <p class="text-ink-400 mt-2">Gestiona y revisa el detalle de todas tus compras.</p>
        </header>

        <div class="space-y-8">
            <% 
            try (Connection cn = con.conectar(); PreparedStatement ps = cn.prepareStatement(sqlPedidos)) {
                ps.setString(1, user.getId());
                ResultSet rs = ps.executeQuery();
                boolean hasPedidos = false;
                while (rs.next()) {
                    hasPedidos = true;
                    String idPed = rs.getString("id");
            %>
            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] overflow-hidden shadow-xl transition-all hover:border-volt/30">
                <!-- Cabecera de la tarjeta -->
                <div class="p-6 md:p-8 border-b border-ink-700 flex flex-wrap justify-between items-center gap-4 bg-ink-900/30">
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">ID Pedido</span>
                        <h3 class="font-mono font-bold text-white text-lg">#<%= idPed %></h3>
                    </div>
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Fecha</span>
                        <p class="text-ink-100 font-semibold text-sm"><%= rs.getTimestamp("fecha") %></p>
                    </div>
                    <div>
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Estado</span>
                        <span class="px-4 py-1.5 bg-volt/10 border border-volt/20 text-volt rounded-full text-[10px] font-900 uppercase tracking-wider"><%= rs.getString("estado") %></span>
                    </div>
                    <div class="text-right">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Total Pagado</span>
                        <p class="text-volt font-display font-800 text-2xl">S/ <%= String.format("%.2f", rs.getDouble("monto")) %></p>
                    </div>
                </div>

                <!-- Detalle del Pedido -->
                <div class="p-6 md:p-8 grid grid-cols-1 lg:grid-cols-2 gap-8">
                    <!-- Columna: Productos -->
                    <div>
                        <h4 class="text-white font-bold mb-4 flex items-center gap-2 text-sm uppercase tracking-widest">
                            <svg class="w-4 h-4 text-volt" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"/></svg>
                            Artículos Comprados
                        </h4>
                        <div class="space-y-3">
                            <% try (PreparedStatement psD = cn.prepareStatement(sqlDetalles)) {
                                psD.setString(1, idPed);
                                ResultSet rsD = psD.executeQuery();
                                while(rsD.next()) { %>
                                <div class="flex justify-between items-center bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                                    <span class="text-ink-100 text-sm font-medium"><%= rsD.getString("nombre") %> <span class="text-ink-500 ml-2">x<%= rsD.getInt("cantidad") %></span></span>
                                    <span class="text-white font-bold text-sm">S/ <%= String.format("%.2f", rsD.getDouble("precio") * rsD.getInt("cantidad")) %></span>
                                </div>
                            <% } } %>
                        </div>
                    </div>

                    <!-- Columna: Envío y Pago -->
                    <div class="space-y-6">
                        <div class="bg-ink-900/50 p-6 rounded-3xl border border-ink-700/50">
                            <h4 class="text-ink-400 text-[10px] font-900 uppercase tracking-[0.2em] mb-3">Dirección de Destino</h4>
                            <p class="text-white font-bold"><%= rs.getString("direccion") %></p>
                            <p class="text-ink-300 text-sm"><%= rs.getString("ciudad") %></p>
                            <% if(rs.getString("referencia") != null) { %><p class="text-ink-500 text-xs italic mt-2">Ref: <%= rs.getString("referencia") %></p><% } %>
                        </div>
                        <div class="bg-ink-900/50 p-6 rounded-3xl border border-ink-700/50">
                            <h4 class="text-ink-400 text-[10px] font-900 uppercase tracking-[0.2em] mb-3">Método de Pago</h4>
                            <div class="flex items-center gap-3">
                                <div class="w-8 h-8 bg-volt/10 rounded-lg flex items-center justify-center text-volt"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z"/></svg></div>
                                <p class="text-white font-semibold text-sm"><%= rs.getString("metodo_pago") %></p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <% 
                }
                if (!hasPedidos) {
            %>
            <div class="text-center py-20 bg-ink-800 border border-ink-600 rounded-[3rem]">
                <div class="w-20 h-20 bg-ink-700 rounded-full flex items-center justify-center mx-auto mb-6">
                    <svg class="w-10 h-10 text-ink-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"/></svg>
                </div>
                <h2 class="font-display text-2xl font-800 text-white mb-2">Aún no tienes pedidos</h2>
                <p class="text-ink-400 mb-8">¡Explora nuestra tienda y encuentra la tecnología que necesitas!</p>
                <a href="productos.jsp" class="inline-block bg-volt text-ink-950 px-10 py-4 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">VER CATÁLOGO</a>
            </div>
            <% 
                }
            } catch (Exception e) { %>
                <div class="p-6 bg-red-500/10 border border-red-500/20 text-red-400 rounded-2xl">Error al cargar pedidos: <%= e.getMessage() %></div>
            <% } %>
        </div>
    </div>
</body>
</html>
