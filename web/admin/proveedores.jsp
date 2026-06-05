<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mantenimiento de Proveedores - TechStore</title>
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
                <h2 class="font-display text-2xl font-800 italic uppercase">Nuestros <span class="text-volt">Proveedores</span></h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Gestiona los socios comerciales que surten tu inventario.</p>
            </div>
            <button onclick="openProvModal('nuevo', {id: '${proximoId}'})" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-widest hover:bg-volt-dark transition-all shadow-lg uppercase">
                Agregar Proveedor
            </button>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left">
                <thead class="bg-ink-900/40 border-b border-ink-700">
                    <tr>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Info</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Razón Social</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Contacto / Teléfono</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Email</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-ink-700/50">
                    <c:forEach var="prov" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-[10px] text-ink-500">#${prov.id}</td>
                            <td class="p-6 font-bold text-ink-50 group-hover:text-volt transition-colors">${prov.nombre}</td>
                            <td class="p-6">
                                <div class="text-sm text-ink-100">${prov.contacto}</div>
                                <div class="text-[10px] text-ink-500 uppercase tracking-wider">${prov.telefono}</div>
                            </td>
                            <td class="p-6 text-sm text-ink-400">${prov.email}</td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="openProvModal('editar', {id:'${prov.id}', nombre:'${prov.nombre}', contacto:'${prov.contacto}', telefono:'${prov.telefono}', email:'${prov.email}'})" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt border border-ink-700 transition-all">
                                        <i class="fas fa-edit"></i>
                                    </button>
                                    <button onclick="if(confirm('¿Eliminar proveedor?')) window.location.href='admin?accion=eliminarProveedor&id=${prov.id}'"
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 border border-ink-700 transition-all">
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

    <!-- Modal Proveedor -->
    <div id="modal-prov" class="fixed inset-0 z-50 hidden items-center justify-center bg-ink-950/80 backdrop-blur-sm p-4">
        <div class="bg-ink-800 border border-ink-700 w-full max-w-xl rounded-[2.5rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-8 border-b border-ink-700 flex justify-between items-center bg-ink-900/40">
                <h3 id="prov-modal-title" class="font-display text-xl font-800 italic uppercase text-ink-50">Proveedor</h3>
                <button onclick="closeModal('modal-prov')" class="text-ink-400 hover:text-volt"><i class="fas fa-times text-xl"></i></button>
            </div>
            <form action="admin" method="POST" class="p-10 grid grid-cols-1 md:grid-cols-2 gap-6">
                <input type="hidden" name="accion" value="guardarProveedor">
                <input type="hidden" name="modo" id="prov-modo" value="nuevo">
                
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">ID Proveedor</label>
                    <input type="text" name="id" id="prov-id" readonly class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 opacity-50 font-mono">
                </div>
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Nombre / Empresa</label>
                    <input type="text" name="nombre" id="prov-nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                </div>
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Persona de Contacto</label>
                    <input type="text" name="contacto" id="prov-contacto" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                </div>
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Teléfono</label>
                    <input type="text" name="telefono" id="prov-telefono" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                </div>
                <div class="space-y-2 md:col-span-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Correo Electrónico</label>
                    <input type="email" name="email" id="prov-email" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none">
                </div>
                <div class="md:col-span-2 pt-4">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-xs tracking-[0.2em] uppercase hover:bg-volt-dark transition-all transform hover:scale-[1.01]">
                        Guardar Proveedor
                    </button>
                </div>
            </form>
        </div>
    </div>
    <script src="admin/js/proveedores.js"></script>
</body>
</html>