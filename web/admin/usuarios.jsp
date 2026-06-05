<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Usuarios - TechStore</title>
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
        <div class="flex flex-col md:flex-row justify-between items-start md:items-center gap-6 mb-12">
            <div>
                <h2 class="font-display text-2xl font-800 italic uppercase">Gestión de <span class="text-volt">Usuarios</span></h2>
                <p class="text-ink-400 mt-2 text-sm ml-6 italic">Control de accesos y perfiles de clientes y administradores.</p>
            </div>
            <button onclick="openUserModal('nuevo', {id: '${proximoId}'})" class="bg-volt text-ink-950 px-8 py-4 rounded-2xl font-display font-800 text-xs tracking-widest hover:bg-volt-dark transition-all shadow-lg uppercase">
                Nuevo Usuario
            </button>
        </div>

        <div class="bg-ink-800 border border-ink-700 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <table class="w-full text-left">
                <thead class="bg-ink-900/40">
                    <tr>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">ID</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Usuario</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Contacto</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500">Rol</th>
                        <th class="p-6 text-[10px] uppercase tracking-[0.3em] text-ink-500 text-right">Acciones</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-ink-700/50">
                    <c:forEach var="u" items="${lista}">
                        <tr class="hover:bg-ink-900/30 transition-all group">
                            <td class="p-6 font-mono text-[10px] text-ink-500">#${u.id}</td>
                            <td class="p-6">
                                <div class="font-bold text-ink-50 group-hover:text-volt transition-colors">${u.nombre} ${u.apellido}</div>
                                <div class="text-[10px] text-ink-500 uppercase tracking-tighter">DNI: ${u.dni}</div>
                            </td>
                            <td class="p-6">
                                <div class="text-xs text-ink-100">${u.email}</div>
                                <div class="text-[10px] text-ink-500 font-bold">${u.telefono}</div>
                            </td>
                            <td class="p-6">
                                <span class="px-3 py-1 rounded-full text-[9px] font-900 uppercase tracking-widest border ${u.rol == 'ADMIN' ? 'bg-volt/10 border-volt/30 text-volt' : 'bg-ink-900 border-ink-700 text-ink-400'}">
                                    ${u.rol}
                                </span>
                            </td>
                            <td class="p-6 text-right">
                                <div class="flex justify-end gap-3">
                                    <button onclick="openUserModal('editar', {id:'${u.id}', email:'${u.email}', rol:'${u.rol}', nombre:'${u.nombre}', apellido:'${u.apellido}', dni:'${u.dni}', telefono:'${u.telefono}'})" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-volt border border-ink-700 transition-all">
                                        <i class="fas fa-user-edit"></i>
                                    </button>
                                    <button onclick="deleteUser('${u.id}')" 
                                            class="w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 hover:text-red-500 border border-ink-700 transition-all">
                                        <i class="fas fa-user-minus"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Modal Usuario -->
    <div id="modal-user" class="fixed inset-0 z-50 hidden items-center justify-center bg-ink-950/80 backdrop-blur-sm p-4">
        <div class="bg-ink-800 border border-ink-700 w-full max-w-2xl rounded-[2.5rem] shadow-2xl overflow-hidden animate-pop">
            <div class="p-8 border-b border-ink-700 flex justify-between items-center bg-ink-900/40">
                <h3 id="user-modal-title" class="font-display text-xl font-800 italic uppercase text-ink-50">Usuario</h3>
                <button onclick="closeModal('modal-user')" class="text-ink-400 hover:text-volt"><i class="fas fa-times text-xl"></i></button>
            </div>
            <form action="admin" method="POST" class="p-10 grid grid-cols-1 md:grid-cols-2 gap-6">
                <input type="hidden" name="accion" value="guardarUsuario">
                <input type="hidden" name="modo" id="user-modo" value="nuevo">
                
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">ID Sistema</label>
                    <input type="text" name="id" id="user-id" readonly class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 opacity-50 font-mono">
                </div>
                <div class="space-y-2">
                    <label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Rol de Acceso</label>
                    <select name="rol" id="user-rol" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 outline-none focus:border-volt/50">
                        <option value="CLIENTE">CLIENTE</option>
                        <option value="ADMIN">ADMINISTRADOR</option>
                    </select>
                </div>
                <div class="space-y-2"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Nombres</label><input type="text" name="nombre" id="user-nombre" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                <div class="space-y-2"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Apellidos</label><input type="text" name="apellido" id="user-apellido" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                <div class="space-y-2"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Correo Electrónico</label><input type="email" name="email" id="user-email" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                <div class="space-y-2" id="div-pass"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Contraseña</label><input type="password" name="contrasena" id="user-pass" class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                <div class="space-y-2"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">DNI</label><input type="text" name="dni" id="user-dni" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                <div class="space-y-2"><label class="text-[10px] font-900 text-ink-400 uppercase tracking-widest ml-2">Teléfono</label><input type="text" name="telefono" id="user-telefono" required class="w-full bg-ink-900 border border-ink-700 rounded-2xl py-4 px-6 text-ink-100 focus:border-volt/50 outline-none"></div>
                
                <div class="md:col-span-2 pt-4">
                    <button type="submit" class="w-full bg-volt text-ink-950 py-5 rounded-2xl font-display font-800 text-xs tracking-[0.2em] uppercase hover:bg-volt-dark transition-all transform hover:scale-[1.01]">
                        Guardar Configuración de Usuario
                    </button>
                </div>
            </form>
        </div>
    </div>
    <script src="admin/js/usuarios.js"></script>
</body>
</html>