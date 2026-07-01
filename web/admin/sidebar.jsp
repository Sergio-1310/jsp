<%@page contentType="text/html" pageEncoding="UTF-8"%> <%@taglib prefix="c"
uri="http://java.sun.com/jsp/jstl/core"%> <%-- Definimos las clases CSS para los
enlaces para no repetirlas --%>
<c:set
  var="claseActiva"
  value="flex items-center gap-4 p-4 bg-ink-800 text-volt border border-volt/20 rounded-[1.2rem] shadow-[0_10px_30px_rgba(0,0,0,0.3)]"
/>
<c:set
  var="claseInactiva"
  value="flex items-center gap-4 p-4 text-ink-400 hover:bg-ink-800 hover:text-ink-50 rounded-[1.2rem] transition-all group"
/>

<!-- Sidebar -->
<div
  class="w-72 bg-ink-900 border-r border-ink-700 p-8 flex flex-col sticky top-0 h-screen"
>
  <div class="mb-12">
    <h1 class="font-display text-2xl font-800 tracking-tighter uppercase">
      Tech<span class="text-volt">Store</span>
    </h1>
  </div>
  <nav class="space-y-3 flex-grow">
    <a
      href="admin?accion=dashboard"
      class="${paginaActiva == 'dashboard' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-th-large ${paginaActiva != 'dashboard' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Dashboard</span>
    </a>
    <a
      href="admin?accion=productos"
      class="${paginaActiva == 'productos' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-box ${paginaActiva != 'productos' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Productos</span>
    </a>
    <a
      href="admin?accion=categorias"
      class="${paginaActiva == 'categorias' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-tags ${paginaActiva != 'categorias' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Categorías</span>
    </a>
    <a
      href="admin?accion=proveedores"
      class="${paginaActiva == 'proveedores' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-truck-loading ${paginaActiva != 'proveedores' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Proveedores</span>
    </a>
    <a
      href="admin?accion=ingresos"
      class="${paginaActiva == 'ingresos' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-dolly-flatbed ${paginaActiva != 'ingresos' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Ingresos</span>
    </a>
    <a
      href="admin?accion=metodos"
      class="${paginaActiva == 'metodos' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-credit-card ${paginaActiva != 'metodos' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Métodos Pago</span>
    </a>
    <a
      href="admin?accion=envios"
      class="${paginaActiva == 'envios' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-shipping-fast ${paginaActiva != 'envios' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Envíos</span>
    </a>
    <a
      href="admin?accion=comentarios"
      class="${paginaActiva == 'comentarios' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-comments ${paginaActiva != 'comentarios' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Comentarios</span>
    </a>
    <a
      href="admin?accion=reportes"
      class="${paginaActiva == 'reportes' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-chart-line ${paginaActiva != 'reportes' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Reportes</span>
    </a>
    <a
      href="admin?accion=usuarios"
      class="${paginaActiva == 'usuarios' ? claseActiva : claseInactiva}"
    >
      <i
        class="fas fa-users ${paginaActiva != 'usuarios' ? 'group-hover:text-volt' : ''}"
      ></i>
      <span class="font-bold text-sm tracking-wide uppercase">Usuarios</span>
    </a>
  </nav>

  <!-- Selector de Tema -->
  <div
    class="px-5 py-4 bg-ink-800/30 rounded-[1.5rem] border border-ink-700/50 mb-8"
  >
    <p
      class="text-[9px] text-ink-500 font-900 uppercase tracking-widest mb-3 leading-none"
    >
      TEMA VISUAL
    </p>
    <div class="flex items-center gap-2">
      <span
        id="label-noche"
        class="text-[8px] font-900 uppercase tracking-tighter transition-colors"
        >NOCHE</span
      >
      <button
        onclick="toggleTheme(event)"
        id="theme-toggle"
        class="relative w-8 h-4 bg-ink-600 rounded-full transition-colors focus:outline-none"
      >
        <div
          id="theme-ball"
          class="absolute top-0.5 left-0.5 w-3 h-3 bg-volt rounded-full transition-transform duration-200"
        ></div>
      </button>
      <span
        id="label-dia"
        class="text-[8px] font-900 uppercase tracking-tighter transition-colors"
        >DIA</span
      >
    </div>
  </div>

  <a
    href="auth?accion=Salir"
    class="flex items-center gap-4 p-4 text-ink-500 hover:text-red-400 transition-colors font-display font-800 text-xs tracking-[0.2em]"
  >
    <i class="fas fa-power-off"></i> CERRAR SESIÓN
  </a>
</div>
