<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%
    String id = request.getParameter("id");
    ProductoDAO pDao = new ProductoDAO();
    Producto p = pDao.buscarPorId(id);
    if (p == null) { response.sendRedirect("productos.jsp"); return; }
    
    ComentarioDAO cDao = new ComentarioDAO();
    List<Comentario> comentarios = cDao.listarPorProducto(id);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title><%= p.getNombre() %> - TechStore</title>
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
<body class="min-h-screen pb-20">
    <%@ include file="navbar.jsp" %>

    <main class="max-w-6xl mx-auto px-6 py-12">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-12 mb-20">
            <!-- Imagen del Producto -->
            <div class="bg-ink-800 border border-ink-600 rounded-3xl aspect-square flex items-center justify-center font-display text-9xl text-ink-600">
                <%= p.getNombre().charAt(0) %>
            </div>

            <!-- Info del Producto -->
            <div class="flex flex-col justify-center">
                <span class="text-xs font-900 text-volt uppercase tracking-[0.2em] mb-2"><%= (p.getCategoria() != null) ? p.getCategoria().getNombre() : "Sin Categoría" %></span>
                <h1 class="font-display text-4xl font-800 text-white mb-4"><%= p.getNombre() %></h1>
                <p class="text-ink-300 leading-relaxed mb-8"><%= p.getDescripcion() %></p>
                
                <div class="font-display text-5xl font-800 text-volt mb-8">S/ <%= p.getPrecio() %></div>

                <div class="flex items-center gap-6 p-6 bg-ink-800 border border-ink-600 rounded-2xl">
                    <div class="flex flex-col">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-2">Cantidad</span>
                        <select id="qty-selector" class="bg-ink-700 border border-ink-500 rounded-lg px-3 py-2 text-sm outline-none focus:border-volt">
                            <% for(int i=1; i <= Math.min(p.getStock(), 10); i++) { %>
                                <option value="<%= i %>"><%= i %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="flex-1">
                        <p class="text-xs font-bold mb-3 <%= p.getStock() < 10 ? "text-yellow-400" : "text-ink-400" %>">
                            <%= p.getStock() < 10 ? "Solo " + p.getStock() + " unidades disponibles" : "Más de 10 unidades disponibles" %>
                        </p>
                        <button onclick="addToCart('<%= p.getId() %>')" class="w-full bg-volt text-ink-950 py-3 rounded-xl font-display font-800 hover:bg-volt-dark transition-all">AÑADIR AL CARRITO</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Comentarios -->
        <div class="border-t border-ink-700 pt-12">
            <h2 class="font-display text-2xl font-800 mb-8 uppercase tracking-widest">Reseñas de clientes</h2>
            
            <div id="comments-container" class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <% for(int i=0; i < comentarios.size(); i++) { 
                    Comentario c = comentarios.get(i);
                %>
                <div class="comment-item bg-ink-800/50 border border-ink-700 p-6 rounded-2xl <%= i >= 6 ? "hidden" : "" %>">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <p class="text-sm font-bold text-white"><%= c.getUsuarioNombre() %> <%= c.getUsuarioApellido() %></p>
                            <p class="text-[10px] text-ink-500"><%= new java.text.SimpleDateFormat("dd MMM, yyyy").format(c.getFecha()) %></p>
                        </div>
                    </div>
                    <p class="text-volt text-xs font-bold uppercase mb-2"><%= c.getAsunto() %></p>
                    <p class="text-sm text-ink-300 italic">"<%= c.getDescripcion() %>"</p>
                </div>
                <% } %>
            </div>

            <% if(comentarios.size() > 6) { %>
            <div class="mt-10 text-center">
                <button id="btn-load-more" onclick="showAllComments()" class="text-xs font-900 text-ink-400 border border-ink-600 px-8 py-3 rounded-full hover:text-white hover:border-volt transition-all">MOSTRAR MÁS COMENTARIOS</button>
            </div>
            <% } else if(comentarios.isEmpty()) { %>
                <p class="text-center text-ink-500 italic py-10 border border-dashed border-ink-700 rounded-3xl">Aún no hay reseñas para este producto.</p>
            <% } %>
        </div>
    </main>

    <script>
        function showAllComments() {
            document.querySelectorAll('.comment-item.hidden').forEach(el => el.classList.remove('hidden'));
            document.getElementById('btn-load-more').style.display = 'none';
        }
    </script>
</body>
</html>