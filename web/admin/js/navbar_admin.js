/**
 * Navbar Admin Logic
 * Maneja exclusivamente la interfaz del panel de administración.
 */

function updateThemeUI() {
    const isDark = document.documentElement.classList.contains('dark');
    const ball = document.getElementById('theme-ball');
    const labelDia = document.getElementById('label-dia');
    const labelNoche = document.getElementById('label-noche');
    
    if(ball) {
        ball.style.transform = isDark ? 'translateX(0)' : 'translateX(1rem)';
    }

    if(labelDia && labelNoche) {
        if(isDark) {
            labelNoche.classList.add('text-volt');
            labelNoche.classList.remove('text-ink-500');
            labelDia.classList.add('text-ink-500');
            labelDia.classList.remove('text-volt');
        } else {
            labelDia.classList.add('text-volt');
            labelDia.classList.remove('text-ink-500');
            labelNoche.classList.add('text-ink-500');
            labelNoche.classList.remove('text-volt');
        }
    }
}

function toggleTheme(e) {
    if(e) e.stopPropagation();
    const html = document.documentElement;
    if (html.classList.contains('dark')) {
        html.classList.remove('dark');
        localStorage.setItem('theme', 'light');
    } else {
        html.classList.add('dark');
        localStorage.setItem('theme', 'dark');
    }
    updateThemeUI();
}

function toggleUserDropdown(e) { 
    if(e) e.stopPropagation(); 
    const d = document.getElementById('user-dropdown'); 
    if(d) d.classList.toggle('hidden'); 
}

window.addEventListener('click', () => {
    const u = document.getElementById('user-dropdown');
    if (u && !u.classList.contains('hidden')) u.classList.add('hidden');
});

document.addEventListener('DOMContentLoaded', updateThemeUI);