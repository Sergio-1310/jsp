<%@page import="modelo.*"%>
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    UsuarioDAO usuarioDAO = new UsuarioDAO();
    DireccionDAO direccionDAO = new DireccionDAO();

    usuario = usuarioDAO.obtenerPorId(usuario.getId());

    List<Direccion> direcciones =
            direccionDAO.listarPorUsuario(usuario.getId());

    int totalDirecciones =
            direccionDAO.contarDirecciones(usuario.getId());

    // 1. Intentamos capturar los mensajes desde el Request (por si se hace forward)
    String msgPerfil = (String) request.getAttribute("msgPerfil");
    String msgPassword = (String) request.getAttribute("msgPassword");
    String msgDireccion = (String) request.getAttribute("msgDireccion");
    
    // 2. Como usamos sendRedirect, los recuperamos de la SESIÓN y los eliminamos inmediatamente
    if (msgPerfil == null) { 
        msgPerfil = (String) session.getAttribute("msgPerfil"); 
        session.removeAttribute("msgPerfil"); 
    }
    if (msgPassword == null) { 
        msgPassword = (String) session.getAttribute("msgPassword"); 
        session.removeAttribute("msgPassword"); 
    }
    if (msgDireccion == null) { 
        msgDireccion = (String) session.getAttribute("msgDireccion"); 
        session.removeAttribute("msgDireccion"); 
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mi Perfil - TechStore</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>

<body class="bg-ink-950 min-h-screen pb-20">

    <%@ include file="navbar.jsp" %>

    <div class="max-w-5xl mx-auto py-12 px-6">
        
        <header class="mb-10">
            <h1 class="font-display text-4xl font-800 text-ink-50 uppercase tracking-tight">Mi <span class="text-volt">Perfil</span></h1>
            <p class="text-ink-400 mt-2">Gestiona tus datos personales, direcciones y seguridad de cuenta.</p>
        </header>

        <div class="space-y-8">
            
            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] overflow-hidden shadow-xl">
                <div class="p-6 md:p-8 border-b border-ink-700 bg-ink-900/30">
                    <h2 class="font-display text-xl font-800 text-ink-50 uppercase tracking-wider">
                        Información de Cuenta
                    </h2>
                </div>
                
                <div class="p-6 md:p-8 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">ID Usuario</span>
                        <p class="text-ink-50 font-mono font-bold"><%= usuario.getId() %></p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Rol de Cuenta</span>
                        <span class="inline-block mt-1 px-3 py-1 bg-volt/10 border border-volt/20 text-volt rounded-full text-[10px] font-900 uppercase tracking-wider">
                            <%= usuario.getRol() %>
                        </span>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Correo Electrónico</span>
                        <p class="text-ink-50 font-semibold text-sm truncate"><%= usuario.getEmail() %></p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Nombre Completo</span>
                        <p class="text-ink-100 font-medium"><%= (usuario.getNombre() == null ? "" : usuario.getNombre()) + " " + (usuario.getApellido() == null ? "" : usuario.getApellido()) %></p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">DNI</span>
                        <p class="text-ink-100 font-medium"><%= usuario.getDni() == null ? "" : usuario.getDni() %></p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Teléfono</span>
                        <p class="text-ink-100 font-medium"><%= usuario.getTelefono() == null ? "" : usuario.getTelefono() %></p>
                    </div>
                </div>
            </div>

            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] overflow-hidden shadow-xl">
                <div class="p-6 md:p-8 border-b border-ink-700 bg-ink-900/30">
                    <h2 class="font-display text-xl font-800 text-ink-50 uppercase tracking-wider">
                        Editar Perfil
                    </h2>
                </div>
                
                <div class="p-6 md:p-8">
                    <form action="ControladorPerfil" method="post" class="space-y-6">
                        <input type="hidden" name="accion" value="Actualizar">

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Nombre</span>
                                <input type="text" name="nombre" placeholder="Tu nombre" value="<%= usuario.getNombre() == null ? "" : usuario.getNombre() %>"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Apellido</span>
                                <input type="text" name="apellido" placeholder="Tu apellido" value="<%= usuario.getApellido() == null ? "" : usuario.getApellido() %>"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">DNI (Documento de Identidad)</span>
                                <input type="text" name="dni" placeholder="Número de DNI" value="<%= usuario.getDni() == null ? "" : usuario.getDni() %>"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Teléfono móvil</span>
                                <input type="text" name="telefono" placeholder="Número de teléfono" value="<%= usuario.getTelefono() == null ? "" : usuario.getTelefono() %>"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                        </div>

                        <div class="flex items-center justify-between pt-2">
                            <div class="flex-1 mr-4">
                                <% if (msgPerfil != null) { %>
                                    <div class="text-sm font-semibold text-emerald-400 flex items-center gap-2 animate-fade-in">
                                        <span class="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
                                        <%= msgPerfil %>
                                    </div>
                                <% } %>
                            </div>
                            <button type="submit" class="bg-volt text-ink-950 px-8 py-3.5 rounded-2xl font-display font-800 text-sm hover:bg-volt-dark transition-all transform hover:scale-[1.02]">
                                GUARDAR CAMBIOS
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] overflow-hidden shadow-xl">
                <div class="p-6 md:p-8 border-b border-ink-700 bg-ink-900/30">
                    <h2 class="font-display text-xl font-800 text-ink-50 uppercase tracking-wider">
                        Seguridad de la Cuenta
                    </h2>
                </div>
                
                <div class="p-6 md:p-8">
                    <form action="ControladorPerfil" method="post" class="space-y-6">
                        <input type="hidden" name="accion" value="CambiarPassword">

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Contraseña Actual</span>
                                <input type="password" name="actual" placeholder="••••••••"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Nueva Contraseña</span>
                                <input type="password" name="nueva" placeholder="Mínimo 6 caracteres"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                        </div>

                        <div class="flex items-center justify-between pt-2">
                            <div class="flex-1 mr-4">
                                <% if (msgPassword != null) { %>
                                    <div class="text-sm font-semibold text-emerald-400 flex items-center gap-2 animate-fade-in">
                                        <span class="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
                                        <%= msgPassword %>
                                    </div>
                                <% } %>
                            </div>
                            <button type="submit" class="bg-ink-900 border border-ink-600 text-ink-100 hover:text-volt hover:border-volt/50 px-8 py-3.5 rounded-2xl font-display font-800 text-sm transition-all transform hover:scale-[1.02]">
                                ACTUALIZAR CONTRASEÑA
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] p-6 md:p-8 shadow-xl">
                <div class="flex items-center justify-between mb-6">
                    <h2 class="font-display text-xl font-800 text-ink-50 uppercase tracking-wider">
                        Mis <span class="text-volt">Direcciones</span>
                    </h2>
                    <span class="px-4 py-1.5 rounded-full bg-volt/10 border border-volt/20 text-volt text-[10px] font-900 uppercase tracking-wider">
                        <%= totalDirecciones %> Registradas
                    </span>
                </div>

                <div class="bg-ink-900/40 border border-ink-700 rounded-2xl p-5 mb-8">
                    <h3 class="text-ink-50 font-bold text-sm uppercase tracking-wider mb-4">Agregar nueva dirección</h3>
                    <form action="ControladorDireccion" method="post">
                        <input type="hidden" name="accion" value="Agregar">

                        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                            <input type="text" name="direccion" placeholder="Calle, Av, Nro, Dpto" required
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                            <input type="text" name="ciudad" placeholder="Ciudad / Distrito" required
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                            <input type="text" name="referencia" placeholder="Referencia (Opcional)"
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                        </div>

                        <div class="flex items-center justify-between mt-4">
                            <div class="flex-1 mr-4">
                                <% if (msgDireccion != null) { %>
                                    <div class="text-sm font-semibold text-emerald-400 flex items-center gap-2 animate-fade-in">
                                        <span class="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
                                        <%= msgDireccion %>
                                    </div>
                                <% } %>
                            </div>
                            <button type="submit" class="bg-volt text-ink-950 px-6 py-2.5 rounded-xl font-display font-800 text-xs tracking-wider hover:bg-volt-dark transition-all">
                                AÑADIR DIRECCIÓN
                            </button>
                        </div>
                    </form>
                </div>

                <% if(direcciones.isEmpty()){ %>
                    <div class="text-center py-8 bg-ink-900/20 border border-dashed border-ink-700 rounded-2xl">
                        <p class="text-ink-400 text-sm italic">No tienes direcciones de entrega registradas.</p>
                    </div>
                <% } %>

                <div class="space-y-4">
                    <% for(Direccion d : direcciones){ %>
                    <div class="bg-ink-900/30 border border-ink-700 rounded-2xl p-5 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 transition-all hover:border-ink-600">
                        <div class="space-y-1">
                            <h4 class="text-ink-50 font-bold text-base"><%= d.getDireccion() %></h4>
                            <p class="text-ink-300 text-xs"><strong>Ciudad:</strong> <%= d.getCiudad() %></p>
                            <% if(d.getReferencia() != null && !d.getReferencia().trim().isEmpty()) { %>
                                <p class="text-ink-400 text-xs italic"><strong>Ref:</strong> <%= d.getReferencia() %></p>
                            <% } %>
                            
                            <% if(d.isPrincipal()){ %>
                                <span class="inline-block mt-2 px-2.5 py-0.5 rounded-full bg-green-500/10 border border-green-500/20 text-green-400 text-[9px] font-900 uppercase tracking-widest">
                                    Principal
                                </span>
                            <% } %>
                        </div>

                        <form action="ControladorDireccion" method="post" class="self-end sm:self-auto">
                            <input type="hidden" name="accion" value="Eliminar">
                            <input type="hidden" name="id" value="<%= d.getId() %>">
                            <button type="submit" class="delete-direction-btn bg-red-600/10 border border-red-600/20 text-red-400 hover:bg-red-600 hover:text-white px-4 py-2 rounded-xl text-xs font-bold transition-all">
                                Eliminar
                            </button>
                        </form>
                    </div>
                    <% } %>
                </div>
            </div>

            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] p-6 md:p-8 shadow-xl flex flex-col sm:flex-row justify-between items-center gap-6">
                <div>
                    <h3 class="text-ink-50 font-bold text-lg mb-1">¿Qué deseas hacer ahora?</h3>
                    <p class="text-ink-400 text-sm">Tienes un total de <span class="text-volt font-bold"><%= totalDirecciones %> direcciones</span> guardadas in tu perfil.</p>
                </div>
                <div class="flex flex-wrap gap-4 w-full sm:w-auto justify-end">
                    <a href="pedidos.jsp" class="w-full sm:w-auto text-center bg-ink-700 hover:bg-ink-600 border border-ink-600 text-ink-100 px-6 py-3 rounded-xl font-bold text-sm transition-colors">
                        Historial de Pedidos
                    </a>
                    <a href="productos.jsp" class="w-full sm:w-auto text-center bg-volt text-ink-950 px-6 py-3 rounded-xl font-display font-800 text-sm hover:bg-volt-dark transition-all">
                        SEGUIR COMPRANDO
                    </a>
                </div>
            </div>

        </div>
    </div>

    <script src="js/perfil.js" defer></script>
</body>
</html>