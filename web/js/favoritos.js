document.addEventListener("DOMContentLoaded", function () {
    cargarEstadoFavoritos();
    actualizarContadorFavoritos();
});

/* Pinta en volt (relleno) los corazones de los productos que ya son
 * favoritos del usuario. */

function cargarEstadoFavoritos() {
    const corazones = document.querySelectorAll(".btn-favorito");
    if (corazones.length === 0) return;

    fetch("favoritos?accion=ids")
        .then(res => res.json())
        .then(ids => {
            corazones.forEach(btn => {
                const idProducto = btn.dataset.id;
                if (ids.includes(idProducto)) {
                    marcarActivo(btn, true);
                }
            });
        })
        .catch(err => {
            // Usuario no logueado u otro error: dejamos los corazones vacíos
            console.log("No se pudo cargar favoritos:", err);
        });
}

function marcarActivo(btn, activo) {
    const svg = btn.querySelector("svg");
    if (!svg) return;
    if (activo) {
        svg.classList.remove("fill-none", "text-ink-50", "stroke-ink-50");
        svg.classList.add("fill-volt", "text-volt");
    } else {
        svg.classList.remove("fill-volt", "text-volt");
        svg.classList.add("fill-none", "text-ink-50");
    }
}

/**
 * Toggle del corazón. Llamado desde productos.jsp:
 * <button class="btn-favorito ..." data-id="${p.id}" onclick="toggleFavorito(this, event)">
 */
function toggleFavorito(btn, event) {
    if (event) event.stopPropagation(); // evita disparar el onclick de la card (ir al detalle)

    const idProducto = btn.dataset.id;

    fetch("favoritos?accion=toggle&id=" + encodeURIComponent(idProducto), {
        method: "POST"
    })
        .then(res => res.json())
        .then(data => {
            if (data.status === "error" && data.message === "login_requerido") {
                mostrarToast("Inicia sesión para guardar favoritos");
                setTimeout(() => window.location.href = "login.jsp", 1200);
                return;
            }

            marcarActivo(btn, data.favorito);
            animarCorazon(btn);
            mostrarToast(data.favorito ? "Agregado a favoritos" : "Eliminado de favoritos");
            actualizarContadorFavoritos();
        })
        .catch(err => console.error("Error al actualizar favorito:", err));
}


//Actualiza el badge del navbar 
function actualizarContadorFavoritos() {
    const badge = document.getElementById("fav-count-badge");
    if (!badge || !window.isLoggedIn) return;

    fetch("favoritos?accion=ids")
        .then(res => res.json())
        .then(ids => {
            badge.textContent = ids.length;
            badge.classList.toggle("hidden", ids.length === 0);
        })
        .catch(err => console.log("No se pudo actualizar contador de favoritos:", err));
}

function animarCorazon(btn) {
    btn.classList.add("scale-125");
    setTimeout(() => btn.classList.remove("scale-125"), 200);
}

//Quitar desde favoritos.jsp, con animación de salida de la card.

function quitarFavorito(idProducto, btn) {
    fetch("favoritos?accion=eliminar&id=" + encodeURIComponent(idProducto) + "&ajax=true", {
        method: "POST"
    })
        .then(res => res.text())
        .then(txt => {
            if (txt.trim() === "ok") {
                const card = btn.closest(".favorito-card");
                card.classList.add("opacity-0", "scale-95");
                card.style.transition = "opacity .25s ease, transform .25s ease";
                setTimeout(() => {
                    card.remove();
                    if (document.querySelectorAll(".favorito-card").length === 0) {
                        window.location.reload();
                    }
                }, 250);
            }
        })
        .catch(err => console.error("Error al quitar favorito:", err));
}

//Agregar al carrito directamente desde favoritos.jsp.
 
function agregarAlCarritoDesdeFavoritos(idProducto) {
    fetch("carrito?accion=agregar&id=" + encodeURIComponent(idProducto), {
        method: "POST"
    })
        .then(res => res.json())
        .then(data => {
            if (data.status === "ok") {
                mostrarToast("Agregado al carrito");
                if (typeof actualizarContadorCarrito === "function") {
                    actualizarContadorCarrito();
                }
            }
        })
        .catch(err => console.error("Error al agregar al carrito:", err));
}


function mostrarToast(mensaje) {
    let toast = document.getElementById("toast-favoritos");
    if (!toast) {
        toast = document.createElement("div");
        toast.id = "toast-favoritos";
        toast.className = "fixed bottom-6 left-1/2 -translate-x-1/2 bg-ink-800 border border-volt text-ink-50 " +
            "px-5 py-2.5 rounded-2xl text-sm opacity-0 pointer-events-none transition-all duration-300 z-[999]";
        document.body.appendChild(toast);
    }
    toast.textContent = mensaje;
    toast.classList.remove("opacity-0", "translate-y-3");
    toast.classList.add("opacity-100");
    clearTimeout(toast._timeout);
    toast._timeout = setTimeout(() => {
        toast.classList.remove("opacity-100");
        toast.classList.add("opacity-0");
    }, 1800);
}