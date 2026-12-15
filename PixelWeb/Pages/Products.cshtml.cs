using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Data;
using PixelWeb.Models;

namespace PixelWeb.Pages;

[Authorize]
public class ProductsModel : PageModel
{
    private readonly ProductRepository _productRepository;

    private readonly IWebHostEnvironment _environment;

    public ProductsModel(IConfiguration configuration, IWebHostEnvironment environment)
    {
        _productRepository = new ProductRepository(configuration);
        _environment = environment;
    }

    public List<Product> Products { get; set; } = new();

    public string? ErrorMessage { get; set; }

    public async Task OnGetAsync()
    {
        try
        {
            Products = await _productRepository.GetAllAsync();
            ResolvePhotoPaths();
        }
        catch (Exception)
        {
            Products = new List<Product>();
            ErrorMessage = "Не удалось загрузить товары. Проверьте подключение к базе данных.";
        }
    }

    private void ResolvePhotoPaths()
    {
        foreach (Product product in Products)
        {
            string relativePath = string.IsNullOrWhiteSpace(product.PhotoPath) ? "picture.png" : product.PhotoPath;

            // Файла нет на диске — показываем общую заглушку
            bool fileExists = _environment.WebRootFileProvider.GetFileInfo(relativePath).Exists;

            product.PhotoUrl = fileExists ? "/" + relativePath : "/picture.png";
        }
    }
}
