const filterForm = document.getElementById("productFilter");

if (filterForm) {
    const debounce = (callback, delay) => {
        let timer = null;

        return () => {
            clearTimeout(timer);
            timer = setTimeout(callback, delay);
        };
    };

    const submitSearch = debounce(() => filterForm.requestSubmit(), 300);
    const submitControl = () => filterForm.requestSubmit();

    const searchInput = filterForm.querySelector("input[type=text]");
    const selects = filterForm.querySelectorAll("select");

    if (searchInput) {
        searchInput.addEventListener("input", submitSearch);
    }

    selects.forEach((select) => select.addEventListener("change", submitControl));
}

const dialog = document.getElementById("confirmDialog");
const confirmForm = document.getElementById("confirmForm");
const confirmText = document.getElementById("confirmText");
const confirmProductId = document.getElementById("confirmProductID");
const confirmReturnUrl = document.getElementById("confirmReturnUrl");
const confirmNo = document.getElementById("confirmNo");

document.querySelectorAll("button[data-delete-id]").forEach((button) => {
    button.addEventListener("click", () => {
        confirmProductId.value = button.dataset.deleteId;
        confirmReturnUrl.value = button.dataset.returnUrl;
        confirmForm.action = button.dataset.deleteUrl;
        confirmText.textContent =
            "Удалить товар «" + button.dataset.deleteName + "»? Это действие нельзя отменить.";
        dialog.classList.remove("hidden");
        confirmNo.focus();
    });
});

if (confirmNo) {
    confirmNo.addEventListener("click", () => dialog.classList.add("hidden"));
}

if (dialog) {
    dialog.addEventListener("click", (event) => {
        if (event.target === dialog) {
            dialog.classList.add("hidden");
        }
    });
}
