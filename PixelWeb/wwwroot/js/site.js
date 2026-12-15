const placeholderUrl = "/picture.png";

document.querySelectorAll("img.product-photo").forEach((image) => {
    image.addEventListener("error", () => {
        if (image.dataset.fallbackApplied !== "true") {
            image.dataset.fallbackApplied = "true";
            image.src = placeholderUrl;
        } else {
            image.style.visibility = "hidden";
        }
    });
});
