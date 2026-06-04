<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    ProductoDAO pDao = new ProductoDAO();
    String idCat = request.getParameter("id_categoria");
    String pStr = request.getParameter("page");
    
    int limit = 20;
    int currentPage = (pStr != null) ? Integer.parseInt(pStr) : 1;
    int offset = (currentPage - 1) * limit;
    
    List<Producto> productos;
    String tituloPagina;
    int totalPages = 1;

    if (idCat != null && !idCat.isEmpty()) {
        productos = pDao.listarPorCategoria(idCat);
        tituloPagina = "Categoría: " + pDao.obtenerNombreCategoria(idCat);
    } else {
        productos = pDao.listarPaginado(offset, limit);
        tituloPagina = "Todos los Productos";
        int totalItems = pDao.contarTotal();
        totalPages = (int) Math.ceil((double) totalItems / limit);
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - <%= tituloPagina %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen pb-20">
    <%@ include file="navbar.jsp" %>

    <main class="max-w-7xl mx-auto px-6 py-10">
        <div class="flex items-center justify-between mb-8">
            <h2 class="font-display text-3xl font-800"><%= tituloPagina %></h2>
        </div>
        
        <div id="products-grid" class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6">
            <% if(productos.isEmpty()) { %>
                <p class="text-ink-400 col-span-full text-center py-20">No hay productos en esta categoría.</p>
            <% } else {
                for(Producto p : productos) { %>
                <div class="product-card bg-ink-800 border border-ink-600 rounded-2xl p-5 hover:border-volt/50 transition-all">
                    <div class="h-40 bg-ink-700 rounded-xl mb-4 flex items-center justify-center font-display text-4xl text-ink-500"><%= p.getNombre().charAt(0) %></div>
                    <h3 class="font-bold text-lg mb-1 cursor-pointer hover:text-volt transition-colors" onclick="location.href='detalleProducto.jsp?id=<%= p.getId() %>'"><%= p.getNombre() %></h3>
                    <p class="text-ink-400 text-sm mb-4 line-clamp-2"><%= p.getDescripcion() %></p>
                    <div class="flex items-center justify-between">
                        <span class="text-volt font-display text-xl font-800">S/ <%= p.getPrecio() %></span>
                        <button onclick="addToCart('<%= p.getId() %>')" class="bg-volt text-ink-950 px-3 py-1.5 rounded-lg text-xs font-bold hover:bg-volt-dark">AGREGAR</button>
                    </div>
                </div>
                <% }
            } %>
        </div>

        <% if (idCat == null || idCat.isEmpty()) { %>
        <!-- PAGINACIÓN -->
        <div class="mt-16 flex flex-col items-center gap-4">
            <div class="flex items-center gap-2">
                <% if (currentPage > 1) { %>
                    <a href="categorias.jsp?page=<%= currentPage - 1 %>" class="px-5 py-2 bg-ink-800 border border-ink-600 rounded-xl text-sm font-bold text-ink-300 hover:text-volt transition-all">Anterior</a>
                <% } %>
                
                <% if (currentPage < totalPages) { %>
                    <a href="categorias.jsp?page=<%= currentPage + 1 %>" class="px-5 py-2 bg-ink-800 border border-ink-600 rounded-xl text-sm font-bold text-ink-300 hover:text-volt transition-all">Siguiente</a>
                <% } %>
            </div>
            <p class="text-ink-500 text-xs font-bold uppercase tracking-widest">Página <%= currentPage %> de <%= totalPages %></p>
        </div>
        <% } %>
    </main>

    <script src="js/productos.js" defer></script>
</body>
</html>