using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Data;
using PixelWeb.Models;

namespace PixelWeb.Pages;

[Authorize(Policy = AppPolicies.AdminOnly)]
public class ProductDeleteModel : PageModel
{
    private readonly ProductRepository _productRepository;
    private readonly PhotoService _photoService;

    public ProductDeleteModel(IConfiguration configuration, PhotoService photoService)
    {
        _productRepository = new ProductRepository(configuration);
        _photoService = photoService;
    }

    [BindProperty]
    public int ProductID { get; set; }

    [BindProperty]
    public string ReturnUrl { get; set; } = "/Products";

    public async Task<IActionResult> OnPostAsync()
    {
        string returnUrl = Url.IsLocalUrl(ReturnUrl) ? ReturnUrl : "/Products";

        try
        {
            ProductInput? product = await _productRepository.GetByIdAsync(ProductID);

            if (product is null)
            {
                this.SetNotice(Notice.Error("Удаление невозможно", "Товар не найден. Обновите список товаров."));

                return LocalRedirect(returnUrl);
            }


            if (await _productRepository.IsProductInOrdersAsync(ProductID))
            {
                this.SetNotice(Notice.Warning("Удаление запрещено",
                    "Товар «" + product.Name + "» входит в один или несколько заказов, поэтому удалить его нельзя."));

                return LocalRedirect(returnUrl);
            }

            await _productRepository.DeleteAsync(ProductID);

            if (!string.IsNullOrEmpty(product.PhotoPath)
                && product.PhotoPath != PhotoService.Placeholder
                && !await _productRepository.IsPhotoUsedByOtherProductsAsync(product.PhotoPath, ProductID))
            {
                _photoService.DeleteFile(product.PhotoPath);
            }

            this.SetNotice(Notice.Success("Товар удалён", "Товар «" + product.Name + "» удалён из каталога."));
        }
        catch (Exception)
        {
            this.SetNotice(Notice.Error("Ошибка удаления", "Не удалось удалить товар. Проверьте подключение к базе данных."));
        }

        return LocalRedirect(returnUrl);
    }
}
