<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Productos - TechStore</title>
    <script>
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
    <%@ include file="/logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col font-sans">
    <jsp:include page="navbar_admin.jsp" />

    <main class="flex-1 p-6 md:p-12 md:ml-64 transition-all">
        
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-2xl font-800 italic uppercase">Gestión de <span class="text-volt">Inventario</span></h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Administra y controla el catálogo de productos activos.</p>
            </div>
            <button onclick="openProductModal('nuevo', {id: '${proximoId}'})" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Agregar Producto
            </button>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Info</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Producto</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Precio</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-ink-700/50">
                    <c:forEach var="p" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 text-[10px] font-mono text-ink-500">#${p.id}</td>
                            <td class="p-6">
                                <div class="flex items-center gap-4">
                                    <div class="w-12 h-12 bg-ink-900 rounded-xl flex items-center justify-center overflow-hidden border border-ink-700 group-hover:border-volt/30 transition-colors">
                                        <c:choose>
                                            <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                                            <c:otherwise><span class="text-volt font-display text-lg">${p.nombre.charAt(0)}</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div>
                                        <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${p.nombre}</div>
                                        <div class="text-[11px] text-ink-500 truncate w-48 mt-1 uppercase tracking-tighter">${p.descripcion}</div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 font-display font-800 text-volt text-lg italic">S/ ${p.precio}</td>
                            <td class="p-6">
                                <div class="flex flex-col gap-1">
                                    <span class="text-[10px] font-bold text-ink-400 uppercase tracking-widest">${p.stock} Disponibles</span>
                                    <div class="w-24 h-1.5 bg-ink-900 rounded-full overflow-hidden border border-ink-700">
                                        <div class="h-full ${p.stock < 5 ? 'bg-red-500' : 'bg-volt'} opacity-80" style="width: ${p.stock > 100 ? 100 : p.stock}%"></div>
                                    </div>
                                </div>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                <a href="javascript:void(0)" 
                                   onclick="openProductModal('editar', {id:'${p.id}', nombre:'${fn:replace(p.nombre, "'", "\\'")}', desc:'${fn:replace(p.descripcion, "'", "\\'")}', precio:'${p.precio}', stock:'${p.stock}', cat:'${p.categoria.id}', prov:'${p.idProveedor}'})"
                                   class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                    <i class="fas fa-pen-nib text-sm"></i>
                                </a>
                                <button 
                                   onclick="if(confirm('¿Seguro?')) window.location.href='admin?accion=eliminarProducto&id=${p.id}'" 
                                   class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
                                    <i class="fas fa-trash-alt text-sm"></i>
                                </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal de Gestión de Productos -->
    <div id="modal-product" class="fixed inset-0 z-50 hidden items-center justify-center bg-ink-950/80 backdrop-blur-sm p-4">
        <div class="bg-ink-800 border border-ink-700 w-full max-w-2xl rounded-[2.5rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-8 border-b border-ink-700 flex justify-between items-center bg-ink-900/40">
                <h3 id="modal-title" class="font-display text-xl font-800 italic uppercase text-ink-50">Producto</h3>
                <button onclick="closeModal('modal-product')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt border border-ink-700 transition-all">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            
            <form action="admin" method="POST" enctype="multipart/form-data" class="p-10 space-y-6">
                <input type="hidden" name="accion" id="form-accion" value="insertarProducto">
                
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID del Producto</label>
                        <input type="text" name="id" id="prod-id" readonly required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-mono opacity-50 cursor-not-allowed">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre Comercial</label>
                        <input type="text" name="nombre" id="prod-nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Precio (S/)</label>
                        <input type="number" step="0.01" name="precio" id="prod-precio" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none font-bold">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Stock Disponible</label>
                        <input type="number" name="stock" id="prod-stock" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
                    </div>
                    <div class="space-y-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Categoría</label>
                        <select name="id_categoria" id="prod-cat" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <c:forEach var="cat" items="${categorias}">
                                <option value="${cat.id}">${cat.nombre}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="space-y-2 md:col-span-2">
                        <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Proveedor</label>
                        <select name="id_proveedor" id="prod-prov" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none appearance-none">
                            <c:forEach var="prov" items="${proveedores}">
                                <option value="${prov.id}">${prov.nombre}</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Imagen del Producto</label>
                    <input type="file" name="imagen" id="prod-imagen" accept="image/*" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 file:bg-volt file:border-none file:rounded-lg file:px-4 file:py-1 file:mr-4 file:text-ink-950 file:font-bold">
                </div>

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Descripción Detallada</label>
                    <textarea name="descripcion" id="prod-desc" rows="3" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none resize-none"></textarea>
                </div>

                <div class="pt-4">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-xs tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        Guardar Información
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Sistema de Notificaciones Mejorado -->
    <c:if test="${not empty param.res}">
        <c:set var="isOk" value="${param.res == 'ok'}" />
        <div id="toast-notif" class="fixed bottom-10 right-10 flex items-center gap-4 p-5 rounded-[1.5rem] shadow-2xl border toast-anim z-50 
            ${isOk ? 'bg-volt text-ink-950 border-volt/40' : 'bg-red-500 text-white border-red-400 shadow-red-900/20'}">
            <div class="w-10 h-10 rounded-full ${isOk ? 'bg-black/10' : 'bg-white/20'} flex items-center justify-center">
                <i class="fas ${isOk ? 'fa-check' : 'fa-triangle-exclamation'}"></i>
            </div>
            <div>
                <p class="font-display font-900 text-xs tracking-[0.2em] uppercase">
                    ${isOk ? '¡Operación Exitosa!' : '¡Error Detectado!'}
                </p>
                <p class="text-[11px] font-bold opacity-90 leading-tight">
                    <c:choose>
                        <c:when test="${param.res == 'ok'}">El producto se ha guardado correctamente en la base de datos.</c:when>
                        <c:when test="${param.res == 'error_db'}">Error de base de datos. Verifica la estructura de las tablas.</c:when>
                        <c:otherwise>Hubo un fallo crítico en el servidor al procesar la solicitud.</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </div>
    </c:if>
    <script src="admin/js/productos.js"></script>
</body>
</html>