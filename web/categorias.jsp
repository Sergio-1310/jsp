<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - ${tituloPagina}</title>
    <%@ include file="logo.jsp" %>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <main class="max-w-7xl mx-auto px-6 py-10">
        <div class="flex items-center justify-between mb-8">
            <h2 class="font-display text-3xl font-800">${tituloPagina}</h2>
        </div>
        
        <div id="products-grid" class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6">
            <c:choose>
                <c:when test="${empty productos}">
                <p class="text-ink-400 col-span-full text-center py-20">No hay productos en esta categoría.</p>
            </c:when>
                <c:otherwise>
                <c:forEach var="p" items="${productos}">
                <div class="product-card bg-ink-800 border border-ink-600 rounded-2xl p-5 hover:border-volt/50 transition-all">
                    <div class="h-40 bg-ink-700 rounded-xl mb-4 flex items-center justify-center overflow-hidden font-display text-4xl text-ink-500 cursor-pointer" 
                         onclick="location.href='productos?id=${p.id}'">
                        <c:choose>
                            <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                            <c:otherwise>${fn:substring(p.nombre, 0, 1)}</c:otherwise>
                        </c:choose>
                    </div>
                    <h3 class="font-bold text-lg mb-1 cursor-pointer hover:text-volt transition-colors" onclick="location.href='productos?id=${p.id}'">${p.nombre}</h3>
                    <p class="text-ink-400 text-sm mb-4 line-clamp-2">${p.descripcion}</p>
                    <div class="flex items-center justify-between">
                        <span class="text-volt font-display text-xl font-800">S/ ${p.precio}</span>
                        <button onclick="addToCart('${p.id}')" class="bg-volt text-ink-950 px-3 py-1.5 rounded-lg text-xs font-bold hover:bg-volt-dark">AGREGAR</button>
                    </div>
                </div>
                </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

        <c:if test="${empty idCat}">
        <!-- PAGINACIÓN -->
        <div class="mt-16 flex flex-col items-center gap-4">
            <div class="flex items-center gap-2">
                <c:if test="${currentPage > 1}">
                    <a href="categorias?page=${currentPage - 1}" class="px-5 py-2 bg-ink-800 border border-ink-600 rounded-xl text-sm font-bold text-ink-300 hover:text-volt transition-all">Anterior</a>
                </c:if>
                
                <c:if test="${currentPage < totalPages}">
                    <a href="categorias?page=${currentPage + 1}" class="px-5 py-2 bg-ink-800 border border-ink-600 rounded-xl text-sm font-bold text-ink-300 hover:text-volt transition-all">Siguiente</a>
                </c:if>
            </div>
            <p class="text-ink-500 text-xs font-bold uppercase tracking-widest">Página ${currentPage} de ${totalPages}</p>
        </div>
        </c:if>
    </main>

    <script src="js/productos.js" defer></script>
    <%@ include file="footer.jsp" %>
</body>
</html>