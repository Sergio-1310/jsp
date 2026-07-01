let currentSlide = 0;
const track = document.getElementById('carousel-track');
const totalSlides = track ? track.children.length : 0;
const dots = document.querySelectorAll('.carousel-dot');

function updateCarousel() {
    if (!track) return;
    track.style.transform = 'translateX(-' + (currentSlide * 100) + '%)';
    dots.forEach((dot, index) => {
        dot.classList.toggle('bg-volt', index === currentSlide);
        dot.classList.toggle('bg-ink-600', index !== currentSlide);
    });
}

function nextSlide() { currentSlide = (currentSlide + 1) % totalSlides; updateCarousel(); }
function prevSlide() { currentSlide = (currentSlide - 1 + totalSlides) % totalSlides; updateCarousel(); }
function goToSlide(index) { currentSlide = index; updateCarousel(); }

if (totalSlides > 0) {
    setInterval(nextSlide, 8000);
}

document.addEventListener('DOMContentLoaded', () => {
    const params = new URLSearchParams(window.location.search);
    const query = params.get('search');
    if(query) {
        const searchInput = document.getElementById('nav-search');
        if(searchInput) {
            searchInput.value = query;
            if(typeof performSearch === 'function') performSearch();
        }
    }
});