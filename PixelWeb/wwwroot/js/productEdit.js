const photoInput = document.getElementById("Photo");
const photoPreview = document.getElementById("photoPreview");

if (photoInput && photoPreview) {
    photoInput.addEventListener("change", () => {
        const file = photoInput.files[0];

        if (file) {
            photoPreview.src = URL.createObjectURL(file);
        }
    });
}
