document.addEventListener('DOMContentLoaded', () => {
    if (document.body.dataset.authTab === 'register') {
        switchAuthTab('register');
    }
});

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
