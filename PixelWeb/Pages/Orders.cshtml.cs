using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Data;
using PixelWeb.Models;

namespace PixelWeb.Pages;

// Заказы доступны менеджеру (просмотр) и администратору
[Authorize(Policy = AppPolicies.StaffOnly)]
public class OrdersModel : PageModel
{
    private readonly OrderRepository _orderRepository;

    public OrdersModel(IConfiguration configuration)
    {
        _orderRepository = new OrderRepository(configuration);
    }

    public List<OrderRow> Orders { get; set; } = new();

    public Notice? Notice { get; set; }

    public bool CanEdit => User.IsInRole(AppRoles.Administrator);

    public async Task OnGetAsync()
    {
        Notice = Notice.FromJson(TempData["Notice"] as string);

        try
        {
            Orders = await _orderRepository.GetAllAsync();
        }
        catch (Exception)
        {
            Orders = new List<OrderRow>();
            Notice = Notice.Error("Ошибка загрузки", "Не удалось загрузить заказы. Проверьте подключение к базе данных.");
        }
    }
}
