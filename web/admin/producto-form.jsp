<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>${p != null ? 'Editar' : 'Nuevo'} Producto - TechStore</title>
    <script>
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
    <%@ include file="/logo.jsp" %>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex font-sans transition-colors duration-300">
    
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12 max-w-4xl">
        <jsp:include page="navbar_admin.jsp" />
        
        <div class="mb-10">
            <a href="admin?accion=productos" class="text-ink-400 hover:text-volt transition-colors flex items-center gap-2 text-xs font-bold uppercase tracking-widest mb-2">
                <i class="fas fa-arrow-left"></i> Volver al Inventario
            </a>
            <h2 class="font-display text-4xl font-800 italic">
                ${p != null ? 'Editar' : 'Nuevo'} <span class="text-volt">Producto</span>
            </h2>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl">
            <form action="admin" method="POST" enctype="multipart/form-data" class="space-y-8">
                <input type="hidden" name="accion" value="guardar">
                <input type="hidden" name="modo" value="${p != null ? 'edit' : 'new'}">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
                    <!-- ID -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID del Producto</label>
                        <input type="text" name="id" value="${p != null ? p.id : proximoId}" readonly required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-mono opacity-50 cursor-not-allowed"
                               placeholder="P001">
                    </div>
                    
                    <!-- Nombre -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre Comercial</label>
                        <input type="text" name="nombre" value="${p.nombre}" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none"
                               placeholder="Ej: Teclado Mecánico RGB">
                    </div>

                    <!-- Proveedor -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Proveedor</label>
                        <select name="id_proveedor" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <c:forEach var="prov" items="${proveedores}">
                                <option value="${prov.id}" ${p.idProveedor == prov.id ? 'selected' : ''}>${prov.nombre}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- Categoría -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Categoría</label>
                        <select name="id_categoria" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <c:forEach var="cat" items="${categorias}">
                                <option value="${cat.id}" ${p.categoria.id == cat.id ? 'selected' : ''}>${cat.nombre}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- Precio -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Precio (S/)</label>
                        <input type="number" step="0.01" name="precio" value="${p.precio}" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-bold">
                    </div>

                    <!-- Stock -->
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Stock Inicial</label>
                        <input type="number" name="stock" value="${p.stock}" required
                               class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
                    </div>
                </div>

                <!-- Imagen -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Imagen del Producto</label>
                    <input type="file" name="imagen" accept="image/*" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 file:bg-volt file:border-none file:rounded-lg file:px-4 file:py-1 file:mr-4 file:text-ink-950 file:font-bold">
                </div>

                <!-- Descripcion -->
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Descripción Detallada</label>
                    <textarea name="descripcion" rows="4" required
                              class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none resize-none">${p.descripcion}</textarea>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        ${p != null ? 'Actualizar Cambios' : 'Registrar Producto'}
                    </button>
                </div>
            </form>
        </div>
    </main>

    <script>
        // Misma lógica de temas para mantener coherencia
        function updateThemeUI() {
            const isDark = document.documentElement.classList.contains('dark');
            const ball = document.getElementById('theme-ball');
            if(ball) ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';
        }

        function toggleTheme(e) {
            if(e) e.stopPropagation();
            const html = document.documentElement;
            if (html.classList.contains('dark')) {
                html.classList.remove('dark');
                localStorage.setItem('theme', 'light');
            } else {
                html.classList.add('dark');
                localStorage.setItem('theme', 'dark');
            }
            updateThemeUI();
        }

        document.addEventListener('DOMContentLoaded', updateThemeUI);
    </script>
</body>
</html>