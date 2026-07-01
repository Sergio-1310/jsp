<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:if test="${empty p}"><c:redirect url="productos"/></c:if>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>${p.nombre} - TechStore</title>
    <%@ include file="logo.jsp" %>
    <!-- Estilos y Scripts Core -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="js/tailwind-config.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="min-h-screen bg-ink-950 text-ink-50 flex flex-col">
    <%@ include file="navbar.jsp" %>

    <main class="max-w-6xl mx-auto px-6 py-12">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-12 mb-20">
            <!-- Imagen del Producto -->
            <div class="bg-ink-800 border border-ink-600 rounded-3xl aspect-square flex items-center justify-center overflow-hidden font-display text-9xl text-ink-600">
                <c:choose>
                    <c:when test="${not empty p.imagen}"><img src="img/${p.imagen}" alt="${p.nombre}" class="w-full h-full object-cover"></c:when>
                    <c:otherwise>${fn:substring(p.nombre, 0, 1)}</c:otherwise>
                </c:choose>
            </div>

            <!-- Info del Producto -->
            <div class="flex flex-col justify-center">
                <span class="text-xs font-900 text-volt uppercase tracking-[0.2em] mb-2">${not empty p.categoria ? p.categoria.nombre : "Sin Categoría"}</span>
                <h1 class="font-display text-4xl font-800 text-ink-100 mb-4">${p.nombre}</h1>
                <p class="text-ink-300 leading-relaxed mb-6">${p.descripcion}</p>

                <c:if test="${not empty nombreProveedor}">
                <div class="flex items-center gap-3 p-4 bg-ink-800 border border-ink-600 rounded-2xl mb-8">
                    <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest shrink-0">Proveedor</span>
                    <span class="text-sm font-semibold text-ink-100">${nombreProveedor}</span>
                </div>
                </c:if>

                <div class="font-display text-5xl font-800 text-volt mb-8">S/ ${p.precio}</div>

                <div class="flex items-center gap-6 p-6 bg-ink-800 border border-ink-600 rounded-2xl">
                    <div class="flex flex-col">
                        <span class="text-[10px] text-ink-500 font-900 uppercase tracking-widest mb-2">Cantidad</span>
                        <select id="qty-selector" class="bg-ink-700 border border-ink-500 rounded-lg px-3 py-2 text-sm outline-none focus:border-volt">
                            <c:forEach var="v" begin="1" end="${p.stock < 10 ? p.stock : 10}">
                                <option value="${v}">${v}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="flex-1">
                        <p class="text-xs font-bold mb-3 ${p.stock < 10 ? 'text-yellow-400' : 'text-ink-400'}">
                            ${p.stock < 10 ? 'Solo ' += p.stock += ' unidades disponibles' : 'Más de 10 unidades disponibles'}
                        </p>
                        <button onclick="addToCart('${p.id}')" class="w-full bg-volt text-ink-950 py-3 rounded-xl font-display font-800 hover:bg-volt-dark transition-all">AÑADIR AL CARRITO</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Comentarios -->
        <div class="border-t border-ink-700 pt-12">
            <h2 class="font-display text-2xl font-800 mb-8 uppercase tracking-widest">Reseñas de clientes</h2>

            <%-- Sección para escribir una reseña NUEVA (solo si hay una compra sin reseñar) --%>
            <c:if test="${not empty idPedidoDetalleParaComentar}">
                <div class="mb-10">
                    <button id="btn-escribir-resena" class="w-full text-left bg-ink-800 border border-ink-600 rounded-2xl p-5 flex items-center gap-4 hover:border-volt/50 transition-all">
                        <div class="w-10 h-10 bg-volt/10 text-volt rounded-full flex items-center justify-center">
                            <i class="fas fa-pen-nib"></i>
                        </div>
                        <div>
                            <p class="font-bold text-ink-100">Escribe tu opinión</p>
                            <p class="text-xs text-ink-400">Comparte tu experiencia con este producto.</p>
                        </div>
                        <i id="resena-chevron" class="fas fa-chevron-down ml-auto text-ink-400 transition-transform"></i>
                    </button>
                    <div id="form-container-resena" class="hidden mt-[-1rem] bg-ink-800 border border-ink-600 rounded-b-2xl px-6 pb-6 pt-10">
                        <form id="form-resena" class="space-y-4">
                            <input type="hidden" name="accion" value="guardar">
                            <input type="hidden" name="idPedidoDetalle" value="${idPedidoDetalleParaComentar}">
                            <div>
                                <label for="asunto" class="text-xs text-ink-400">Asunto</label>
                                <input type="text" id="asunto" name="asunto" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-4 text-ink-100 focus:border-volt/50 outline-none">
                            </div>
                            <div>
                                <label for="descripcion" class="text-xs text-ink-400">Tu opinión</label>
                                <textarea id="descripcion" name="descripcion" rows="3" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-4 text-ink-100 focus:border-volt/50 outline-none"></textarea>
                            </div>
                            <div class="text-right pt-2">
                                <button type="submit" class="bg-volt text-ink-950 px-6 py-2 rounded-lg font-bold text-sm hover:bg-volt-dark transition-all">
                                    Publicar Reseña
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </c:if>

            <%-- Respaldo: editar una reseña puntual que no aparece en la lista pública (p.ej. oculta por moderación) --%>
            <c:if test="${not empty comentarioEditarOculto}">
                <div id="form-container-resena-oculta" class="mb-10 bg-ink-800 border border-volt/40 rounded-2xl p-6">
                    <p class="text-xs text-ink-400 mb-4">
                        <i class="fas fa-circle-info text-volt mr-1"></i>
                        Esta reseña aún no es visible públicamente, pero puedes editarla.
                    </p>
                    <form id="form-resena-oculta" class="space-y-4">
                        <input type="hidden" name="accion" value="guardar">
                        <input type="hidden" name="idComentario" value="${comentarioEditarOculto.id}">
                        <input type="hidden" name="idPedidoDetalle" value="${comentarioEditarOculto.idPedidoDetalle}">
                        <div>
                            <label class="text-xs text-ink-400">Asunto</label>
                            <input type="text" name="asunto" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-4 text-ink-100 focus:border-volt/50 outline-none" value="${comentarioEditarOculto.asunto}">
                        </div>
                        <div>
                            <label class="text-xs text-ink-400">Tu opinión</label>
                            <textarea name="descripcion" rows="3" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-4 text-ink-100 focus:border-volt/50 outline-none">${comentarioEditarOculto.descripcion}</textarea>
                        </div>
                        <div class="text-right pt-2">
                            <button type="submit" class="bg-volt text-ink-950 px-6 py-2 rounded-lg font-bold text-sm hover:bg-volt-dark transition-all">
                                Actualizar Reseña
                            </button>
                        </div>
                    </form>
                </div>
            </c:if>

            <div id="comments-container" class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <c:forEach var="c" items="${comentarios}" varStatus="status">
                <c:set var="esMia" value="${not empty usuario && usuario.id eq c.usuario.id}" />
                <div class="comment-item bg-ink-800/50 border border-ink-700 p-6 rounded-2xl ${status.index >= 6 ? 'hidden' : ''}" data-comment-id="${c.id}">
                    <!-- Vista normal de la reseña -->
                    <div class="comment-view">
                        <div class="flex justify-between items-start mb-2">
                            <div>
                                <p class="text-sm font-bold text-ink-100">${c.usuario.nombre} ${c.usuario.apellido}</p>
                                <p class="text-[10px] text-ink-500"><fmt:formatDate value="${c.fecha}" pattern="dd/MM/yyyy"/></p>
                            </div>
                            <c:if test="${esMia}">
                                <button type="button" class="btn-editar-comentario text-ink-400 hover:text-volt text-xs flex items-center gap-1 transition-colors" title="Editar mi reseña">
                                    <i class="fas fa-edit"></i> Editar
                                </button>
                            </c:if>
                        </div>
                        <p class="text-volt text-xs font-bold uppercase mb-2">${c.asunto}</p>
                        <p class="text-sm text-ink-300 italic">"${c.descripcion}"</p>
                    </div>

                    <!-- Formulario de edición inline: reemplaza la vista de ARRIBA mismo comentario -->
                    <c:if test="${esMia}">
                    <form class="form-editar-comentario hidden space-y-3">
                        <input type="hidden" name="accion" value="guardar">
                        <input type="hidden" name="idComentario" value="${c.id}">
                        <input type="hidden" name="idPedidoDetalle" value="${c.idPedidoDetalle}">
                        <div>
                            <label class="text-xs text-ink-400">Asunto</label>
                            <input type="text" name="asunto" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-3 text-sm text-ink-100 focus:border-volt/50 outline-none" value="${c.asunto}">
                        </div>
                        <div>
                            <label class="text-xs text-ink-400">Tu opinión</label>
                            <textarea name="descripcion" rows="3" required class="w-full mt-1 bg-ink-700 border border-ink-500 rounded-lg py-2 px-3 text-sm text-ink-100 focus:border-volt/50 outline-none">${c.descripcion}</textarea>
                        </div>
                        <div class="flex justify-end gap-2 pt-1">
                            <button type="button" class="btn-cancelar-edicion text-xs text-ink-400 hover:text-ink-100 px-4 py-2 transition-colors">Cancelar</button>
                            <button type="submit" class="bg-volt text-ink-950 px-4 py-2 rounded-lg font-bold text-xs hover:bg-volt-dark transition-all">Guardar Cambios</button>
                        </div>
                    </form>
                    </c:if>
                </div>
                </c:forEach>
            </div>

            <c:choose>
                <c:when test="${fn:length(comentarios) > 6}">
            <div class="mt-10 text-center">
                <button id="btn-load-more" onclick="showAllComments()" class="text-xs font-900 text-ink-400 border border-ink-600 px-8 py-3 rounded-full hover:text-ink-50 hover:border-volt transition-all">MOSTRAR MÁS COMENTARIOS</button>
            </div>
                </c:when>
                <c:when test="${empty comentarios}">
                <div class="text-center text-ink-500 italic py-10 border border-dashed border-ink-700 rounded-3xl">
                    <p>Aún no hay reseñas para este producto.</p>
                    <p class="text-xs mt-2">Puedes dejar una reseña desde la sección "Mis Pedidos" después de comprarlo.</p>
                </div>
                </c:when>
            </c:choose>
        </div>
    </main>

    <script>
        function showAllComments() {
            document.querySelectorAll('.comment-item.hidden').forEach(el => el.classList.remove('hidden'));
            document.getElementById('btn-load-more').style.display = 'none';
        }

        // Envío genérico de cualquier formulario de reseña (nuevo, inline o de respaldo)
        async function enviarFormularioResena(e, form) {
            e.preventDefault();
            const formData = new FormData(form);
            const params = new URLSearchParams();
            for (const [key, value] of formData.entries()) {
                params.append(key, value);
            }

            const submitButton = form.querySelector('button[type="submit"]');
            const textoOriginal = submitButton.textContent;
            submitButton.disabled = true;
            submitButton.textContent = 'Guardando...';

            try {
                const response = await fetch('resena', { method: 'POST', body: params });
                const result = await response.json();

                if (result.status === 'ok') {
                    window.location.reload();
                } else {
                    alert('Error: ' + result.message);
                    submitButton.disabled = false;
                    submitButton.textContent = textoOriginal;
                }
            } catch (error) {
                alert('Error de conexión.');
                submitButton.disabled = false;
                submitButton.textContent = textoOriginal;
            }
        }

        // Lógica para el formulario de reseña NUEVA (desplegable)
        const btnEscribirResena = document.getElementById('btn-escribir-resena');
        const formContainer = document.getElementById('form-container-resena');
        const formResena = document.getElementById('form-resena');
        const chevron = document.getElementById('resena-chevron');

        if (btnEscribirResena) {
            btnEscribirResena.addEventListener('click', () => {
                formContainer.classList.toggle('hidden');
                chevron.classList.toggle('rotate-180');
            });
        }
        if (formResena) {
            formResena.addEventListener('submit', (e) => enviarFormularioResena(e, formResena));
        }

        // Formulario de respaldo (reseña oculta/no visible públicamente)
        const formResenaOculta = document.getElementById('form-resena-oculta');
        if (formResenaOculta) {
            formResenaOculta.addEventListener('submit', (e) => enviarFormularioResena(e, formResenaOculta));
        }

        // Edición inline: cada reseña propia se edita en su misma tarjeta
        document.querySelectorAll('.comment-item').forEach(item => {
            const view = item.querySelector('.comment-view');
            const form = item.querySelector('.form-editar-comentario');
            const btnEditar = item.querySelector('.btn-editar-comentario');
            const btnCancelar = item.querySelector('.btn-cancelar-edicion');

            if (btnEditar && form && view) {
                btnEditar.addEventListener('click', () => {
                    view.classList.add('hidden');
                    form.classList.remove('hidden');
                });
            }
            if (btnCancelar && form && view) {
                btnCancelar.addEventListener('click', () => {
                    form.classList.add('hidden');
                    view.classList.remove('hidden');
                });
            }
            if (form) {
                form.addEventListener('submit', (e) => enviarFormularioResena(e, form));
            }
        });

        // Si venimos desde "Mis Reseñas" a editar una reseña concreta, la abrimos automáticamente
        document.addEventListener('DOMContentLoaded', () => {
            const urlParams = new URLSearchParams(window.location.search);
            const idComentario = urlParams.get('editarComentario');
            if (!idComentario) return;

            const item = document.querySelector('.comment-item[data-comment-id="' + idComentario + '"]');
            if (item) {
                const btn = item.querySelector('.btn-editar-comentario');
                if (btn) btn.click();
                item.scrollIntoView({ behavior: 'smooth', block: 'center' });
            } else {
                const oculta = document.getElementById('form-container-resena-oculta');
                if (oculta) oculta.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        });
    </script>
    <%@ include file="footer.jsp" %>
</body>
</html>