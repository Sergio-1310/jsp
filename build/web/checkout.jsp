<%@page import="java.util.List"%>
<%@page import="modelo.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario user = (Usuario) session.getAttribute("usuario");
    if(user == null) { response.sendRedirect("login.jsp"); return; }
    
    CarritoDAO cDao = new CarritoDAO();
    DireccionDAO dDao = new DireccionDAO();
    MetodoPagoDAO mDao = new MetodoPagoDAO();
    
    List<CarritoItem> allItems = cDao.listar(user.getId());
    List<CarritoItem> selectedItems = new java.util.ArrayList<>();
    double total = 0;
    for(CarritoItem i : allItems) {
        if(i.isSeleccionado()) {
            selectedItems.add(i);
            total += i.getSubtotal();
        }
    }
    
    if(selectedItems.isEmpty()) { response.sendRedirect("carrito.jsp"); return; }
    
    List<Direccion> direcciones = dDao.listarPorUsuario(user.getId());
    List<MetodoPago> metodos = mDao.listar();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>TechStore - Finalizar Compra</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Mulish:wght@400;600&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { theme: { extend: { colors: { 
            ink: { 950:'#080810', 900:'#0f0f1a', 800:'#161625', 700:'#1e1e30', 600:'#28283e', 500:'#3a3a54', 400:'#5a5a7a', 300:'#8888aa', 100:'#d8d8ee' },
            volt: { DEFAULT:'#c8ff00', dark:'#a0cc00' }
        }, fontFamily: { display:['Syne'], body:['Mulish'] } } } }
    </script>
    <style>body { background: #080810; color: #d8d8ee; font-family: 'Mulish'; }</style>
</head>
<body class="bg-ink-950 text-ink-100 min-h-screen pb-20">
    <%@ include file="navbar.jsp" %>

    <div class="max-w-7xl mx-auto py-12 px-6">
        <h1 class="font-display text-4xl font-800 text-volt mb-10 uppercase tracking-tight">Finalizar Pedido</h1>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-12 items-start">
            <!-- SECCION IZQUIERDA: DATOS -->
            <div class="lg:col-span-2 space-y-10">
                
                <!-- 1. DIRECCIÓN -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">1</span>
                        Dirección de Envío
                    </h2>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <% for(Direccion d : direcciones) { %>
                        <label class="relative flex flex-col p-5 bg-ink-800 border border-ink-600 rounded-2xl cursor-pointer hover:border-volt/40 transition-all has-[:checked]:border-volt has-[:checked]:bg-volt/5">
                            <input type="radio" name="idDireccion" value="<%= d.getId() %>" class="absolute top-5 right-5 w-5 h-5 text-volt bg-ink-700 border-ink-600 focus:ring-volt" <%= d.isPrincipal() ? "checked" : "" %>>
                            <span class="font-bold text-white"><%= d.getCiudad() %></span>
                            <span class="text-sm text-ink-300 mt-1"><%= d.getDireccion() %></span>
                            <span class="text-xs text-ink-500 mt-3 italic"><%= d.getReferencia() %></span>
                        </label>
                        <% } %>
                        <button class="flex items-center justify-center p-5 border-2 border-dashed border-ink-600 rounded-2xl text-ink-400 hover:text-volt hover:border-volt/50 transition-all">
                            + Agregar nueva dirección
                        </button>
                    </div>
                </section>

                <!-- 2. PRODUCTOS -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">2</span>
                        Revisión de Productos
                    </h2>
                    <div class="bg-ink-800 border border-ink-600 rounded-3xl overflow-hidden divide-y divide-ink-700">
                        <% for(CarritoItem i : selectedItems) { %>
                        <div class="flex items-center gap-4 p-4">
                            <div class="w-12 h-12 bg-ink-700 rounded-lg flex items-center justify-center text-xl font-display text-ink-500"><%= i.getNombre().charAt(0) %></div>
                            <div class="flex-1">
                                <p class="text-sm font-bold text-white"><%= i.getNombre() %></p>
                                <p class="text-xs text-ink-400"><%= i.getCantidad() %> unidades x S/ <%= i.getPrecio() %></p>
                            </div>
                            <div class="text-right font-display font-700 text-volt">S/ <%= i.getSubtotal() %></div>
                        </div>
                        <% } %>
                    </div>
                </section>

                <!-- 3. METODO DE PAGO -->
                <section>
                    <h2 class="text-xl font-bold mb-5 flex items-center gap-3">
                        <span class="w-8 h-8 rounded-full bg-volt text-ink-950 flex items-center justify-center text-sm font-800">3</span>
                        Método de Pago
                    </h2>
                    <div class="grid grid-cols-2 md:grid-cols-3 gap-3">
                        <% for(MetodoPago m : metodos) { %>
                        <label class="flex items-center gap-3 p-4 bg-ink-800 border border-ink-600 rounded-xl cursor-pointer hover:border-volt/40 transition-all has-[:checked]:border-volt">
                            <input type="radio" name="idMetodoPago" value="<%= m.getId() %>" class="w-4 h-4 text-volt bg-ink-700 border-ink-600 focus:ring-volt" required>
                            <span class="text-sm font-semibold"><%= m.getNombre() %></span>
                        </label>
                        <% } %>
                    </div>
                </section>
            </div>

            <!-- RESUMEN (DERECHA) -->
            <div class="lg:col-span-1">
                <div class="bg-ink-800 border border-ink-600 rounded-3xl p-8 sticky top-24 shadow-2xl">
                    <h2 class="font-display text-lg font-800 text-white mb-6 uppercase border-b border-ink-700 pb-4">Resumen de compra</h2>
                    <div class="space-y-4 mb-8">
                        <div class="flex justify-between text-ink-400 text-sm">
                            <span>Subtotal</span>
                            <span>S/ <%= String.format("%.2f", total * 0.82) %></span>
                        </div>
                        <div class="flex justify-between text-ink-400 text-sm">
                            <span>IGV (18%)</span>
                            <span>S/ <%= String.format("%.2f", total * 0.18) %></span>
                        </div>
                        <div class="flex justify-between items-end border-t border-ink-700 pt-5">
                            <span class="text-white font-bold uppercase shrink-0">Total a pagar</span>
                            <span class="font-display text-3xl font-800 text-volt whitespace-nowrap ml-2">S/ <%= String.format("%.2f", total) %></span>
                        </div>
                    </div>

                    <form action="ControladorCarrito" method="POST" onsubmit="return validateForm()">
                        <input type="hidden" name="idDireccionFinal" id="idDireccionFinal">
                        <input type="hidden" name="idMetodoPagoFinal" id="idMetodoPagoFinal">
                        <button name="accion" value="finalizarCompra" class="w-full py-4 bg-volt text-ink-950 rounded-2xl font-display font-800 text-lg hover:bg-volt-dark transition-all transform hover:scale-[1.02]">
                            CONFIRMAR Y PAGAR
                        </button>
                    </form>
                    <div class="mt-6 flex items-center justify-center gap-2 text-[10px] text-ink-500 uppercase tracking-widest">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/></svg>
                        Pago 100% Seguro
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        function validateForm() {
            const dir = document.querySelector('input[name="idDireccion"]:checked');
            const pay = document.querySelector('input[name="idMetodoPago"]:checked');
            
            if(!dir) { alert("Por favor, selecciona una dirección"); return false; }
            if(!pay) { alert("Por favor, selecciona un método de pago"); return false; }
            
            document.getElementById('idDireccionFinal').value = dir.value;
            document.getElementById('idMetodoPagoFinal').value = pay.value;
            return true;
        }
    </script>
</body>
</html>
