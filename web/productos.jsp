<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Productos</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>
    

    <!-- SECCIÓN CARRUSEL (BANNERS) -->
    <div id="carousel-section" class="max-w-7xl mx-auto px-6 mt-10">
        <div class="relative overflow-hidden rounded-[2.5rem] bg-ink-800 border border-ink-700 h-64 md:h-96 group">
            <div id="carousel-track" class="flex h-full transition-transform duration-700 ease-out" style="transform: translateX(0%);">
                <!-- Banner 1: Ofertas -->
                <div class="w-full flex-none flex-shrink-0 h-full relative bg-ink-900">
                    <div class="absolute inset-0 bg-gradient-to-r from-ink-950 via-ink-950/40 to-transparent z-10"></div>
                    <div class="relative z-20 h-full flex flex-col justify-center px-12 md:px-20">
                        <span class="text-volt font-bold tracking-[0.3em] text-xs mb-3 uppercase">Cyber Week 2026</span>
                        <h2 class="font-display text-4xl md:text-6xl font-800 text-ink-50 leading-tight mb-6">HASTA 40% OFF<br><span class="text-volt">EN PERIFÉRICOS</span></h2>
                        <button class="bg-volt text-ink-50 px-8 py-3 rounded-2xl font-display font-800 text-sm w-fit hover:bg-volt-dark transition-all transform hover:scale-105">EXPLORAR OFERTAS</button>
                    </div>
                    <div class="absolute right-0 top-0 h-full w-1/2 flex items-center justify-center text-ink-700 opacity-20 font-display text-9xl font-900 select-none">OFF</div>
                </div>

                <!-- Banner 2: Lo último -->
                <div class="w-full flex-none flex-shrink-0 h-full relative bg-ink-800">
                    <div class="absolute inset-0 bg-gradient-to-r from-ink-950 via-ink-950/40 to-transparent z-10"></div>
                    <div class="relative z-20 h-full flex flex-col justify-center px-12 md:px-20">
                        <span class="text-volt font-bold tracking-[0.3em] text-xs mb-3 uppercase">Nuevos Ingresos</span>
                        <h2 class="font-display text-4xl md:text-6xl font-800 text-ink-50 leading-tight mb-6">GEFORCE RTX<br><span class="text-ink-50/50">SERIES 50</span></h2>
                        <button class="bg-ink-100 text-ink-950 px-8 py-3 rounded-2xl font-display font-800 text-sm w-fit hover:bg-ink-200 transition-all transform hover:scale-105">VER LANZAMIENTOS</button>
                    </div>
                    <div class="absolute right-0 top-0 h-full w-1/2 flex items-center justify-center text-volt opacity-10 font-display text-9xl font-900 select-none">NEW</div>
                </div>
            </div>

            <!-- Controles -->
            <div class="absolute inset-x-0 bottom-6 z-30 flex justify-center gap-3">
                <button onclick="goToSlide(0)" class="carousel-dot w-12 h-1.5 rounded-full bg-volt transition-all"></button>
                <button onclick="goToSlide(1)" class="carousel-dot w-12 h-1.5 rounded-full bg-ink-600 transition-all hover:bg-ink-500"></button>
            </div>

            <button onclick="prevSlide()" class="absolute left-4 top-1/2 -translate-y-1/2 z-30 p-4 rounded-full bg-ink-950/50 text-ink-50 opacity-0 group-hover:opacity-100 transition-opacity hover:bg-volt hover:text-ink-950">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg>
            </button>
            <button onclick="nextSlide()" class="absolute right-4 top-1/2 -translate-y-1/2 z-30 p-4 rounded-full bg-ink-950/50 text-ink-50 opacity-0 group-hover:opacity-100 transition-opacity hover:bg-volt hover:text-ink-950">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"/></svg>
            </button>
        </div>
    </div>

    <main class="flex-grow max-w-7xl mx-auto px-6 py-10 w-full">
        <!-- SECCIÓN POPULAR -->
        <section class="mb-16">
            <div class="flex items-center justify-between mb-6">
                <h2 class="font-display text-2xl font-800 flex items-center gap-3">
                    <span class="w-2 h-8 bg-volt rounded-full"></span>
                    Popular en TechStore
                </h2>
            </div>
            <div class="auto-scroll flex overflow-x-auto gap-6 pb-6 no-scrollbar">
                <c:forEach var="p" items="${tendencia}">
                <div class="flex-none w-[450px] bg-ink-800 border border-ink-700 rounded-[2rem] p-4 flex gap-5 hover:border-volt/40 transition-all group">
                    <div class="w-32 h-32 bg-ink-900 rounded-2xl flex items-center justify-center overflow-hidden font-display text-3xl text-ink-600 group-hover:text-volt transition-colors">
                        <c:choose>
                            <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                            <c:otherwise>${p.nombre.charAt(0)}</c:otherwise>
                        </c:choose>
                    </div>
                    <div class="flex-1 flex flex-col justify-between py-1">
                        <div>
                            <h3 class="font-bold text-lg leading-tight mb-1 line-clamp-1 cursor-pointer hover:text-volt" onclick="location.href='productos?id=${p.id}'">${p.nombre}</h3>
                            <p class="text-ink-400 text-xs line-clamp-2 mb-2">${p.descripcion}</p>
                        </div>
                        <div class="flex items-center justify-between">
                            <span class="text-volt font-display text-xl font-800">S/ ${p.precio}</span>
                            <c:choose>
                                <c:when test="${p.stock > 0}">
                                    <button onclick="addToCart('${p.id}')" class="bg-ink-100 text-ink-950 px-5 py-2 rounded-xl text-xs font-800 hover:bg-volt transition-colors">AGREGAR</button>
                                </c:when>
                                <c:otherwise>
                                    <button disabled class="bg-ink-700 text-ink-500 px-5 py-2 rounded-xl text-xs font-800 cursor-not-allowed">AGOTADO</button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
                </c:forEach>
            </div>
        </section>

        <!-- SECCIÓN LO ÚLTIMO -->
        <section class="mb-16">
            <div class="flex items-center justify-between mb-6">
                <h2 class="font-display text-2xl font-800 flex items-center gap-3">
                    <span class="w-2 h-8 bg-ink-300 rounded-full"></span>
                    Lo Último en TechStore
                </h2>
            </div>
            <div class="auto-scroll flex overflow-x-auto gap-6 pb-6 no-scrollbar">
                <c:forEach var="p" items="${ultimos}">
                <div class="flex-none w-[450px] bg-ink-800 border border-ink-700 rounded-[2rem] p-4 flex gap-5 hover:border-volt/40 transition-all group">
                    <div class="relative w-32 h-32 bg-ink-900 rounded-2xl flex items-center justify-center overflow-visible font-display text-3xl text-ink-600 group-hover:text-volt transition-colors">
                        <c:choose>
                            <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                            <c:otherwise>${p.nombre.charAt(0)}</c:otherwise>
                        </c:choose>
                        <span class="absolute -top-2 -right-2 bg-volt text-ink-950 text-[10px] px-2 py-1 rounded-md font-bold uppercase tracking-wider shadow-lg">Nuevo</span>
                    </div>
                    <div class="flex-1 flex flex-col justify-between py-1">
                        <div>
                            <h3 class="font-bold text-lg leading-tight mb-1 line-clamp-1 cursor-pointer hover:text-volt" onclick="location.href='productos?id=${p.id}'">${p.nombre}</h3>
                            <p class="text-ink-400 text-xs line-clamp-2 mb-2">${p.descripcion}</p>
                        </div>
                        <div class="flex items-center justify-between">
                            <span class="text-volt font-display text-xl font-800">S/ ${p.precio}</span>
                            <c:choose>
                                <c:when test="${p.stock > 0}">
                                    <button onclick="addToCart('${p.id}')" class="bg-ink-100 text-ink-950 px-5 py-2 rounded-xl text-xs font-800 hover:bg-volt transition-colors">AGREGAR</button>
                                </c:when>
                                <c:otherwise>
                                    <button disabled class="bg-ink-700 text-ink-500 px-5 py-2 rounded-xl text-xs font-800 cursor-not-allowed">AGOTADO</button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
                </c:forEach>
            </div>
        </section>

        <div class="flex items-center justify-between mb-8">
            <h2 id="products-title" class="font-display text-3xl font-800">Nuestros Productos</h2>
            <p id="search-status" class="hidden text-ink-400 text-sm italic">Mostrando resultados para: <span id="search-term" class="text-volt font-bold"></span></p>
        </div>
        
        <div id="products-grid" class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6">
            <c:forEach var="p" items="${productos}">
            <div class="product-card relative bg-ink-800 border border-ink-600 rounded-2xl p-5 hover:border-volt/50 transition-all" 
                 data-name="${p.nombre.toLowerCase()}" 
                 data-desc="${p.descripcion.toLowerCase()}">
                
                <button class="btn-favorito absolute top-3 right-3 z-10 w-9 h-9 rounded-full bg-ink-950/60 backdrop-blur flex items-center justify-center hover:scale-110 transition-transform"
                        data-id="${p.id}" onclick="toggleFavorito(this, event)" title="Agregar a favoritos">
                    <svg class="w-5 h-5 fill-none text-ink-50 transition-colors" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 21s-6.716-4.35-9.428-8.09C.688 10.318 1.1 6.6 4.05 4.99c2.16-1.18 4.79-.62 6.2 1.28.4.53.68 1.1.75 1.28.07-.18.35-.75.75-1.28 1.41-1.9 4.04-2.46 6.2-1.28 2.95 1.61 3.36 5.33 1.48 7.92C18.716 16.65 12 21 12 21z"/>
                    </svg>
                </button>
                <div class="h-40 bg-ink-700 rounded-xl mb-4 flex items-center justify-center overflow-hidden font-display text-4xl text-ink-500">
                    <c:choose>
                        <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                        <c:otherwise>${p.nombre.charAt(0)}</c:otherwise>
                    </c:choose>
                </div>
                <h3 class="font-bold text-lg mb-1 cursor-pointer hover:text-volt transition-colors" onclick="location.href='productos?id=${p.id}'">${p.nombre}</h3>
                <p class="text-ink-400 text-sm mb-4 line-clamp-2">${p.descripcion}</p>
                <div class="flex items-center justify-between">
                    <span class="text-volt font-display text-xl font-800">S/ ${p.precio}</span>
                    <c:choose>
                        <c:when test="${p.stock > 0}">
                            <button onclick="addToCart('${p.id}')" class="bg-volt text-ink-950 px-3 py-1.5 rounded-lg text-xs font-bold hover:bg-volt-dark">AGREGAR</button>
                        </c:when>
                        <c:otherwise>
                            <button disabled class="bg-ink-700 text-ink-500 px-3 py-1.5 rounded-lg text-xs font-bold cursor-not-allowed">AGOTADO</button>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
            </c:forEach>
        </div>
    </main>

    <script>
        // Lógica de desplazamiento horizontal fluido
        document.addEventListener('DOMContentLoaded', () => {
            const sliders = document.querySelectorAll('.auto-scroll');
            
            sliders.forEach(slider => {
                let isPaused = false;
                let x = slider.scrollLeft; // Usamos una variable interna para permitir incrementos decimales
                
                slider.addEventListener('mouseenter', () => isPaused = true);
                slider.addEventListener('mouseleave', () => isPaused = false);
                
                // Soporte para pausa en dispositivos móviles
                slider.addEventListener('touchstart', () => isPaused = true, { passive: true });
                slider.addEventListener('touchend', () => isPaused = false, { passive: true });
                
                // Sincronizar la variable 'x' si el usuario desplaza manualmente el carrusel
                slider.addEventListener('scroll', () => {
                    if (isPaused) x = slider.scrollLeft;
                });

                function move() {
                    if (!isPaused) {
                        x += 0.8; // Incremento suave (ajusta este valor para cambiar la velocidad)
                        if (x >= (slider.scrollWidth - slider.offsetWidth)) {
                            x = 0;
                        }
                        slider.scrollLeft = x; // El navegador aplicará el valor entero correspondiente
                    }
                    requestAnimationFrame(move);
                }
                
                // Solo iniciar la animación si el contenido realmente desborda el contenedor
                if (slider.scrollWidth > slider.offsetWidth) {
                    requestAnimationFrame(move);
                }
            });
        });
    </script>
    <script src="js/productos.js" defer></script>
    
    <%@ include file="footer.jsp" %>
</body>
</html>