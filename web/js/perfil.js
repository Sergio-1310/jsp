document.addEventListener('DOMContentLoaded', () => {
    // Usamos delegación de eventos para los botones de eliminar dirección
    document.body.addEventListener('click', (event) => {
        if (event.target && event.target.classList.contains('delete-direction-btn')) {
            if (!confirm('¿Estás seguro de que quieres eliminar esta dirección?')) {
                event.preventDefault(); // Evita el envío del formulario si el usuario cancela
            }
        }
    });
});
