document.addEventListener('DOMContentLoaded', function() {
    // 1. Select the form (Works for either #registrationForm or #loginForm)
    const authForm = document.getElementById('registrationForm') || document.getElementById('loginForm');
    const submitBtn = document.getElementById('submitBtn');
    const btnText = document.getElementById('btnText');
    const btnSpinner = document.getElementById('btnSpinner');

    if (authForm) {
        // --- FUNCTION: Check if form is valid ---
        const toggleButtonState = () => {
            const password = document.getElementById('password') || document.getElementById('loginPassword');
            const confirm = document.getElementById('confirmPassword');
            
            // Basic HTML5 validation (required, email format, etc.)
            let isValid = authForm.checkValidity();

            // If we are on the registration page (confirm field exists), check if passwords match
            if (confirm && password) {
                const passwordsMatch = password.value === confirm.value;
                // Button is enabled ONLY if form is valid AND passwords match
                isValid = isValid && passwordsMatch;
            }

            submitBtn.disabled = !isValid;
        };

        // --- EVENT: Listen for typing/changes ---
        authForm.addEventListener('input', toggleButtonState);

        // --- EVENT: Handle Form Submission ---
        authForm.addEventListener('submit', function (e) {
            submitBtn.disabled = true;
            if (btnText) btnText.innerText = "Processing...";
            if (btnSpinner) btnSpinner.classList.remove('d-none');
        });
    }

    // --- EVENT: Password Visibility Toggle ---
    document.querySelectorAll('.toggle-password').forEach(button => {
        button.addEventListener('click', function () {
            const targetId = this.getAttribute('data-target');
            const input = document.getElementById(targetId);
            const icon = this.querySelector('i');

            if (input) {
                if (input.type === "password") {
                    input.type = "text";
                    icon.classList.replace('bi-eye', 'bi-eye-slash');
                } else {
                    input.type = "password";
                    icon.classList.replace('bi-eye-slash', 'bi-eye');
                }
            }
        });
    });
});




// 1. Handle Resend Timer
let timeLeft = 30;
const timerSpan = document.getElementById('timer');
const resendBtn = document.getElementById('resendBtn');

const countdown = setInterval(() => {
    timeLeft--;
    if (timeLeft <= 0) {
        clearInterval(countdown);
        timerSpan.textContent = "";
        resendBtn.disabled = false;
    } else {
        timerSpan.textContent = `(${timeLeft}s)`;
    }
}, 1000);

// 2. Simple enforcement for numeric input only
document.getElementById('otpInput').addEventListener('input', function(e) {
    this.value = this.value.replace(/[^0-9]/g, '');
});




// Add logic for vote button spinners
document.querySelectorAll('.voteForm').forEach(form => {
    form.addEventListener('submit', function() {
        const btn = this.querySelector('.vote-btn');
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm" role="status"></span> Voting...';
    });
});


function toggleDenyBox(id) {
    const box = document.getElementById('denyBox-' + id);
    if (box.style.display === "block") {
        box.style.display = "none";
    } else {
        box.style.display = "block";
    }
}
