<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Mis Favoritos</title>
    <%@ include file="logo.jsp" %>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <main class="flex-grow max-w-7xl mx-auto px-6 py-10 w-full">
        <div class="flex items-center gap-3 mb-8">
            <span class="w-2 h-8 bg-volt rounded-full"></span>
            <h2 class="font-display text-3xl font-800">Mis Favoritos</h2>
        </div>

        <c:choose>
            <c:when test="${empty favoritos}">
                <div class="flex flex-col items-center justify-center text-center py-24">
                    <svg class="w-16 h-16 text-ink-600 mb-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" stroke-width="1.5">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M21 8.25c0-2.485-2.099-4.5-4.688-4.5-1.935 0-3.597 1.126-4.312 2.733-.715-1.607-2.377-2.733-4.313-2.733C5.1 3.75 3 5.765 3 8.25c0 7.22 9 12 9 12s9-4.78 9-12z" />
                    </svg>
                    <h3 class="font-display text-xl font-800 text-ink-50 mb-2">Aún no tienes favoritos</h3>
                    <p class="text-ink-400 text-sm mb-6">Toca el corazón en cualquier producto para guardarlo aquí.</p>
                    <a href="productos.jsp" class="bg-volt text-ink-950 px-6 py-3 rounded-2xl font-display font-800 text-sm hover:bg-volt-dark transition-all">VER PRODUCTOS</a>
                </div>
            </c:when>
            <c:otherwise>
                <div id="favoritos-grid" class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6">
                    <c:forEach var="f" items="${favoritos}">
                    <div class="favorito-card relative bg-ink-800 border border-ink-600 rounded-2xl p-5 hover:border-volt/50 transition-all" data-id="${f.idProducto}">

                        <button onclick="quitarFavorito('${f.idProducto}', this)"
                                class="absolute top-3 right-3 z-10 w-9 h-9 rounded-full bg-ink-950/60 backdrop-blur flex items-center justify-center hover:scale-110 transition-transform"
                                title="Quitar de favoritos">
                            <svg class="w-5 h-5 text-volt" fill="currentColor" viewBox="0 0 24 24">
                                <path d="M12 21s-6.716-4.35-9.428-8.09C.688 10.318 1.1 6.6 4.05 4.99c2.16-1.18 4.79-.62 6.2 1.28.4.53.68 1.1.75 1.28.07-.18.35-.75.75-1.28 1.41-1.9 4.04-2.46 6.2-1.28 2.95 1.61 3.36 5.33 1.48 7.92C18.716 16.65 12 21 12 21z"/>
                            </svg>
                        </button>

                        <a href="productos?id=${f.idProducto}" class="block">
                            <div class="h-40 bg-ink-700 rounded-xl mb-4 flex items-center justify-center overflow-hidden font-display text-4xl text-ink-500">
                                <c:choose>
                                    <c:when test="${not empty f.imagenProducto}">
                                        <img src="img/${f.imagenProducto}" alt="${f.nombreProducto}" class="w-full h-full object-cover">
                                    </c:when>
                                    <c:otherwise>${f.nombreProducto.charAt(0)}</c:otherwise>
                                </c:choose>
                            </div>
                            <h3 class="font-bold text-lg mb-1 hover:text-volt transition-colors line-clamp-1">${f.nombreProducto}</h3>
                            <p class="text-ink-400 text-sm mb-4 line-clamp-2">${f.descripcionProducto}</p>
                        </a>

                        <div class="flex items-center justify-between">
                            <span class="text-volt font-display text-xl font-800">S/ ${f.precioProducto}</span>
                            <c:choose>
                                <c:when test="${f.stockProducto <= 0}">
                                    <span class="text-red-400 text-[11px] font-bold border border-red-400/50 rounded-lg px-2 py-1">SIN STOCK</span>
                                </c:when>
                                <c:otherwise>
                                    <button onclick="agregarAlCarritoDesdeFavoritos('${f.idProducto}')"
                                            class="bg-volt text-ink-950 px-3 py-1.5 rounded-lg text-xs font-bold hover:bg-volt-dark transition-colors">
                                        AGREGAR
                                    </button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="footer.jsp" %>
    <script src="js/favoritos.js" defer></script>
    <script src="js/carrito.js" defer></script>
</body>
</html>
