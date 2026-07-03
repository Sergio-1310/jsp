document.addEventListener('DOMContentLoaded', function () {
    window.toggleComentario = function (id, estadoActual) {
        const nuevoEstado = estadoActual === 'ACTIVO' ? 'INACTIVO' : 'ACTIVO';
        const confirmMsg = `¿Seguro que deseas ${nuevoEstado === 'ACTIVO' ? 'ACTIVAR' : 'DESACTIVAR'} este comentario?`;
        if (!confirm(confirmMsg)) return;

        fetch(`admin?accion=cambiarEstadoComentario&id=${id}&estado=${nuevoEstado}`)
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    showToast(data.message || 'Estado actualizado con éxito.', 'ok');
                    
                    // Actualizar la UI dinámicamente sin recargar
                    const fila = document.querySelector(`button[onclick="toggleComentario('${id}', '${estadoActual}')"]`).closest('tr');
                    if (!fila) return;

                    // 1. Actualizar el span del estado
                    const estadoSpan = fila.querySelector('td:nth-child(5) span');
                    estadoSpan.textContent = nuevoEstado;
                    estadoSpan.className = 'px-3 py-1 rounded-lg text-xs font-bold ';
                    if (nuevoEstado === 'ACTIVO') {
                        estadoSpan.className += 'bg-green-500/20 text-green-400';
                    } else {
                        estadoSpan.className += 'bg-red-500/20 text-red-400';
                    }

                    // 2. Actualizar el botón de acción
                    const boton = fila.querySelector(`button[onclick="toggleComentario('${id}', '${estadoActual}')"]`);
                    const icono = boton.querySelector('i');
                    boton.setAttribute('onclick', `toggleComentario('${id}', '${nuevoEstado}')`);
                    boton.title = nuevoEstado === 'ACTIVO' ? 'Desactivar' : 'Activar';
                    icono.className = `fas ${nuevoEstado === 'ACTIVO' ? 'fa-eye-slash' : 'fa-eye'} text-sm`;
                    boton.className = 'w-10 h-10 rounded-xl bg-ink-900 flex items-center justify-center text-ink-400 border border-ink-700 transition-all ';
                    if (nuevoEstado === 'ACTIVO') {
                        boton.className += 'hover:text-yellow-400 hover:border-yellow-400/30';
                    } else {
                        boton.className += 'hover:text-green-400 hover:border-green-400/30';
                    }
                } else {
                    showToast(data.message || 'Error al cambiar el estado.', 'error');
                }
            });
    };

    window.eliminarComentario = function (id) {
        if (!confirm('¿Estás seguro de que deseas ELIMINAR este comentario permanentemente?')) return;
        
        fetch(`admin?accion=eliminarComentario&id=${id}`)
            .then(response => response.json())
            .then(data => {
                if (data.status === 'ok') {
                    showToast(data.message || 'Comentario eliminado con éxito.', 'ok');
                    // En lugar de recargar, eliminamos la fila de la tabla con una animación.
                    const filaParaEliminar = document.querySelector(`button[onclick="eliminarComentario('${id}')"]`).closest('tr');
                    if (filaParaEliminar) {
                        filaParaEliminar.style.transition = 'opacity 0.5s, transform 0.5s';
                        filaParaEliminar.style.opacity = '0';
                        filaParaEliminar.style.transform = 'translateX(20px)';
                        setTimeout(() => filaParaEliminar.remove(), 500);
                    }
                } else {
                    showToast(data.message || 'Error al eliminar el comentario.', 'error');
                }
            });
    };

    function showToast(message, type = 'ok') {
        const container = document.getElementById('toast-container');
        if (!container) return;
        const isOk = type === 'ok';
        const toast = document.createElement('div');
        toast.className = `flex items-center gap-4 p-5 rounded-[1.5rem] shadow-2xl border toast-anim z-50 
            ${isOk ? 'bg-volt text-ink-950 border-volt/40' : 'bg-red-500 text-white border-red-400 shadow-red-900/20'}`;
        
        toast.innerHTML = `
            <div class="w-10 h-10 rounded-full ${isOk ? 'bg-black/10' : 'bg-white/20'} flex items-center justify-center">
                <i class="fas ${isOk ? 'fa-check' : 'fa-triangle-exclamation'}"></i>
            </div>
            <div>
                <p class="font-display font-900 text-xs tracking-[0.2em] uppercase">${isOk ? '¡Éxito!' : '¡Error!'}</p>
                <p class="text-[11px] font-bold opacity-90 leading-tight">${message}</p>
            </div>`;

        container.appendChild(toast);
        setTimeout(() => toast.remove(), 5000);
    }
});
