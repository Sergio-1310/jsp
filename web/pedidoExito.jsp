<%@page import="java.sql.*, conexion.Conexion, modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String idPedido = request.getParameter("id");
    Usuario user = (Usuario) session.getAttribute("usuario");
    if(idPedido == null || user == null) { response.sendRedirect("productos.jsp"); return; }

    Conexion con = new Conexion();
    // Consulta gigante para traer todos los datos solicitados
    String sql = "SELECT p.id, p.fecha, p.estado, u.nombre, u.apellido, mp.nombre as metodo, pag.monto, d.direccion, d.ciudad " +
                 "FROM pedidos p " +
                 "JOIN usuarios u ON p.id_usuario = u.id " +
                 "JOIN pagos pag ON p.id = pag.id_pedido " +
                 "JOIN metodos_pago mp ON pag.id_metodo_pago = mp.id " +
                 "JOIN envios e ON p.id = e.id_pedido " +
                 "JOIN direcciones d ON e.id_direccion = d.id " +
                 "WHERE p.id = ? AND p.id_usuario = ?";
                 
    String sqlDet = "SELECT pd.*, pr.nombre FROM pedidos_detalle pd JOIN productos pr ON pd.id_producto = pr.id WHERE pd.id_pedido = ?";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>¡Gracias por tu compra! - TechStore</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { theme: { extend: { colors: { 
            ink: { 950:'#080810', 900:'#0f0f1a', 800:'#161625', 700:'#1e1e30', 600:'#28283e', 500:'#3a3a54', 400:'#5a5a7a', 300:'#8888aa', 100:'#d8d8ee' },
            volt: { DEFAULT:'#c8ff00', dark:'#a0cc00' }
        }, fontFamily: { display:['Syne'], body:['Mulish'] } } } }
    </script>
    <style>
        body { background: #080810; color: #d8d8ee; font-family: 'Mulish'; }
        @media print {
            @page { size: A4; margin: 1cm; }
            body { background: white !important; color: black !important; }
            nav, .no-print, button, .navbar, .bg-volt\/20 { display: none !important; }
            .print-container { display: block !important; padding: 0 !important; margin: 0 !important; width: 100% !important; }
            .bg-ink-800, .bg-ink-900, .bg-ink-800\/50 { background: white !important; border: 1px solid #ddd !important; color: black !important; box-shadow: none !important; }
            .text-white, .text-ink-100, .text-ink-300, .text-ink-500, .text-volt { color: black !important; }
            .border-ink-600, .border-ink-700, .border-ink-700\/50 { border-color: #000 !important; }
            .voucher-header { border: 2px solid black; padding: 10px; text-align: center; }
            .font-mono { font-family: monospace; }
        }
    </style>
</head>
<body class="bg-ink-950 min-h-screen">
    <div class="no-print">
        <%@ include file="navbar.jsp" %>
    </div>

    <div class="max-w-3xl mx-auto py-16 px-6 text-center print-container">
        <div class="w-20 h-20 bg-volt/20 text-volt rounded-full flex items-center justify-center mx-auto mb-6 no-print">
            <svg class="w-10 h-10" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="3" d="M5 13l4 4L19 7"/></svg>
        </div>
        <h1 class="font-display text-4xl font-800 text-white mb-4 no-print">¡PEDIDO REALIZADO!</h1>
        <p class="text-ink-300 text-lg mb-12 no-print">Gracias por confiar en <span class="text-volt font-bold">TechStore</span>. Tu pedido está siendo procesado.</p>

        <% try (Connection cn = con.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, idPedido);
            ps.setString(2, user.getId());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) { %>
            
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
                        <p class="font-mono text-lg font-bold">B001 - <%= rs.getString("id").replaceAll("[^0-9]", "") %></p>
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-y-6 text-sm">
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">ID del Pedido</p>
                        <p class="text-white font-mono font-bold text-lg">#<%= rs.getString("id") %></p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Fecha</p>
                        <p class="text-white font-semibold"><%= rs.getTimestamp("fecha") %></p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Cliente</p>
                        <p class="text-white"><%= rs.getString("nombre") %> <%= rs.getString("apellido") %></p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Estado</p>
                        <span class="px-3 py-1 bg-volt/10 border border-volt/20 text-volt rounded-full text-xs font-bold"><%= rs.getString("estado") %></span>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Medio de Pago</p>
                        <p class="text-white"><%= rs.getString("metodo") %></p>
                    </div>
                    <div>
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Total Pagado</p>
                        <p class="text-volt font-display font-800 text-xl">S/ <%= String.format("%.2f", rs.getDouble("monto")) %></p>
                    </div>
                    <div class="col-span-2 border-t border-ink-700 pt-4">
                        <p class="text-ink-500 uppercase tracking-widest text-[10px] font-bold mb-1">Dirección de Envío</p>
                        <p class="text-white"><%= rs.getString("direccion") %>, <%= rs.getString("ciudad") %></p>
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
                    <% try (PreparedStatement psD = cn.prepareStatement(sqlDet)) {
                        psD.setString(1, idPedido);
                        ResultSet rsD = psD.executeQuery();
                        while(rsD.next()) { %>
                        <div class="flex justify-between items-center text-sm bg-ink-800/50 p-3 rounded-xl border border-ink-700/50">
                            <span class="text-ink-100 font-medium"><%= rsD.getString("nombre") %> <span class="text-ink-500 ml-2">x<%= rsD.getInt("cantidad") %></span></span>
                            <span class="text-white font-bold">S/ <%= String.format("%.2f", rsD.getDouble("precio") * rsD.getInt("cantidad")) %></span>
                        </div>
                    <% } } %>
                </div>
            </div>

        <% } else { %>
            <p class="text-red-400">No se pudo recuperar la información del pedido.</p>
        <% } } catch(Exception e) { %>
            <p class="text-red-400">Error: <%= e.getMessage() %></p>
        <% } %>

        <div class="mt-12 flex flex-col sm:flex-row gap-4 justify-center no-print">
            <a href="productos.jsp" class="px-8 py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">SEGUIR COMPRANDO</a>
            <button onclick="window.print()" class="px-8 py-4 border border-ink-600 text-ink-100 rounded-2xl font-display font-800 hover:bg-ink-800 transition-all flex items-center justify-center gap-2">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 17h2a2 2 0 002-2v-4a2 2 0 00-2-2H5a2 2 0 00-2 2v4a2 2 0 002 2h2m2 4h6a2 2 0 002-2v-4a2 2 0 00-2-2H9a2 2 0 00-2 2v4a2 2 0 002 2zm8-12V5a2 2 0 00-2-2H9a2 2 0 00-2 2v4h10z"/></svg>
                IMPRIMIR COMPROBANTE
            </button>
        </div>
    </div>
</body>
</html>
