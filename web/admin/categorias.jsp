<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mantenimiento de Categorías - TechStore</title>
    <%@ include file="/logo.jsp" %>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col font-sans">
    <jsp:include page="navbar_admin.jsp" />
    <main class="flex-1 p-6 md:p-12 md:ml-64 transition-all">
        <div class="flex justify-between items-center mb-12">
            <div>
                <h2 class="font-display text-2xl font-800 italic uppercase">Categorías <span class="text-volt">de Productos</span></h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Organiza tu catálogo por familias de productos.</p>
            </div>
            <button onclick="openCatModal('nuevo', {id:'${proximoId}'})" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-widest hover:bg-volt-dark transition-all shadow-lg uppercase">
                Nueva Categoría
            </button>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">ID</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Nombre de Categoría</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Productos</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-ink-700/50">
                    <c:forEach var="cat" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-xs text-ink-500">#${cat.id}</td>
                            <td class="p-6 font-bold text-ink-50 group-hover:text-volt transition-colors">${cat.nombre}</td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-full bg-ink-900 border border-ink-700 text-[10px] font-bold text-ink-400 group-hover:border-volt/30 group-hover:text-volt transition-all">
                                    ${cat.totalProductos} ITEMS
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="openCatModal('editar', {id:'${cat.id}', nombre:'${cat.nombre}'})" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt border border-ink-700 transition-all">
                                        <i class="fas fa-edit"></i>
                                    </button>
                                    <button onclick="deleteCat('${cat.id}')" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-400 border border-ink-700 transition-all">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal Categoría -->
    <div id="modal-cat" class="fixed inset-0 z-50 hidden items-center justify-center bg-ink-950/80 backdrop-blur-sm p-4">
        <div class="bg-ink-800 border border-ink-700 w-full max-w-md rounded-[2.5rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-8 border-b border-ink-700 flex justify-between items-center bg-ink-900/40">
                <h3 id="cat-modal-title" class="font-display text-xl font-800 italic uppercase text-ink-50">Categoría</h3>
                <button onclick="closeModal('modal-cat')" class="text-ink-400 hover:text-volt"><i class="fas fa-times"></i></button>
            </div>
            <form action="admin" method="POST" class="p-10 space-y-6">
                <input type="hidden" name="accion" value="guardarCategoria">
                <input type="hidden" name="modo" id="cat-modo" value="nuevo">
                
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">ID Identificador</label>
                    <input type="text" name="id" id="cat-id" readonly required class="w-full bg-ink-950/50 border border-ink-700 rounded-2xl py-4 px-6 text-ink-400 outline-none cursor-not-allowed">
                </div>
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Nombre</label>
                    <input type="text" name="nombre" id="cat-nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 outline-none focus:border-volt/50">
                </div>
                <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-xs tracking-widest uppercase hover:bg-volt-dark transition-all">
                    Guardar Categoría
                </button>
            </form>
        </div>
    </div>
    <script src="admin/js/categorias.js"></script>
</body>
</html>
