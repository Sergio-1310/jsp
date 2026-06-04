tailwind.config = {
    darkMode: 'class',
    theme: {
        extend: {
            fontFamily: {
                display: ['Syne', 'sans-serif'],
                body: ['Mulish', 'sans-serif'],
            },
            colors: {
                ink: { 
                    950: 'var(--ink-950)', 
                    900: 'var(--ink-900)', 
                    800: 'var(--ink-800)', 
                    700: 'var(--ink-700)', 
                    600: 'var(--ink-600)', 
                    500: 'var(--ink-500)', 
                    400: 'var(--ink-400)', 
                    300: 'var(--ink-300)', 
                    200: 'var(--ink-200)', 
                    100: 'var(--ink-100)', 
                    50: 'var(--ink-50)' 
                },
                volt: { DEFAULT: '#20c960', dark: '#27f074', dim: 'rgba(200,255,0,0.12)', border: 'rgba(200,255,0,0.25)' },
            },
            animation: {
                'fade-up': 'fadeUp 0.3s ease forwards',
                'slide-in': 'slideIn 0.3s ease forwards',
            },
            keyframes: {
                fadeUp: { from: { opacity: '0', transform: 'translateY(10px)' }, to: { opacity: '1', transform: 'translateY(0)' } },
                slideIn: { from: { opacity: '0', transform: 'translateX(20px)' }, to: { opacity: '1', transform: 'translateX(0)' } },
            }
        }
    }
};