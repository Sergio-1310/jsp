<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Envios - TechStore</title>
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
    <c:set var="paginaActiva" value="envios" scope="request"/>
    <%@ include file="sidebar.jsp" %>

    <main class="flex-1 p-12">
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-4xl font-800 flex items-center gap-4">
                    <span class="w-2 h-10 bg-volt rounded-full shadow-[0_0_15px_rgba(190,255,0,0.5)]"></span>
                    Gestión de <span class="text-volt">Envíos</span>
                </h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Edita el estado de cada envío de pedido fácilmente.</p>
            </div>
        </div>

        <div class="mb-8 flex flex-col md:flex-row gap-4">
            <div class="flex-grow">
                <input type="text" id="input-busqueda" placeholder="Buscar por ID envío, pedido, dirección o ciudad..." class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 transition-all outline-none">
            </div>
            <div class="w-full md:w-64">
                <select id="select-estado" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                    <option value="">Todos los estados</option>
                    <option value="SOLICITADO">SOLICITADO</option>
                    <option value="EMPAQUE">EMPAQUE</option>
                    <option value="EN_CAMINO">EN CAMINO</option>
                    <option value="ENTREGADO">ENTREGADO</option>
                    <option value="NO_ENTREGADO">NO ENTREGADO</option>
                </select>
            </div>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left border-collapse">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">ID Envío</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Pedido</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Destino</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500">Estado</th>
                        <th class="p-6 border-b border-ink-700 font-display text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody id="table-body" class="divide-y divide-ink-700/50">
                    <c:forEach var="e" items="${envios}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-volt">${e.id}</td>
                            <td class="p-6 text-ink-200">${e.idPedido}</td>
                            <td class="p-6">
                                <div class="font-medium text-sm text-ink-200">${e.direccion}</div>
                                <div class="text-[11px] text-ink-500 mt-1 font-mono">${e.ciudad}</div>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-lg text-xs font-bold ${e.estado == 'ENTREGADO' ? 'bg-green-500/20 text-green-400' : (e.estado == 'NO_ENTREGADO' ? 'bg-red-500/20 text-red-400' : 'bg-volt/20 text-volt')}">
                                    ${e.estado}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex items-center justify-end">
                                    <button onclick="abrirModalEditarEnvio('${e.id}')" class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt hover:border-volt/30 border border-ink-700 transition-all" title="Editar">
                                        <i class="fas fa-pen-nib text-sm"></i>
                                    </button>
                                </div>
                            </td>

                        </tr>

                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <div id="modal-envio" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4">
        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] p-10 shadow-2xl w-full max-w-xl max-h-[90vh] overflow-y-auto relative">
            <button onclick="cerrarModalEnvio()" class="absolute top-6 right-6 w-10 h-10 rounded-full bg-ink-900 text-ink-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center">
                <i class="fas fa-times"></i>
            </button>
            <h2 class="font-display text-3xl font-800 italic mb-8">
                Actualizar <span class="text-volt">Estado de Envío</span>
            </h2>
            <form id="form-envio" class="space-y-6">
                <input type="hidden" name="accion" value="guardarEnvioAjax">
                <input type="hidden" name="id" id="form-id-envio">

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">ID de Envío</label>
                    <input type="text" id="form-id-envio-display" readonly class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-400 font-mono outline-none cursor-not-allowed">
                </div>

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Pedido Relacionado</label>
                    <input type="text" id="form-id-pedido-display" readonly class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-400 font-mono outline-none cursor-not-allowed">
                </div>

                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-[0.2em] ml-2">Nuevo Estado</label>
                    <select name="estado" id="form-estado-envio" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                        <option value="SOLICITADO">SOLICITADO</option>
                        <option value="EMPAQUE">EMPAQUE</option>
                        <option value="EN_CAMINO">EN CAMINO</option>
                        <option value="ENTREGADO">ENTREGADO</option>
                        <option value="NO_ENTREGADO">NO ENTREGADO</option>
                    </select>
                </div>

                <div class="pt-6">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-sm tracking-[0.2em] hover:bg-volt-dark transition-all transform hover:scale-[1.02] shadow-[0_15px_30px_rgba(190,255,0,0.15)] uppercase">
                        Guardar Cambio
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/admin/js/envios.js" defer></script>
</body>
</html>
