<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    ProductoDAO pDao = new ProductoDAO();
    List<Producto> productos = pDao.listar();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Productos</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { theme: { extend: { colors: { 
            ink: { 950:'#080810', 900:'#0f0f1a', 800:'#161625', 700:'#1e1e30', 600:'#28283e', 500:'#3a3a54', 400:'#5a5a7a', 300:'#8888aa', 100:'#d8d8ee' },
            volt: { DEFAULT:'#c8ff00', dark:'#a0cc00', border:'rgba(200,255,0,0.25)' }
        }, fontFamily: { display:['Syne'], body:['Mulish'] } } } }
    </script>
    <style>body { background: #080810; color: #d8d8ee; font-family: 'Mulish'; }</style>
</head>
<body class="min-h-screen pb-20">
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
                        <h2 class="font-display text-4xl md:text-6xl font-800 text-white leading-tight mb-6">HASTA 40% OFF<br><span class="text-volt">EN PERIFÉRICOS</span></h2>
                        <button class="bg-volt text-ink-950 px-8 py-3 rounded-2xl font-display font-800 text-sm w-fit hover:bg-volt-dark transition-all transform hover:scale-105">EXPLORAR OFERTAS</button>
                    </div>
                    <div class="absolute right-0 top-0 h-full w-1/2 flex items-center justify-center text-ink-700 opacity-20 font-display text-9xl font-900 select-none">OFF</div>
                </div>

                <!-- Banner 2: Lo último -->
                <div class="w-full flex-none flex-shrink-0 h-full relative bg-ink-800">
                    <div class="absolute inset-0 bg-gradient-to-r from-ink-950 via-ink-950/40 to-transparent z-10"></div>
                    <div class="relative z-20 h-full flex flex-col justify-center px-12 md:px-20">
                        <span class="text-volt font-bold tracking-[0.3em] text-xs mb-3 uppercase">Nuevos Ingresos</span>
                        <h2 class="font-display text-4xl md:text-6xl font-800 text-white leading-tight mb-6">GEFORCE RTX<br><span class="text-white/50">SERIES 50</span></h2>
                        <button class="bg-white text-ink-950 px-8 py-3 rounded-2xl font-display font-800 text-sm w-fit hover:bg-ink-100 transition-all transform hover:scale-105">VER LANZAMIENTOS</button>
                    </div>
                    <div class="absolute right-0 top-0 h-full w-1/2 flex items-center justify-center text-volt opacity-10 font-display text-9xl font-900 select-none">NEW</div>
                </div>
            </div>

            <!-- Controles -->
            <div class="absolute inset-x-0 bottom-6 z-30 flex justify-center gap-3">
                <button onclick="goToSlide(0)" class="carousel-dot w-12 h-1.5 rounded-full bg-volt transition-all"></button>
                <button onclick="goToSlide(1)" class="carousel-dot w-12 h-1.5 rounded-full bg-ink-600 transition-all hover:bg-ink-500"></button>
            </div>

            <button onclick="prevSlide()" class="absolute left-4 top-1/2 -translate-y-1/2 z-30 p-4 rounded-full bg-ink-950/50 text-white opacity-0 group-hover:opacity-100 transition-opacity hover:bg-volt hover:text-ink-950">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg>
            </button>
            <button onclick="nextSlide()" class="absolute right-4 top-1/2 -translate-y-1/2 z-30 p-4 rounded-full bg-ink-950/50 text-white opacity-0 group-hover:opacity-100 transition-opacity hover:bg-volt hover:text-ink-950">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"/></svg>
            </button>
        </div>
    </div>

    <main class="max-w-7xl mx-auto px-6 py-10">
        <div class="flex items-center justify-between mb-8">
            <h2 id="products-title" class="font-display text-3xl font-800">Nuestros Productos</h2>
            <p id="search-status" class="hidden text-ink-400 text-sm italic">Mostrando resultados para: <span id="search-term" class="text-volt font-bold"></span></p>
        </div>
        
        <div id="products-grid" class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6">
            <% for(Producto p : productos) { %>
            <div class="product-card bg-ink-800 border border-ink-600 rounded-2xl p-5 hover:border-volt/50 transition-all" 
                 data-name="<%= p.getNombre().toLowerCase() %>" 
                 data-desc="<%= p.getDescripcion().toLowerCase() %>">
                <div class="h-40 bg-ink-700 rounded-xl mb-4 flex items-center justify-center font-display text-4xl text-ink-500"><%= p.getNombre().charAt(0) %></div>
                <h3 class="font-bold text-lg mb-1 cursor-pointer hover:text-volt transition-colors" onclick="location.href='detalleProducto.jsp?id=<%= p.getId() %>'"><%= p.getNombre() %></h3>
                <p class="text-ink-400 text-sm mb-4 line-clamp-2"><%= p.getDescripcion() %></p>
                <div class="flex items-center justify-between">
                    <span class="text-volt font-display text-xl font-800">S/ <%= p.getPrecio() %></span>
                    <button onclick="addToCart('<%= p.getId() %>')" class="bg-volt text-ink-950 px-3 py-1.5 rounded-lg text-xs font-bold hover:bg-volt-dark">AGREGAR</button>
                </div>
            </div>
            <% } %>
        </div>
    </main>

    <script>
        let currentSlide = 0;
        const track = document.getElementById('carousel-track');
        const totalSlides = track.children.length;
        const dots = document.querySelectorAll('.carousel-dot');

        function updateCarousel() {
            // El desplazamiento debe ser del 100% por cada slide para que se mueva un banner completo
            track.style.transform = 'translateX(-' + (currentSlide * 100) + '%)';
            dots.forEach((dot, index) => {
                dot.classList.toggle('bg-volt', index === currentSlide);
                dot.classList.toggle('bg-ink-600', index !== currentSlide);
            });
        }

        function nextSlide() { currentSlide = (currentSlide + 1) % totalSlides; updateCarousel(); }
        function prevSlide() { currentSlide = (currentSlide - 1 + totalSlides) % totalSlides; updateCarousel(); }
        function goToSlide(index) { currentSlide = index; updateCarousel(); }

        // Auto-play cada 8 segundos
        setInterval(nextSlide, 8000);

        // Detectar búsqueda desde parámetros de URL al cargar
        document.addEventListener('DOMContentLoaded', () => {
            const params = new URLSearchParams(window.location.search);
            const query = params.get('search');
            if(query) {
                const searchInput = document.getElementById('nav-search');
                if(searchInput) {
                    searchInput.value = query;
                    if(typeof performSearch === 'function') performSearch();
                }
            }
        });
    </script>
</body>
</html>