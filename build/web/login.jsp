<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>TechStore - Iniciar Sesión</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;500;600;700;800&family=Mulish:wght@300;400;500;600&display=swap" rel="stylesheet">
        <script>
            tailwind.config = {
                theme: {
                    extend: {
                        fontFamily: {
                            display: ['Syne', 'sans-serif'],
                            body: ['Mulish', 'sans-serif'],
                        },
                        colors: {
                            ink: { 950: '#080810', 900: '#0f0f1a', 800: '#161625', 700: '#1e1e30', 600: '#28283e', 500: '#3a3a54', 400: '#5a5a7a', 300: '#8888aa', 200: '#b0b0cc', 100: '#d8d8ee', 50: '#f0f0f8' },
                            volt: { DEFAULT: '#c8ff00', dark: '#a0cc00', dim: 'rgba(200,255,0,0.12)', border: 'rgba(200,255,0,0.25)' },
                        }
                    }
                }
            }
        </script>
        <style>
            body { font-family: 'Mulish', sans-serif; background: #080810; color: #d8d8ee; }
            ::-webkit-scrollbar { width: 4px; }
            ::-webkit-scrollbar-track { background: #0f0f1a; }
            ::-webkit-scrollbar-thumb { background: #3a3a54; border-radius: 2px; }
            input, select, textarea { outline: none; }
            input:focus, select:focus, textarea:focus { border-color: rgba(200,255,0,0.4) !important; }
            select option { background: #1e1e30; }
        </style>
    </head>
    <body class="min-h-screen flex items-center justify-center px-4 bg-ink-950">
        <div class="w-full max-w-md bg-ink-800 border border-ink-600 rounded-2xl p-8">
            <h1 class="font-display text-3xl font-800 text-volt tracking-widest text-center mb-1">TECHSTORE</h1>
            <p class="text-center text-ink-300 text-sm mb-6">S.A.C. — Productos Electrónicos</p>

            <div class="flex bg-ink-700 rounded-xl p-1 mb-6">
                <button id="auth-tab-login" class="flex-1 py-2 rounded-lg text-sm font-medium transition-all bg-ink-800 text-ink-50 border border-ink-500" onclick="switchAuthTab('login')">Iniciar sesión</button>
                <button id="auth-tab-register" class="flex-1 py-2 rounded-lg text-sm font-medium transition-all text-ink-300" onclick="switchAuthTab('register')">Registrarse</button>
            </div>

            <!-- LOGIN TAB -->
            <div id="tab-login">
                <form action="Validar" method="POST">
                    <div class="mb-4">
                        <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Correo electrónico</label>
                        <input type="email" name="txtemail" placeholder="tu@correo.com" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-4 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                    </div>
                    <div class="mb-5">
                        <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Contraseña</label>
                        <input type="password" name="txtpass" placeholder="••••••••" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-4 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                    </div>
                    <button type="submit" name="accion" value="Ingresar" class="w-full bg-volt text-ink-950 font-display font-700 tracking-wide py-2.5 rounded-lg hover:bg-volt-dark transition-colors uppercase">Entrar</button>
                </form>
                <p class="text-center text-ink-400 text-xs mt-4">Demo admin: <span class="text-ink-200 font-medium">admin@techstore.com</span> / <span class="text-ink-200 font-medium">admin123</span></p>
            </div>

            <!-- REGISTER TAB -->
            <div id="tab-register" class="hidden">
                <form action="Validar" method="POST">
                    <div class="grid grid-cols-2 gap-3 mb-4">
                        <div>
                            <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Nombre</label>
                            <input name="regNombre" type="text" placeholder="Juan" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-3 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Apellido</label>
                            <input name="regApellido" type="text" placeholder="Pérez" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-3 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                        </div>
                    </div>
                    <div class="grid grid-cols-2 gap-3 mb-4">
                        <div>
                            <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">DNI</label>
                            <input name="regDni" type="text" maxlength="8" minlength="8" pattern="\d{8}" placeholder="12345678" required oninvalid="this.setCustomValidity('El DNI debe tener exactamente 8 dígitos numéricos')" oninput="this.setCustomValidity('')" class="w-full bg-ink-700 border border-ink-500 rounded-lg px-3 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Teléfono</label>
                            <input name="regTelefono" type="text" maxlength="9" minlength="9" pattern="9\d{8}" placeholder="987654321" required oninvalid="this.setCustomValidity('Ingrese un celular peruano válido (9 dígitos, comienza con 9)')" oninput="this.setCustomValidity('')" class="w-full bg-ink-700 border border-ink-500 rounded-lg px-3 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                        </div>
                    </div>
                    <div class="mb-4">
                        <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Correo electrónico</label>
                        <input name="regEmail" type="email" placeholder="tu@correo.com" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-4 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                    </div>
                    <div class="mb-5">
                        <label class="block text-xs font-semibold text-ink-300 uppercase tracking-wider mb-2">Contraseña</label>
                        <input name="regPass" type="password" placeholder="Mínimo 6 caracteres" required class="w-full bg-ink-700 border border-ink-500 rounded-lg px-4 py-2.5 text-ink-50 text-sm placeholder-ink-400">
                    </div>
                    <button type="submit" name="accion" value="Registrar" class="w-full bg-volt text-ink-950 font-display font-700 tracking-wide py-2.5 rounded-lg hover:bg-volt-dark transition-colors uppercase">Crear cuenta</button>
                </form>
            </div>

            <div class="text-center mt-8 text-ink-500 text-xs border-t border-ink-600 pt-4">
                © 2026 TechStore S.A.C. — Todos los derechos reservados.
            </div>
        </div>

        <script>
            function switchAuthTab(tab) {
                document.getElementById('tab-login').classList.toggle('hidden', tab !== 'login');
                document.getElementById('tab-register').classList.toggle('hidden', tab !== 'register');
                
                const loginBtn = document.getElementById('auth-tab-login');
                const regBtn = document.getElementById('auth-tab-register');
                
                if (tab === 'login') {
                    loginBtn.className = "flex-1 py-2 rounded-lg text-sm font-medium transition-all bg-ink-800 text-ink-50 border border-ink-500";
                    regBtn.className = "flex-1 py-2 rounded-lg text-sm font-medium transition-all text-ink-300";
                } else {
                    regBtn.className = "flex-1 py-2 rounded-lg text-sm font-medium transition-all bg-ink-800 text-ink-50 border border-ink-500";
                    loginBtn.className = "flex-1 py-2 rounded-lg text-sm font-medium transition-all text-ink-300";
                }
            }
        </script>
    </body>
</html>
