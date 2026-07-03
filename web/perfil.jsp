<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty usuario}"><c:redirect url="login.jsp"/></c:if>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mi Perfil - TechStore</title>
    <%@ include file="logo.jsp" %>

    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>

<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">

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
                        <p class="text-ink-50 font-mono font-bold">${uPerfil.id}</p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Rol de Cuenta</span>
                        <span class="inline-block mt-1 px-3 py-1 bg-volt/10 border border-volt/20 text-volt rounded-full text-[10px] font-900 uppercase tracking-wider">
                            ${uPerfil.rol}
                        </span>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Correo Electrónico</span>
                        <p class="text-ink-50 font-semibold text-sm truncate">${uPerfil.email}</p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Nombre Completo</span>
                        <p class="text-ink-100 font-medium">${uPerfil.nombre} ${uPerfil.apellido}</p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">DNI</span>
                        <p class="text-ink-100 font-medium">${uPerfil.dni}</p>
                    </div>
                    <div class="bg-ink-700/30 p-4 rounded-2xl border border-ink-700">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest block mb-1">Teléfono</span>
                        <p class="text-ink-100 font-medium">${uPerfil.telefono}</p>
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
                    <form action="perfil" method="post" class="space-y-6">
                        <input type="hidden" name="accion" value="Actualizar">

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Nombre</span>
                                <input type="text" name="nombre" placeholder="Tu nombre" value="${uPerfil.nombre}" required pattern="[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\s]+"
                                       oninvalid="this.setCustomValidity('El nombre solo puede contener letras.')" oninput="this.setCustomValidity('')"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Apellido</span>
                                <input type="text" name="apellido" placeholder="Tu apellido" value="${uPerfil.apellido}" required pattern="[A-Za-zÁÉÍÓÚáéíóúÑñüÜ\s]+"
                                       oninvalid="this.setCustomValidity('El apellido solo puede contener letras.')" oninput="this.setCustomValidity('')"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">DNI (Documento de Identidad)</span>
                                <input type="text" name="dni" placeholder="Número de DNI" value="${uPerfil.dni}" required maxlength="8" minlength="8" pattern="\d{8}"
                                       oninvalid="this.setCustomValidity('El DNI debe tener 8 dígitos.')" oninput="this.setCustomValidity('')"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Teléfono móvil</span>
                                <input type="text" name="telefono" placeholder="Número de teléfono" value="${uPerfil.telefono}" required maxlength="9" minlength="9" pattern="9\d{8}"
                                       oninvalid="this.setCustomValidity('Debe ser un celular válido (9 dígitos, empieza con 9).')" oninput="this.setCustomValidity('')"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                        </div>

                        <div class="flex justify-end pt-2">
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
                    <form action="perfil" method="post" class="space-y-6">
                        <input type="hidden" name="accion" value="CambiarPassword">

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Contraseña Actual</span>
                                <input type="password" name="actual" placeholder="••••••••" required
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Nueva Contraseña</span>
                                <input type="password" name="nueva" placeholder="Mín. 8 caracteres, 1 mayúscula, 1 número y 1 símbolo" required minlength="8" pattern="^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$"
                                       oninvalid="this.setCustomValidity('La contraseña debe tener al menos 8 caracteres, una mayúscula, un número y un símbolo')" oninput="this.setCustomValidity('')"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3.5 text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>
                        </div>

                        <div class="flex justify-end pt-2">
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
                        ${totalDirecciones} Registradas
                    </span>
                </div>

                <div class="bg-ink-900/40 border border-ink-700 rounded-2xl p-5 mb-8">
                    <h3 class="text-ink-50 font-bold text-sm uppercase tracking-wider mb-4">Agregar nueva dirección</h3>
                    <form action="direcciones" method="post">
                        <input type="hidden" name="accion" value="Agregar">

                        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                            <input type="text" name="direccion" placeholder="Calle, Av, Nro, Dpto" required
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                            <input type="text" name="ciudad" placeholder="Ciudad / Distrito" required
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                            <input type="text" name="referencia" placeholder="Referencia (Opcional)"
                                   class="bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50">
                        </div>

                        <button type="submit" class="mt-4 bg-volt text-ink-950 px-6 py-2.5 rounded-xl font-display font-800 text-xs tracking-wider hover:bg-volt-dark transition-all">
                            AÑADIR DIRECCIÓN
                        </button>
                    </form>
                </div>

                <c:if test="${empty direcciones}">
                    <div class="text-center py-8 bg-ink-900/20 border border-dashed border-ink-700 rounded-2xl">
                        <p class="text-ink-400 text-sm italic">No tienes direcciones de entrega registradas.</p>
                    </div>
                </c:if>

                <div class="space-y-4">
                    <c:forEach var="d" items="${direcciones}">
                    <div class="bg-ink-900/30 border border-ink-700 rounded-2xl p-5 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 transition-all hover:border-ink-600">
                        <div class="space-y-1">
                            <h4 class="text-ink-50 font-bold text-base">${d.direccion}</h4>
                            <p class="text-ink-300 text-xs"><strong>Ciudad:</strong> ${d.ciudad}</p>
                            <c:if test="${not empty d.referencia}">
                                <p class="text-ink-400 text-xs italic"><strong>Ref:</strong> ${d.referencia}</p>
                            </c:if>
                            
                            <c:if test="${d.principal}">
                                <span class="inline-block mt-2 px-2.5 py-0.5 rounded-full bg-green-500/10 border border-green-500/20 text-green-400 text-[9px] font-900 uppercase tracking-widest">
                                    Principal
                                </span>
                            </c:if>
                        </div>

                        <div class="flex flex-col sm:flex-row gap-3 self-end sm:self-auto">
                            <button type="button" 
                                    class="edit-direction-btn bg-volt/10 border border-volt/20 text-volt hover:bg-volt/20 px-4 py-2 rounded-xl text-xs font-bold transition-all"
                                    data-id="${d.id}"
                                    data-direccion="${d.direccion}"
                                    data-referencia="${d.referencia}"
                                    data-ciudad="${d.ciudad}">
                                Editar
                            </button>

                            <form action="direcciones" method="post" class="">
                                <input type="hidden" name="accion" value="Eliminar">
                                <input type="hidden" name="id" value="${d.id}">
                                <button type="submit" class="delete-direction-btn bg-red-600/10 border border-red-600/20 text-red-400 hover:bg-red-600 hover:text-white px-4 py-2 rounded-xl text-xs font-bold transition-all">
                                    Eliminar
                                </button>
                            </form>
                        </div>
                    </div>
                    </c:forEach>
                </div>

                <!-- Modal Editar Dirección -->
                <div id="edit-direction-modal" class="fixed inset-0 bg-black/60 hidden items-center justify-center z-50">
                    <div class="bg-ink-900 rounded-[2rem] w-full max-w-xl mx-4 border border-ink-700 p-6">
                        <div class="flex items-center justify-between mb-4">
                            <h3 class="font-display text-ink-50 text-lg font-800">Editar Dirección</h3>
                            <button type="button" id="edit-direction-close" class="text-ink-400 hover:text-ink-50 transition-colors">Cerrar</button>
                        </div>

                        <form action="direcciones" method="post" class="space-y-4">
                            <input type="hidden" name="accion" value="Editar">
                            <input type="hidden" name="id" id="edit-direction-id">

                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Dirección</span>
                                <input type="text" name="direccion" id="edit-direction-direccion" required
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>

                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Ciudad</span>
                                <input type="text" name="ciudad" id="edit-direction-ciudad" required
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>

                            <div>
                                <span class="text-[10px] text-ink-400 font-900 uppercase tracking-widest block mb-2">Referencia (Opcional)</span>
                                <input type="text" name="referencia" id="edit-direction-referencia"
                                       class="w-full bg-ink-700 border border-ink-600 rounded-xl p-3 text-sm text-ink-50 placeholder-ink-500 focus:outline-none focus:border-volt/50 transition-colors">
                            </div>

                            <div class="flex justify-end pt-2">
                                <button type="submit" class="bg-volt text-ink-950 px-8 py-3.5 rounded-2xl font-display font-800 text-sm hover:bg-volt-dark transition-all transform hover:scale-[1.02]">
                                    GUARDAR CAMBIOS
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <div class="bg-ink-800 border border-ink-600 rounded-[2rem] p-6 md:p-8 shadow-xl flex flex-col sm:flex-row justify-between items-center gap-6">
                <div>
                    <h3 class="text-ink-50 font-bold text-lg mb-1">¿Qué deseas hacer ahora?</h3>
                    <p class="text-ink-400 text-sm">Tienes un total de <span class="text-volt font-bold">${totalDirecciones} direcciones</span> guardadas en tu perfil.</p>
                </div>
                <div class="flex flex-wrap gap-4 w-full sm:w-auto justify-end">
                    <a href="pedidos?accion=verMisPedidos" class="w-full sm:w-auto text-center bg-ink-700 hover:bg-ink-600 border border-ink-600 text-ink-100 px-6 py-3 rounded-xl font-bold text-sm transition-colors">
                        Historial de Pedidos
                    </a>
                    <a href="productos" class="w-full sm:w-auto text-center bg-volt text-ink-950 px-6 py-3 rounded-xl font-display font-800 text-sm hover:bg-volt-dark transition-all">
                        SEGUIR COMPRANDO
                    </a>
                </div>
            </div>

        </div>
    </div>

    <!-- Sistema de Notificaciones -->
    <c:if test="${not empty param.res}">
        <c:set var="isOk" value="${param.res == 'datos_ok' || param.res == 'pass_ok'}" />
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
                        <c:when test="${param.res == 'datos_ok'}">Tus datos personales se han actualizado correctamente.</c:when>
                        <c:when test="${param.res == 'pass_ok'}">Tu contraseña se ha cambiado con éxito.</c:when>
                        <c:when test="${param.res == 'pass_error'}">La contraseña actual que ingresaste es incorrecta.</c:when>
                        <c:otherwise>Hubo un fallo al procesar la solicitud.</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </div>
    </c:if>

    <script>
        // Animación de salida para el toast
        const toast = document.getElementById('toast-notif');
        if (toast) {
            setTimeout(() => {
                toast.style.transition = 'all 0.6s cubic-bezier(0.4, 0, 0.2, 1)';
                toast.style.opacity = '0';
                toast.style.transform = 'translateX(100px)';
                setTimeout(() => {
                    toast.remove();
                    // Limpiamos la URL para que el toast no reaparezca si se recarga la página
                    window.history.replaceState({}, document.title, window.location.pathname);
                }, 600);
            }, 5000);
        }
    </script>

    <script src="js/perfil.js" defer></script>
    <%@ include file="footer.jsp" %>
</body>
</html>