<%@page import="java.sql.*, conexion.Conexion, modelo.*, java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario user = (Usuario) session.getAttribute("usuario");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    Conexion con = new Conexion();
    // Consulta para obtener las reseñas del usuario junto con el nombre del producto
    String sql = "SELECT c.*, p.nombre as producto_nombre " +
                 "FROM comentarios c " +
                 "JOIN pedidos_detalle pd ON c.id_pedido_detalle = pd.id " +
                 "JOIN productos p ON pd.id_producto = p.id " +
                 "WHERE c.id_usuario = ? " +
                 "ORDER BY c.fecha DESC";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mis Reseñas - TechStore</title>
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

    <div class="max-w-4xl mx-auto py-12 px-6">
        <header class="mb-10">
            <h1 class="font-display text-4xl font-800 text-white uppercase tracking-tight">Mis <span class="text-volt">Reseñas</span></h1>
            <p class="text-ink-400 mt-2">Aquí puedes ver todos los comentarios que has compartido.</p>
        </header>

        <div class="grid grid-cols-1 gap-6">
            <% 
            try (Connection cn = con.conectar(); PreparedStatement ps = cn.prepareStatement(sql)) {
                ps.setString(1, user.getId());
                ResultSet rs = ps.executeQuery();
                boolean hasResenas = false;
                while (rs.next()) {
                    hasResenas = true;
            %>
            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] p-6 md:p-8 shadow-xl transition-all hover:border-volt/30 flex flex-col sm:flex-row gap-6">
                <!-- Imagen/Placeholder del Producto -->
                <div class="w-20 h-20 sm:w-24 sm:h-24 bg-ink-700 border border-ink-600 rounded-2xl flex items-center justify-center flex-shrink-0">
                    <span class="font-display text-4xl font-800 text-ink-500 select-none">
                        <%= rs.getString("producto_nombre").charAt(0) %>
                    </span>
                </div>

                <!-- Contenido de la Reseña -->
                <div class="flex-1">
                    <div class="flex flex-col md:flex-row justify-between gap-2 mb-4">
                        <div class="flex-1">
                            <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Producto</span>
                            <h3 class="text-white font-bold text-lg"><%= rs.getString("producto_nombre") %></h3>
                        </div>
                        <div class="md:text-right">
                            <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Fecha</span>
                            <p class="text-ink-300 text-xs"><%= rs.getTimestamp("fecha") %></p>
                        </div>
                    </div>

                    <div class="bg-ink-900/50 rounded-2xl p-5 border border-ink-700/50">
                        <div class="flex items-center gap-2 mb-3">
                            <div class="w-2 h-2 rounded-full bg-volt"></div>
                            <h4 class="text-volt font-display font-800 text-sm uppercase"><%= rs.getString("asunto") %></h4>
                        </div>
                        <p class="text-ink-100 text-sm leading-relaxed italic">
                            "<%= rs.getString("descripcion") %>"
                        </p>
                    </div>
                    
                    <div class="mt-4 flex justify-end">
                        <span class="px-3 py-1 bg-volt/5 border border-volt/10 text-volt/60 rounded-full text-[10px] font-bold uppercase tracking-widest">
                            <%= rs.getString("estado") %>
                        </span>
                    </div>
                </div>
            </div>
            <% 
                }
                if (!hasResenas) {
            %>
            <div class="text-center py-20 bg-ink-800 border border-ink-600 rounded-[3rem]">
                <div class="w-20 h-20 bg-ink-700 rounded-full flex items-center justify-center mx-auto mb-6">
                    <svg class="w-10 h-10 text-ink-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"></path></svg>
                </div>
                <h2 class="font-display text-2xl font-800 text-white mb-2">Aún no has escrito reseñas</h2>
                <p class="text-ink-400 mb-8">¡Tus opiniones ayudan a otros compradores a elegir mejor!</p>
                <a href="pedidos.jsp" class="inline-block bg-volt text-ink-950 px-10 py-4 rounded-2xl font-display font-800 hover:bg-volt-dark transition-all">VER MIS COMPRAS</a>
            </div>
            <% 
                }
            } catch (Exception e) { e.printStackTrace(); } %>
        </div>
    </div>
</body>
</html>