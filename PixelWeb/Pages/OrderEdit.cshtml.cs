using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.Data.SqlClient;
using PixelWeb.Data;
using PixelWeb.Models;

namespace PixelWeb.Pages;

[Authorize(Policy = AppPolicies.AdminOnly)]
public class OrderEditModel : PageModel
{
    private readonly OrderRepository _orderRepository;
    private readonly LookupRepository _lookupRepository;

    public OrderEditModel(IConfiguration configuration)
    {
        _orderRepository = new OrderRepository(configuration);
        _lookupRepository = new LookupRepository(configuration);
    }

    [BindProperty]
    public OrderInput Input { get; set; } = new();

    public bool IsEdit => Input.OrderID > 0;

    public bool OrderFound { get; set; } = true;

    public List<OrderItemInfo> Items { get; set; } = new();

    public List<SelectListItem> StatusItems { get; set; } = new();

    public List<string> PickupPointItems { get; set; } = new();

    public string PageTitle => IsEdit ? "Редактирование заказа" : "Добавление заказа";

    public async Task OnGetAsync(int id = 0)
    {
        if (id > 0)
        {
            try
            {
                OrderInput? order = await _orderRepository.GetByIdAsync(id);

                if (order == null)
                {
                    OrderFound = false;

                    return;
                }

                Input = order;
                Items = await _orderRepository.GetItemsAsync(id);
            }
            catch (Exception)
            {
                OrderFound = false;

                return;
            }
        }

        await LoadLookupsAsync();
    }

    public async Task<IActionResult> OnPostAsync()
    {
        NormalizeInput();

        ValidateDates();

        if (!ModelState.IsValid)
        {
            await RedisplayAsync();

            return Page();
        }

        try
        {
            if (await _orderRepository.ArticleExistsAsync(Input.Article, Input.OrderID))
            {
                ModelState.AddModelError("Input.Article", "Заказ с таким артикулом уже существует.");

                await RedisplayAsync();

                return Page();
            }

            if (IsEdit)
            {
                await _orderRepository.UpdateAsync(Input);
            }
            else
            {
                await _orderRepository.CreateAsync(Input);
            }
        }
        catch (SqlException exception) when (exception.Number == 2627 || exception.Number == 2601)
        {
            ModelState.AddModelError("Input.Article", "Заказ с таким артикулом уже существует.");

            await RedisplayAsync();

            return Page();
        }
        catch (Exception)
        {
            ModelState.AddModelError(string.Empty, "Не удалось сохранить заказ. Проверьте подключение к базе данных.");

            await RedisplayAsync();

            return Page();
        }

        if (IsEdit)
        {
            this.SetNotice(Notice.Success("Изменения сохранены", "Данные заказа «" + Input.Article + "» обновлены."));
        }
        else
        {
            this.SetNotice(Notice.Success("Заказ добавлен", "Заказ «" + Input.Article + "» добавлен."));
        }

        return RedirectToPage("/Orders");
    }

    public IActionResult OnPostCancelAsync()
    {
        return RedirectToPage("/Orders");
    }

    // Дата выдачи не может предшествовать дате заказа
    private void ValidateDates()
    {
        if (Input.OrderDate.HasValue && Input.IssueDate.HasValue && Input.IssueDate.Value.Date < Input.OrderDate.Value.Date)
        {
            ModelState.AddModelError("Input.IssueDate", "Дата выдачи не может быть раньше даты заказа.");
        }
    }

    private async Task RedisplayAsync()
    {
        await LoadLookupsAsync();
    }

    private async Task LoadLookupsAsync()
    {
        try
        {
            StatusItems = (await _lookupRepository.GetOrderStatusesAsync())
                .Select(item => new SelectListItem(item.Name, item.ID.ToString())).ToList();
            PickupPointItems = await _lookupRepository.GetPickupPointAddressesAsync();
        }
        catch (Exception)
        {
            StatusItems = new List<SelectListItem>();
            PickupPointItems = new List<string>();
        }
    }

    private void NormalizeInput()
    {
        Input.Article = Input.Article.Trim();
        Input.PickupPointAddress = Input.PickupPointAddress.Trim();
    }
}
