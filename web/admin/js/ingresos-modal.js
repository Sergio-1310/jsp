(function() {
    const modal = document.getElementById('modal-ingreso');
    const adminBaseUrl = window.ADMIN_URL || '/admin';
    const buildAdminUrl = (accion, params = {}) => {
        const url = new URL(adminBaseUrl, window.location.origin);
        if (accion) url.searchParams.set('accion', accion);
        Object.entries(params).forEach(([key, value]) => {
            if (value !== undefined && value !== null) {
                url.searchParams.set(key, String(value));
            }
        });
        return url.toString();
    };
    const modalDetalle = document.getElementById('modal-detalle-ingreso');
    const modalProveedor = document.getElementById('modal-seleccionar-proveedor');
    const modalProducto = document.getElementById('modal-seleccionar-producto');
    const form = document.getElementById('form-ingreso');
    const contenedorFilas = document.getElementById('contenedor-filas');
    const btnAddFila = document.getElementById('btn-add-fila');
    const btnAbrirPickerProveedor = document.getElementById('btn-abrir-picker-proveedor');
    const inputBusquedaProveedorPicker = document.getElementById('input-busqueda-proveedor-picker');
    const listaProveedoresPicker = document.getElementById('lista-proveedores-picker');
    const countProveedoresPicker = document.getElementById('count-proveedores-picker');
    const inputBuscarProveedor = document.getElementById('input-buscar-proveedor');
    const suggestionsProveedor = document.getElementById('suggestions-proveedor');
    const formProveedorIngreso = document.getElementById('form-proveedor-ingreso');
    const inputBusquedaProductoPicker = document.getElementById('input-busqueda-producto-picker');
    const listaProductosPicker = document.getElementById('lista-productos-picker');
    const accordionTriggers = document.querySelectorAll('.accordion-trigger');
    let guardadoExitoso = false;
    let cachedData = {}; // Variable para almacenar los datos del modal
    let filaProductoActivo = null;

    // Esta función será llamada desde ingresos.jsp cuando los datos estén listos
    window.initializeModal = function(data) {
        cachedData = data;
        document.getElementById('btn-abrir-modal')?.addEventListener('click', prepararModal);
        btnAbrirPickerProveedor?.addEventListener('click', abrirModalProveedorIngreso);
        form?.querySelector('select[name="id_proveedor"]')?.addEventListener('focus', abrirModalProveedorIngreso);
        inputBusquedaProveedorPicker?.addEventListener('input', (e) => renderListaProveedoresPicker(e.target.value));
        inputBuscarProveedor?.addEventListener('input', () => filtrarProveedorDesdeInput());
        inputBuscarProveedor?.addEventListener('focus', () => filtrarProveedorDesdeInput());
        inputBusquedaProductoPicker?.addEventListener('input', (e) => renderListaProductosPicker(e.target.value));
        formProveedorIngreso?.addEventListener('submit', crearProveedorDesdeIngreso);
        accordionTriggers.forEach(trigger => {
            trigger.addEventListener('click', () => toggleAccordion(trigger));
        });
        window.addEventListener('scroll', actualizarPosicionPanelProveedor, true);
        window.addEventListener('resize', actualizarPosicionPanelProveedor);
        abrirSeccion('panel-proveedores');
        renderListaProveedoresPicker();
    };

    function prepararModal() {
        form.reset();
        guardadoExitoso = false;

        // Establecer modo creación
        const inputModo = document.getElementById('form-modo');
        if (inputModo) inputModo.value = 'new';
        
        const inputIdIngreso = document.getElementById('form-id-ingreso');
        if (inputIdIngreso) inputIdIngreso.value = '';

        // Restaurar título del modal
        const titleEl = modal.querySelector('h2');
        if (titleEl) {
            titleEl.innerHTML = 'Registrar <span class="text-volt">Ingreso de Stock</span>';
        }

        // Restaurar texto del botón
        const buttonSpan = document.getElementById('modal-button-text');
        if (buttonSpan) {
            buttonSpan.textContent = 'PROCESAR COMPRA E INCREMENTAR STOCK';
        }

        // Cargar ID de Ingreso
        const inputId = document.getElementById('input-id-ingreso');
        if (inputId) {
            inputId.value = cachedData.proximoIdIngreso || '';
        }

        // Cargar Proveedores
        const provSelect = form.querySelector('select[name="id_proveedor"]');
        if (provSelect) {
            provSelect.innerHTML = '<option value="" disabled selected>Seleccione un proveedor...</option>'
                + (cachedData.proveedores || []).map(p => `<option value="${p.id}">${p.nombre}</option>`).join('');
            provSelect.disabled = false;
        }
        renderListaProveedoresPicker();

        // Limpiar filas dinámicas y agregar la primera por defecto
        if (contenedorFilas) {
            contenedorFilas.innerHTML = '';
            agregarFila();
        }

        modal.classList.remove('hidden');
    }

    // Configurar evento para añadir fila
    btnAddFila?.addEventListener('click', () => agregarFila());

    function posicionarSugerencias(suggestionsList, inputProducto) {
        if (!suggestionsList || !inputProducto) return;
        const rect = inputProducto.getBoundingClientRect();
        suggestionsList.style.top = `${rect.bottom + 4}px`;
        suggestionsList.style.left = `${rect.left}px`;
        suggestionsList.style.width = `${rect.width}px`;
    }

    function agregarFila(datosFila = null) {
        if (!contenedorFilas) return null;

        const row = document.createElement('div');
        row.className = 'fila-producto grid grid-cols-12 gap-4 items-center bg-ink-900/30 p-4 rounded-2xl border border-ink-700/50 transition-all hover:border-ink-600/70';

        // Generar las opciones de productos
        const opcionesProductos = (cachedData.productos || []).map(p => 
            `<option value="${p.id}">${p.nombre} (Stock: ${p.stock})</option>`
        ).join('');

        row.innerHTML = `
            <div class="col-span-12 md:col-span-6 space-y-1">
                <label class="text-[9px] font-bold text-ink-500 uppercase tracking-wider md:hidden">Producto</label>
                <div class="flex items-center gap-2">
                    <div class="relative flex-1">
                        <input type="text" name="producto_buscar[]" required placeholder="Seleccione un producto" class="w-full bg-ink-900 border border-ink-700 rounded-xl py-3 px-4 text-ink-100 focus:border-volt/50 outline-none">
                        <div class="suggestions-list hidden fixed z-[120] max-h-64 overflow-y-auto bg-ink-900 border border-ink-700 rounded-xl shadow-2xl overflow-hidden"></div>
                    </div>
                    <button type="button" class="btn-abrir-picker-producto w-10 h-10 rounded-xl bg-volt text-ink-950 hover:bg-volt-dark transition-all flex items-center justify-center font-display font-black text-lg" title="Elegir producto">+</button>
                    <select name="id_producto[]" required class="hidden"></select>
                </div>
            </div>
            <div class="col-span-6 md:col-span-2 space-y-1">
                <label class="text-[9px] font-bold text-ink-500 uppercase tracking-wider md:hidden">Cantidad</label>
                <input type="number" name="cantidad[]" required min="1" class="w-full bg-ink-900 border border-ink-700 rounded-xl py-3 px-4 text-ink-100 focus:border-volt/50 outline-none" placeholder="Cant.">
            </div>
            <div class="col-span-6 md:col-span-3 space-y-1">
                <label class="text-[9px] font-bold text-ink-500 uppercase tracking-wider md:hidden">Costo Lote (S/)</label>
                <input type="number" name="costo_lote[]" required step="0.01" min="0" class="w-full bg-ink-900 border border-ink-700 rounded-xl py-3 px-4 text-ink-100 focus:border-volt/50 outline-none" placeholder="Costo Lote">
            </div>
            <div class="col-span-12 md:col-span-1 flex justify-end md:justify-center">
                <button type="button" class="btn-eliminar-fila w-10 h-10 rounded-xl bg-red-500/10 text-red-400 hover:bg-red-500 hover:text-white transition-all flex items-center justify-center" title="Eliminar fila">
                    <i class="fas fa-trash-can"></i>
                </button>
            </div>
        `;

        const inputProducto = row.querySelector('input[name="producto_buscar[]"]');
        const selectProducto = row.querySelector('select[name="id_producto[]"]');
        const suggestionsList = row.querySelector('.suggestions-list');
        const btnAbrirPickerProducto = row.querySelector('.btn-abrir-picker-producto');

        selectProducto.innerHTML = '<option value="" disabled selected>Seleccione un producto...</option>'
            + (cachedData.productos || []).map(p => `<option value="${p.id}">${p.nombre} (Stock: ${p.stock})</option>`).join('');

        if (datosFila) {
            const productoSeleccionado = (cachedData.productos || []).find(p => p.id === datosFila.id_producto);
            if (productoSeleccionado) {
                inputProducto.value = productoSeleccionado.nombre;
                selectProducto.value = productoSeleccionado.id;
            }
            row.querySelector('input[name="cantidad[]"]').value = datosFila.cantidad;
            row.querySelector('input[name="costo_lote[]"]').value = datosFila.total.toFixed(2);
        }

        inputProducto?.addEventListener('input', () => {
            const query = inputProducto.value.toLowerCase().trim();
            const productosFiltrados = (cachedData.productos || []).filter(p => `${p.nombre || ''} ${p.descripcion || ''}`.toLowerCase().includes(query));

            if (!query) {
                suggestionsList.classList.add('hidden');
                suggestionsList.innerHTML = '';
                return;
            }

            posicionarSugerencias(suggestionsList, inputProducto);

            if (productosFiltrados.length === 0) {
                suggestionsList.innerHTML = '<div class="px-3 py-2 text-sm text-ink-500">No se encontraron productos.</div>';
                suggestionsList.classList.remove('hidden');
                return;
            }

            suggestionsList.innerHTML = productosFiltrados.map(p => `
                <button type="button" class="w-full text-left px-3 py-2 text-sm hover:bg-ink-800 text-ink-200" data-product-id="${p.id}" data-product-name="${p.nombre}">
                    <span class="font-semibold">${p.nombre}</span>
                    <span class="block text-[11px] text-ink-500">Stock: ${p.stock}</span>
                </button>
            `).join('');
            suggestionsList.classList.remove('hidden');

            suggestionsList.querySelectorAll('button[data-product-id]').forEach(boton => {
                boton.addEventListener('click', () => seleccionarProductoDesdeInput(boton.getAttribute('data-product-id'), boton.getAttribute('data-product-name'), row));
            });
        });

        inputProducto?.addEventListener('focus', () => {
            const query = inputProducto.value.toLowerCase().trim();
            if (query) {
                inputProducto.dispatchEvent(new Event('input'));
            }
        });

        btnAbrirPickerProducto?.addEventListener('click', () => abrirModalProductoIngreso(row));

        // Asociar evento de eliminación a la fila recién creada
        row.querySelector('.btn-eliminar-fila')?.addEventListener('click', function() {
            if (contenedorFilas.children.length <= 1) {
                showToast('Debe haber al menos un producto en el ingreso.', 'error');
                return;
            }
            row.remove();
        });

        contenedorFilas.appendChild(row);
        return row;
    }

    window.cerrarModalIngreso = function() {
        modal?.classList.add('hidden');
        if (guardadoExitoso) {
            window.location.reload();
        }
    };

    function actualizarPosicionPanelProveedor() {
        if (!modalProveedor || modalProveedor.classList.contains('hidden')) return;
        modalProveedor.style.display = 'flex';
    }

    window.abrirModalProveedorIngreso = function() {
        renderListaProveedoresPicker();
        if (modalProveedor) {
            modalProveedor.classList.remove('hidden');
            actualizarPosicionPanelProveedor();
        }
    };

    window.cerrarModalProveedorIngreso = function() {
        modalProveedor?.classList.add('hidden');
        modalProveedor?.removeAttribute('style');
    };

    function posicionarSugerenciasProveedor() {
        if (!suggestionsProveedor || !inputBuscarProveedor) return;
        const rect = inputBuscarProveedor.getBoundingClientRect();
        suggestionsProveedor.style.top = `${rect.bottom + 4}px`;
        suggestionsProveedor.style.left = `${rect.left}px`;
        suggestionsProveedor.style.width = `${rect.width}px`;
    }

    function filtrarProveedorDesdeInput() {
        const query = (inputBuscarProveedor?.value || '').toLowerCase().trim();
        const proveedores = (cachedData.proveedores || []).filter(p => {
            const hayTexto = `${p.nombre || ''} ${p.contacto || ''} ${p.email || ''} ${p.telefono || ''}`.toLowerCase();
            return hayTexto.includes(query);
        });

        if (!suggestionsProveedor || !inputBuscarProveedor) return;

        posicionarSugerenciasProveedor();

        if (!query) {
            suggestionsProveedor.classList.add('hidden');
            suggestionsProveedor.innerHTML = '';
            return;
        }

        if (proveedores.length === 0) {
            suggestionsProveedor.innerHTML = '<div class="px-3 py-2 text-sm text-ink-500">No se encontraron proveedores.</div>';
            suggestionsProveedor.classList.remove('hidden');
            return;
        }

        suggestionsProveedor.innerHTML = proveedores.map(p => `
            <button type="button" class="w-full text-left px-3 py-2 text-sm hover:bg-ink-800 text-ink-200" data-proveedor-id="${p.id}" data-proveedor-name="${p.nombre}">
                <span class="font-semibold">${p.nombre}</span>
                <span class="block text-[11px] text-ink-500">${p.contacto || 'Sin contacto'}</span>
            </button>
        `).join('');
        suggestionsProveedor.classList.remove('hidden');

        suggestionsProveedor.querySelectorAll('button[data-proveedor-id]').forEach(boton => {
            boton.addEventListener('click', () => seleccionarProveedorDesdeInput(boton.getAttribute('data-proveedor-id'), boton.getAttribute('data-proveedor-name')));
        });
    }

    function seleccionarProveedorDesdeInput(idProveedor, nombreProveedor) {
        const provSelect = form.querySelector('select[name="id_proveedor"]');
        if (provSelect) provSelect.value = idProveedor || '';
        if (inputBuscarProveedor) inputBuscarProveedor.value = nombreProveedor || '';
        if (suggestionsProveedor) {
            suggestionsProveedor.innerHTML = '';
            suggestionsProveedor.classList.add('hidden');
        }
    }

    function renderListaProveedoresPicker(filtro = '') {
        const query = (filtro || '').toLowerCase().trim();
        const proveedores = (cachedData.proveedores || []).filter(p => {
            const hayTexto = `${p.nombre || ''} ${p.contacto || ''} ${p.email || ''} ${p.telefono || ''}`.toLowerCase();
            return hayTexto.includes(query);
        });

        if (countProveedoresPicker) {
            countProveedoresPicker.textContent = `${proveedores.length} proveedor${proveedores.length === 1 ? '' : 'es'}`;
        }

        if (!listaProveedoresPicker) return;

        if (proveedores.length === 0) {
            listaProveedoresPicker.innerHTML = `
                <div class="border border-dashed border-ink-700 rounded-2xl p-6 text-center text-sm text-ink-500">
                    No se encontraron proveedores con esa búsqueda.
                </div>`;
            return;
        }

        listaProveedoresPicker.innerHTML = proveedores.map(p => `
            <button type="button" class="w-full text-left border border-ink-700 rounded-xl p-3 bg-ink-900/40 hover:border-volt/40 hover:bg-ink-800 transition-all" data-proveedor-id="${p.id}">
                <div class="font-semibold text-ink-100">${p.nombre}</div>
                <div class="text-xs text-ink-500 mt-1">${p.contacto || 'Sin contacto'}</div>
            </button>
        `).join('');

        listaProveedoresPicker.querySelectorAll('button[data-proveedor-id]').forEach(boton => {
            boton.addEventListener('click', () => seleccionarProveedorDesdePicker(boton.getAttribute('data-proveedor-id')));
        });
    }

    function seleccionarProveedorDesdePicker(idProveedor) {
        const provSelect = form.querySelector('select[name="id_proveedor"]');
        if (provSelect) {
            provSelect.value = idProveedor;
        }
        showToast('Proveedor seleccionado.', 'ok');
        cerrarModalProveedorIngreso();
    }

    function abrirModalProductoIngreso(row) {
        filaProductoActivo = row;
        if (modalProducto) {
            inputBusquedaProductoPicker.value = '';
            modalProducto.classList.remove('hidden');
            renderListaProductosPicker();
        }
    }

    function cerrarModalProductoIngreso() {
        modalProducto?.classList.add('hidden');
        filaProductoActivo = null;
    }

    function renderListaProductosPicker(filtro = '') {
        const query = (filtro || '').toLowerCase().trim();
        const productos = (cachedData.productos || []).filter(p => {
            const hayTexto = `${p.nombre || ''} ${p.descripcion || ''}`.toLowerCase();
            return hayTexto.includes(query);
        });

        if (!listaProductosPicker) return;

        if (productos.length === 0) {
            listaProductosPicker.innerHTML = `
                <div class="border border-dashed border-ink-700 rounded-2xl p-6 text-center text-sm text-ink-500">
                    No se encontraron productos con esa búsqueda.
                </div>`;
            return;
        }

        listaProductosPicker.innerHTML = productos.map(p => `
            <button type="button" class="w-full text-left border border-ink-700 rounded-xl p-3 bg-ink-900/40 hover:border-volt/40 hover:bg-ink-800 transition-all" data-product-id="${p.id}" data-product-name="${p.nombre}">
                <div class="flex items-center justify-between gap-3">
                    <div>
                        <div class="font-semibold text-ink-100">${p.nombre}</div>
                        <div class="text-xs text-ink-500 mt-1">Stock: ${p.stock}</div>
                    </div>
                    <span class="text-[10px] uppercase tracking-[0.2em] text-volt">Seleccionar</span>
                </div>
            </button>
        `).join('');

        listaProductosPicker.querySelectorAll('button[data-product-id]').forEach(boton => {
            boton.addEventListener('click', () => seleccionarProductoDesdeModal(boton.getAttribute('data-product-id'), boton.getAttribute('data-product-name')));
        });
    }

    function seleccionarProductoDesdeInput(idProducto, nombreProducto, row) {
        const selectProducto = row?.querySelector('select[name="id_producto[]"]');
        const inputProducto = row?.querySelector('input[name="producto_buscar[]"]');
        const suggestionsList = row?.querySelector('.suggestions-list');

        if (selectProducto) selectProducto.value = idProducto || '';
        if (inputProducto) inputProducto.value = nombreProducto || '';
        if (suggestionsList) {
            suggestionsList.innerHTML = '';
            suggestionsList.classList.add('hidden');
        }
    }

    function seleccionarProductoDesdeModal(idProducto, nombreProducto) {
        if (!filaProductoActivo) return;
        seleccionarProductoDesdeInput(idProducto, nombreProducto, filaProductoActivo);
        cerrarModalProductoIngreso();
    }

    window.cerrarModalProductoIngreso = function() {
        modalProducto?.classList.add('hidden');
        filaProductoActivo = null;
    };

    function toggleAccordion(trigger) {
        const targetId = trigger.getAttribute('data-target');
        const target = document.getElementById(targetId);
        const icon = document.getElementById(`icon-${targetId.replace('panel-', '')}`);

        if (!target) return;

        const isOpen = !target.classList.contains('hidden');
        accordionTriggers.forEach(item => {
            const panel = document.getElementById(item.getAttribute('data-target'));
            const iconItem = document.getElementById(`icon-${item.getAttribute('data-target').replace('panel-', '')}`);
            if (panel) panel.classList.add('hidden');
            if (iconItem) iconItem.textContent = '▸';
        });

        if (isOpen) {
            target.classList.add('hidden');
            if (icon) icon.textContent = '▸';
        } else {
            target.classList.remove('hidden');
            if (icon) icon.textContent = '▾';
        }
    }

    function abrirSeccion(idPanel) {
        const target = document.getElementById(idPanel);
        const icon = document.getElementById(`icon-${idPanel.replace('panel-', '')}`);
        accordionTriggers.forEach(item => {
            const panel = document.getElementById(item.getAttribute('data-target'));
            const iconItem = document.getElementById(`icon-${item.getAttribute('data-target').replace('panel-', '')}`);
            if (panel) panel.classList.add('hidden');
            if (iconItem) iconItem.textContent = '▸';
        });
        if (target) target.classList.remove('hidden');
        if (icon) icon.textContent = '▾';
    }

    async function crearProveedorDesdeIngreso(e) {
        e.preventDefault();
        const submitButton = formProveedorIngreso.querySelector('button[type="submit"]');
        const originalText = submitButton.textContent;
        submitButton.disabled = true;
        submitButton.textContent = 'Creando...';

        try {
            const formData = new FormData(formProveedorIngreso);
            const response = await fetch(adminBaseUrl, { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                await recargarDatosModal();
                formProveedorIngreso.reset();
                renderListaProveedoresPicker();
                const provSelect = form.querySelector('select[name="id_proveedor"]');
                if (provSelect && cachedData.proveedores && cachedData.proveedores.length > 0) {
                    provSelect.value = cachedData.proveedores[cachedData.proveedores.length - 1].id;
                }
                showToast('Proveedor creado correctamente.', 'ok');
            } else {
                showToast(result.message || 'No se pudo crear el proveedor.', 'error');
            }
        } catch (error) {
            showToast('No se pudo crear el proveedor.', 'error');
        } finally {
            submitButton.disabled = false;
            submitButton.textContent = originalText;
        }
    }

    async function recargarDatosModal() {
        try {
            const response = await fetch(`${window.ADMIN_URL}?accion=datosParaModalIngreso`);
            if (!response.ok) throw new Error('No se pudo recargar');
            const data = await response.json();
            cachedData = data;
            const provSelect = form.querySelector('select[name="id_proveedor"]');
            if (provSelect) {
                const selectedValue = provSelect.value;
                provSelect.innerHTML = '<option value="" disabled>Seleccione un proveedor...</option>'
                    + (cachedData.proveedores || []).map(p => `<option value="${p.id}">${p.nombre}</option>`).join('');
                provSelect.value = selectedValue || '';
                provSelect.disabled = false;
            }
        } catch (error) {
            showToast('No se pudieron actualizar los proveedores.', 'error');
        }
    }

    // --- ACCIÓN OBSERVAR (DETALLE) ---
    window.observarIngreso = async function(id) {
        try {
            const response = await fetch(buildAdminUrl('verDetalleIngreso', { id }));
            const data = await response.json();

            // Rellenar cabecera
            const cabeceraEl = document.getElementById('detalle-cabecera');
            // Obtener el nombre del proveedor desde la tabla principal basándonos en el id del ingreso
            const filaTabla = document.querySelector(`tr[data-id="${id}"]`);
            const provNombre = filaTabla?.querySelector('td:nth-child(2) div:first-child')?.textContent || 'N/D';
            const fechaIngreso = filaTabla?.querySelector('td:nth-child(4)')?.textContent?.trim() || 'N/D';

            if (cabeceraEl) {
                cabeceraEl.innerHTML = `
                    <div><strong>ID:</strong> #${data.id_ingreso}</div>
                    <div><strong>Proveedor:</strong> ${provNombre}</div>
                    <div><strong>Fecha:</strong> ${fechaIngreso}</div>
                `;
            }

            // Rellenar tabla de productos
            const tbody = document.getElementById('detalle-tabla-body');
            if (tbody) {
                tbody.innerHTML = data.productos.map(p => `
                    <tr class="hover:bg-ink-900/20 transition-all">
                        <td class="p-4 font-bold text-ink-100">${p.nombre_producto} <span class="text-[10px] text-ink-500 font-mono block">#${p.id_producto}</span></td>
                        <td class="p-4 text-center font-bold text-ink-200">${p.cantidad} uds.</td>
                        <td class="p-4 text-right font-mono text-ink-300">S/ ${p.precio_compra.toFixed(2)}</td>
                        <td class="p-4 text-right font-mono font-bold text-volt">S/ ${p.total.toFixed(2)}</td>
                    </tr>
                `).join('');
            }

            modalDetalle?.classList.remove('hidden');
        } catch (error) {
            showToast('No se pudo cargar el detalle del ingreso.', 'error');
        }
    };

    window.cerrarModalDetalle = function() {
        modalDetalle?.classList.add('hidden');
    };

    // --- ACCIÓN EDITAR ---
    window.editarIngreso = async function(id) {
        form.reset();
        guardadoExitoso = false;

        try {
            const response = await fetch(buildAdminUrl('verDetalleIngreso', { id }));
            const data = await response.json();

            // Configurar campos ocultos del formulario
            const inputModo = document.getElementById('form-modo');
            if (inputModo) inputModo.value = 'edit';
            
            const inputIdIngreso = document.getElementById('form-id-ingreso');
            if (inputIdIngreso) inputIdIngreso.value = id;

            // Cambiar título del modal
            const titleEl = modal.querySelector('h2');
            if (titleEl) {
                titleEl.innerHTML = 'Editar <span class="text-volt">Ingreso de Stock</span>';
            }

            // Cambiar texto del botón
            const buttonSpan = document.getElementById('modal-button-text');
            if (buttonSpan) {
                buttonSpan.textContent = 'ACTUALIZAR COMPRA E INCREMENTAR STOCK';
            }

            // Mostrar el ID del ingreso en el input de solo lectura
            const inputId = document.getElementById('input-id-ingreso');
            if (inputId) {
                inputId.value = id;
            }

            // Seleccionar Proveedor y desactivar el cambio de proveedor si se desea mantener consistencia (o dejarlo activo)
            const provSelect = form.querySelector('select[name="id_proveedor"]');
            if (provSelect) {
                provSelect.innerHTML = (cachedData.proveedores || []).map(p => 
                    `<option value="${p.id}">${p.nombre}</option>`
                ).join('');
                provSelect.value = data.id_proveedor;
            }

            // Rellenar las filas de productos
            if (contenedorFilas) {
                contenedorFilas.innerHTML = '';
                if (data.productos && data.productos.length > 0) {
                    data.productos.forEach(p => {
                        agregarFila(p);
                    });
                } else {
                    agregarFila();
                }
            }

            modal.classList.remove('hidden');
        } catch (error) {
            showToast('No se pudieron cargar los datos del ingreso para editar.', 'error');
        }
    };

    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        
        const submitButton = form.querySelector('button[type="submit"]');
        const buttonSpan = submitButton.querySelector('span');
        const originalButtonText = buttonSpan.textContent;

        const selectProveedor = form.querySelector('select[name="id_proveedor"]');
        if (!selectProveedor.value) {
            showToast('Debe seleccionar un proveedor.', 'error');
            return;
        }

        const filas = contenedorFilas.querySelectorAll('.fila-producto');
        if (filas.length === 0) {
            showToast('Debe agregar al menos un producto para procesar la compra.', 'error');
            return;
        }

        // Validaciones previas de los campos dinámicos
        let valid = true;
        filas.forEach(f => {
            const selectProd = f.querySelector('select[name="id_producto[]"]');
            const inputCant = f.querySelector('input[name="cantidad[]"]');
            const inputCosto = f.querySelector('input[name="costo_lote[]"]');

            if (!selectProd.value || !inputCant.value || !inputCosto.value) {
                valid = false;
            }
        });

        if (!valid) {
            showToast('Por favor complete todos los campos de producto, cantidad y costo.', 'error');
            return;
        }

        const formData = new FormData(form);
        submitButton.disabled = true;
        buttonSpan.textContent = 'GUARDANDO CAMBIOS...';

        try {
            const response = await fetch(adminBaseUrl, { method: 'POST', body: formData });
            const result = await response.json();

            if (result.status === 'ok') {
                showToast(result.message, 'ok');
                guardadoExitoso = true;
                form.reset();
                setTimeout(() => {
                    cerrarModalIngreso();
                }, 1000);
            } else {
                showToast(result.message, 'error');
            }
        } catch (error) {
            showToast('Error de conexión. No se pudo procesar la solicitud.', 'error');
        } finally {
            submitButton.disabled = false;
            buttonSpan.textContent = originalButtonText;
        }
    });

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
        setTimeout(() => {
            toast.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(20px)';
            setTimeout(() => toast.remove(), 500);
        }, 5000);
    }
})();