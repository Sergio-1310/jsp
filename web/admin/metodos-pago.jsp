<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Métodos de Pago - TechStore</title>
    <%@ include file="../logo.jsp" %>
    <script>
        (function() {
            const t = localStorage.getItem('theme') || 'dark';
            if (t === 'dark') document.documentElement.classList.add('dark');
            else document.documentElement.classList.remove('dark');
        })();
    </script>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="${pageContext.request.contextPath}/js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex font-sans">
    <c:set var="paginaActiva" value="metodos" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Catalogo de <span class="text-volt">Métodos de Pago</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Administra los métodos de pago disponibles para el checkout.</p>
            </div>
            <button id="btn-abrir-modal" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-[0.15em] hover:bg-volt-dark transition-all transform hover:scale-105 shadow-[0_10px_25px_rgba(190,255,0,0.15)] uppercase">
                Agregar Método
            </button>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">ID</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Nombre</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="m" items="${metodos}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-volt">${m.id}</td>
                            <td class="p-6 text-ink-200">${m.nombre}</td>
                            <td class="p-6 text-right">
                                <div class="h-full flex items-center justify-end gap-2">
                                    <button onclick="abrirModalEditarMetodo('${m.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all">
                                        <i class="fas fa-pen-nib text-sm"></i>
                                    </button>
                                    <button onclick="eliminarMetodo('${m.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 hover:border-red-500/30 border border-ink-700 transition-all">
                                        <i class="fas fa-trash-can text-sm"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <div id="modal-metodo" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-lg max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalMetodo()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>
            <h2 class="font-display text-3xl font-800 italic mb-8">
                <span id="modal-title-accion">Registrar</span> <span class="text-volt">Método</span>
            </h2>
            <form id="form-metodo" class="space-y-6">
                <input type="hidden" name="accion" value="guardarMetodoPagoAjax">
                <input type="hidden" name="modo" value="new">
                <input type="hidden" name="id" id="form-id-metodo">

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nombre del método</label>
                    <input type="text" name="nombre" id="form-nombre-metodo" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none" placeholder="Ej: Tarjeta Crédito">
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        <span id="modal-button-text">Guardar Método</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <%-- Contenedor para las notificaciones (toasts) --%>
    <div id="toast-container" class="fixed bottom-8 right-8 z-[100] space-y-3">
    </div>

    <script src="${pageContext.request.contextPath}/admin/js/metodos-pago.js" defer></script>
</body>
</html>
