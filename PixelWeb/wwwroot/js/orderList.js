const dialog = document.getElementById("orderDialog");
const deleteForm = document.getElementById("orderDeleteForm");
const dialogText = document.getElementById("orderDialogText");
const orderIdInput = document.getElementById("orderDeleteID");
const confirmNo = document.getElementById("orderConfirmNo");

document.querySelectorAll("button[data-order-delete-id]").forEach((button) => {
    button.addEventListener("click", () => {
        orderIdInput.value = button.dataset.orderDeleteId;
        deleteForm.action = button.dataset.orderDeleteUrl;
        dialogText.textContent =
            "Удалить заказ «" + button.dataset.orderArticle + "»? Позиции заказа будут удалены, товары останутся в каталоге. Действие нельзя отменить.";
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