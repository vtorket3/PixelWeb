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
        if (!CanSearch)
        {
            Filter = new ProductFilter();
        }
        if (string.IsNullOrWhiteSpace(Filter.Search))
        {
            Filter.Search = string.Empty;
        }

        if (string.IsNullOrEmpty(Filter.Sort) || !new[] { "name", "priceAsc", "priceDesc", "stockAsc", "stockDesc" }.Contains(Filter.Sort))
        {
            Filter.Sort = "name";
        }

        if (string.IsNullOrEmpty(Filter.DiscountRange) || !new[] { "all", "low", "mid", "high" }.Contains(Filter.DiscountRange))
        {
            Filter.DiscountRange = "all";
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
        catch (Exception exception)
        {
            Products = new List<Product>();
            Notice = Notice.Error("Ошибка загрузки", exception.Message);
        }
    }
}
