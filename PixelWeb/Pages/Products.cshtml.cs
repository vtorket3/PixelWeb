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
    private readonly PhotoService _photoService;

    public ProductsModel(IConfiguration configuration, PhotoService photoService)
    {
        _productRepository = new ProductRepository(configuration);
        _photoService = photoService;
    }

    [BindProperty(SupportsGet = true)]
    public ProductFilter Filter { get; set; } = new();

    public List<Product> Products { get; set; } = new();

    public Notice? Notice { get; set; }

    public bool CanEdit => User.IsInRole(AppRoles.Administrator);

    public bool CanSearch => User.IsInRole(AppRoles.Administrator) || User.IsInRole(AppRoles.Manager);

    // Адрес списка с текущими поиском, сортировкой и фильтром — для возврата с формы товара
    public string ReturnUrl
    {
        get
        {
            var query = new List<KeyValuePair<string, string?>>
            {
                new("Filter.Search", Filter.Search),
                new("Filter.Sort", Filter.Sort),
                new("Filter.DiscountRange", Filter.DiscountRange)
            };

            return "/Products" + QueryString.Create(query).ToUriComponent();
        }
    }

    public async Task OnGetAsync()
    {
        // Гость и клиент просматривают товары без поиска, сортировки и фильтрации
        if (!CanSearch)
        {
            Filter = new ProductFilter();
        }

        Notice = Notice.FromJson(TempData["Notice"] as string);

        try
        {
            Products = await _productRepository.GetFilteredAsync(Filter);

            foreach (Product product in Products)
            {
                product.PhotoUrl = _photoService.ResolveUrl(product.PhotoPath) ?? "/picture.png";
            }
        }
        catch (Exception)
        {
            Products = new List<Product>();
            Notice = Notice.Error("Ошибка загрузки", "Не удалось загрузить товары. Проверьте подключение к базе данных.");
        }
    }
}
