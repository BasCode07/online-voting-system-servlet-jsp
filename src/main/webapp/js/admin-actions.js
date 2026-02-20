/**
 * Admin Action Handler
 * Manages the global confirmation modal for user management
 */

// We use a self-invoking function or wait for DOMContentLoaded 
// to ensure the elements exist before we touch them.
document.addEventListener('DOMContentLoaded', function () {
    let currentFormId = null;
    let confirmModalElement = document.getElementById('confirmModal');
    
    // Only initialize if the modal exists on the current page
    if (!confirmModalElement) return;

    const modal = new bootstrap.Modal(confirmModalElement);
    const confirmBtn = document.getElementById('confirmBtn');
    const title = document.getElementById('modalTitle');
    const body = document.getElementById('modalBodyText');

    // Attach to window so the inline 'onclick' in your JSP can see it
    window.confirmAction = function (action, userId, userName) {
        currentFormId = `form-${action}-${userId}`;

        // Reset button classes to default
        confirmBtn.className = 'btn rounded-pill px-4 ';

        // Set content and styling based on action
        switch (action) {
            case 'delete':
                title.innerText = "Delete User?";
                body.innerHTML = `Are you sure you want to delete <strong>${userName}</strong>? This action cannot be undone.`;
                confirmBtn.classList.add('btn-danger');
                break;
            case 'promote':
                title.innerText = "Promote User?";
                body.innerHTML = `Make <strong>${userName}</strong> an Administrator?`;
                confirmBtn.classList.add('btn-success');
                break;
            case 'demote':
                title.innerText = "Demote User?";
                body.innerHTML = `Remove Administrator privileges from <strong>${userName}</strong>?`;
                confirmBtn.classList.add('btn-warning');
                break;
            case 'suspend':
                title.innerText = "Suspend User?";
                body.innerHTML = `Suspend access for <strong>${userName}</strong>?`;
                confirmBtn.classList.add('btn-secondary');
                break;
        }

        modal.show();
    };

    // The logic to actually submit the form
    confirmBtn.addEventListener('click', function () {
        if (currentFormId) {
            const form = document.getElementById(currentFormId);
            if (form) {
                form.submit();
            } else {
                console.error("Form not found: " + currentFormId);
            }
        }
    });
});