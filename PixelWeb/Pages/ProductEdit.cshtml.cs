using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.Data.SqlClient;
using PixelWeb.Data;
using PixelWeb.Models;
using PixelWeb.Services;
using System.Globalization;

namespace PixelWeb.Pages;

[Authorize(Policy = AppPolicies.AdminOnly)]
public class ProductEditModel : PageModel
{
    private readonly ProductRepository _productRepository;
    private readonly LookupRepository _lookupRepository;
    private readonly PhotoService _photoService;

    public ProductEditModel(IConfiguration configuration, PhotoService photoService)
    {
        _productRepository = new ProductRepository(configuration);
        _lookupRepository = new LookupRepository(configuration);
        _photoService = photoService;
    }

    [BindProperty]
    public ProductInput Input { get; set; } = new();

    [BindProperty]
    public IFormFile? Photo { get; set; }

    [BindProperty]
    public string ReturnUrl { get; set; } = "/Products";

    public bool IsEdit => Input.ProductID > 0;

    public bool ProductFound { get; set; } = true;

    public string PhotoUrl { get; set; } = "/picture.png";

    public List<SelectListItem> CategoryItems { get; set; } = new();

    public List<SelectListItem> SupplierItems { get; set; } = new();

    // Существующие производители — подсказки для поля ввода
    public List<string> ManufacturerItems { get; set; } = new();

    public string PageTitle => IsEdit ? "Редактирование товара" : "Добавление товара";

    public async Task OnGetAsync(int id = 0, string? returnUrl = null)
    {
        SetReturnUrl(returnUrl);

        if (id > 0)
        {
            try
            {
                ProductInput? product = await _productRepository.GetByIdAsync(id);

                if (product == null)
                {
                    ProductFound = false;

                    return;
                }

                Input = product;
            }
            catch (Exception)
            {
                ProductFound = false;

                return;
            }
        }

        PhotoUrl = _photoService.ResolveUrl(Input.PhotoPath) ?? "/picture.png";

        await LoadLookupsAsync();
    }

    public async Task<IActionResult> OnPostAsync()
    {
        NormalizeInput();

        if (!ModelState.IsValid)
        {
            return await RedisplayAsync();
        }

        try
        {
            if (await _productRepository.ArticleExistsAsync(Input.Article, Input.ProductID))
            {
                ModelState.AddModelError("Input.Article", "Товар с таким артикулом уже существует.");

                return await RedisplayAsync();
            }

            string? newPhotoPath = null;

            if (Photo is not null && Photo.Length > 0)
            {
                newPhotoPath = await _photoService.SaveUploadAsync(Photo, Input.Article);
            }

            if (IsEdit)
            {
                await UpdateProductAsync(newPhotoPath);
            }
            else
            {
                await _productRepository.CreateAsync(Input, newPhotoPath);
            }
        }
        catch (AppException exception)
        {
            ModelState.AddModelError("Photo", exception.Message);

            return await RedisplayAsync();
        }
        catch (SqlException exception) when (exception.Number == 2627 || exception.Number == 2601)
        {
            ModelState.AddModelError("Input.Article", "Товар с таким артикулом уже существует.");

            return await RedisplayAsync();
        }
        catch (Exception)
        {
            ModelState.AddModelError(string.Empty, "Не удалось сохранить товар. Проверьте подключение к базе данных.");

            return await RedisplayAsync();
        }

        if (IsEdit)
        {
            this.SetNotice(Notice.Success("Изменения сохранены", "Данные товара «" + Input.Name + "» обновлены."));
        }
        else
        {
            this.SetNotice(Notice.Success("Товар добавлен", "Товар «" + Input.Name + "» добавлен в каталог."));
        }

        return LocalRedirect(ReturnUrl);
    }

    public IActionResult OnPostCancelAsync()
    {
        return LocalRedirect(ReturnUrl);
    }

    private async Task UpdateProductAsync(string? newPhotoPath)
    {
        ProductInput? current = await _productRepository.GetByIdAsync(Input.ProductID);

        if (current is null)
        {
            throw new AppException("Товар не найден в базе данных. Возможно, он был удалён.");
        }

        string? photoPath = newPhotoPath ?? current.PhotoPath;

        await _productRepository.UpdateAsync(Input, photoPath);

        // После замены прежнее фото удаляется, если им пользуются другие товары
        if (newPhotoPath is not null
            && !string.IsNullOrEmpty(current.PhotoPath)
            && current.PhotoPath != PhotoService.Placeholder
            && current.PhotoPath != newPhotoPath
            && !await _productRepository.IsPhotoUsedByOtherProductsAsync(current.PhotoPath, Input.ProductID))
        {
            _photoService.DeleteFile(current.PhotoPath);
        }
    }

    private async Task<IActionResult> RedisplayAsync()
    {
        PhotoUrl = _photoService.ResolveUrl(Input.PhotoPath) ?? "/picture.png";

        await LoadLookupsAsync();

        return Page();
    }

    private async Task LoadLookupsAsync()
    {
        try
        {
            List<LookupItem> categories = await _lookupRepository.GetCategoriesAsync();
            List<LookupItem> suppliers = await _lookupRepository.GetSuppliersAsync();
            List<string> manufacturers = await _lookupRepository.GetManufacturerNamesAsync();

            CategoryItems = categories.Select(item => new SelectListItem(item.Name, item.ID.ToString())).ToList();
            SupplierItems = suppliers.Select(item => new SelectListItem(item.Name, item.ID.ToString())).ToList();
            ManufacturerItems = manufacturers;
        }
        catch (Exception)
        {
            CategoryItems = new List<SelectListItem>();
            SupplierItems = new List<SelectListItem>();
            ManufacturerItems = new List<string>();
        }
    }

    private void SetReturnUrl(string? returnUrl)
    {
        // Возврат возможен только на страницу этого приложения
        ReturnUrl = Url.IsLocalUrl(returnUrl) ? returnUrl! : "/Products";
    }

    private void NormalizeInput()
    {
        Input.Article = Input.Article.Trim();
        Input.Name = Input.Name.Trim();
        Input.Description = Input.Description.Trim();
        Input.Manufacturer = Input.Manufacturer.Trim();
        Input.Unit = Input.Unit.Trim();
    }
}
