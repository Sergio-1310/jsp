<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<script src="js/theme.js"></script>
<script src="admin/js/navbar_admin.js"></script>

<nav class="sticky top-0 z-50 bg-ink-900/90 backdrop-blur-md border-b border-ink-700 px-6 flex items-center h-16 w-full">
    <!-- Lado Izquierdo (Logo Management) -->
    <div class="flex-1 flex justify-start">
        <div class="font-display text-xl font-800 tracking-widest text-volt cursor-pointer" onclick="location.href='admin?accion=dashboard'">
            TECHSTORE<span class="text-white">MANAGEMENT</span>
        </div>
    </div>

    <!-- Centro (Accesos de Administración) -->
    <div class="flex items-center gap-4 max-w-2xl w-full justify-center">
        <!-- BUSCADOR (Consistente con la UI) -->
        <div class="flex-1 max-w-md relative group">
            <div class="relative">
                <input type="text" id="nav-search" placeholder="Buscar en inventario..." 
                       class="w-full bg-ink-800 border border-ink-600 rounded-full py-2 px-5 pr-12 text-sm text-ink-100 focus:border-volt/50 transition-all outline-none">
                <button class="absolute right-4 top-1/2 -translate-y-1/2 text-ink-400 hover:text-volt transition-colors">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
                </button>
            </div>
        </div>
    </div>

    <!-- Lado Derecho (Admin Profile & Theme) -->
    <div class="flex-1 flex items-center gap-5 justify-end">
        <div class="relative">
            <div class="flex items-center gap-2 group cursor-pointer" onclick="toggleUserDropdown(event)">
                <div class="w-10 h-10 flex items-center justify-center bg-ink-800 border border-ink-600 rounded-full text-volt group-hover:border-volt/50 transition-all">
                    <i class="fas fa-user-shield"></i>
                </div>
                <div class="hidden md:block">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest leading-none">Administrador</p>
                    <p class="text-xs text-ink-100 font-bold group-hover:text-volt transition-colors truncate max-w-[100px]">${usuario.nombre}</p>
                </div>
            </div>
            
            <div id="user-dropdown" class="hidden absolute top-full right-0 mt-3 w-56 bg-ink-800 border border-ink-600 rounded-2xl shadow-2xl overflow-hidden z-50 animate-fade-up">
                <div class="px-5 py-4 bg-ink-700/30">
                    <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-1">Cuenta Activa</p>
                    <p class="text-sm font-bold text-ink-50 truncate">${usuario.nombre} ${usuario.apellido}</p>
                </div>
                <!-- Theme Toggle -->
                <div class="px-5 py-2 flex items-center justify-between bg-ink-700/10">
                    <span class="text-[9px] text-ink-400 font-900 uppercase tracking-widest">TEMA</span>
                    <div class="flex items-center gap-2">
                        <span id="label-noche" class="text-[8px] font-900 uppercase tracking-tighter transition-colors">NOCHE</span>
                        <button onclick="toggleTheme(event)" id="theme-toggle" class="relative w-8 h-4 bg-ink-600 rounded-full transition-colors focus:outline-none">
                            <div id="theme-ball" class="absolute top-0.5 left-0.5 w-3 h-3 bg-volt rounded-full transition-transform duration-200"></div>
                        </button>
                        <span id="label-dia" class="text-[8px] font-900 uppercase tracking-tighter transition-colors">DIA</span>
                    </div>
                </div>
                <div class="h-px bg-ink-600 mx-3"></div>
                <a href="auth?accion=Salir" class="flex items-center gap-3 px-5 py-3 text-xs text-red-400 font-bold hover:bg-red-500/10 transition-colors">
                    <i class="fas fa-power-off"></i> Cerrar sesión administrativa
                </a>
            </div>
        </div>
    </div>
</nav>

<!-- Panel Lateral Izquierdo (Siempre Visible) -->
<aside class="fixed top-16 left-0 w-64 h-[calc(100vh-4rem)] bg-ink-900/50 backdrop-blur-md border-r border-ink-700 p-6 z-40 hidden md:block">
    <div class="mb-8">
        <p class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-4">Administración</p>
        <nav class="space-y-2">
            <c:set var="acc" value="${param.accion}" />
            <a href="admin?accion=dashboard" 
               class="flex items-center gap-3 px-4 py-3 rounded-xl text-xs font-bold transition-all ${empty acc || acc == 'dashboard' ? 'bg-volt text-ink-950 shadow-lg shadow-volt/10' : 'text-ink-400 hover:bg-ink-800 hover:text-volt'}">
                <i class="fas fa-th-large w-5"></i>
                DASHBOARD
            </a>
            <a href="admin?accion=productos" 
               class="flex items-center gap-3 px-4 py-3 rounded-xl text-xs font-bold transition-all ${acc == 'productos' ? 'bg-volt text-ink-950 shadow-lg shadow-volt/10' : 'text-ink-400 hover:bg-ink-800 hover:text-volt'}">
                <i class="fas fa-box w-5"></i>
                PRODUCTOS
            </a>
            <a href="admin?accion=categorias" 
               class="flex items-center gap-3 px-4 py-3 rounded-xl text-xs font-bold transition-all ${acc == 'categorias' ? 'bg-volt text-ink-950 shadow-lg shadow-volt/10' : 'text-ink-400 hover:bg-ink-800 hover:text-volt'}">
                <i class="fas fa-tags w-5"></i>
                CATEGORÍAS
            </a>
            <a href="admin?accion=proveedores" 
               class="flex items-center gap-3 px-4 py-3 rounded-xl text-xs font-bold transition-all ${acc == 'proveedores' ? 'bg-volt text-ink-950 shadow-lg shadow-volt/10' : 'text-ink-400 hover:bg-ink-800 hover:text-volt'}">
                <i class="fas fa-truck w-5"></i>
                PROVEEDORES
            </a>
            <a href="admin?accion=usuarios" 
               class="flex items-center gap-3 px-4 py-3 rounded-xl text-xs font-bold transition-all ${acc == 'usuarios' ? 'bg-volt text-ink-950 shadow-lg shadow-volt/10' : 'text-ink-400 hover:bg-ink-800 hover:text-volt'}">
                <i class="fas fa-users w-5"></i>
                USUARIOS
            </a>
        </nav>
    </div>
    
    <div class="absolute bottom-10 left-6 right-6 p-4 bg-ink-800/50 border border-ink-700 rounded-2xl">
        <p class="text-[9px] text-ink-500 font-900 uppercase mb-1">Status</p>
        <p class="text-[10px] text-volt font-bold flex items-center gap-2"><span class="w-2 h-2 bg-volt rounded-full animate-pulse"></span> Servidor Activo</p>
    </div>
</aside>
