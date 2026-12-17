using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Data;
using PixelWeb.Models;

namespace PixelWeb.Pages;

[Authorize(Policy = AppPolicies.AdminOnly)]
public class OrderDeleteModel : PageModel
{
    private readonly OrderRepository _orderRepository;

    public OrderDeleteModel(IConfiguration configuration)
    {
        _orderRepository = new OrderRepository(configuration);
    }

    [BindProperty]
    public int OrderID { get; set; }

    public async Task<IActionResult> OnPostAsync()
    {
        try
        {
            await _orderRepository.DeleteAsync(OrderID);

            this.SetNotice(Notice.Success("Заказ удалён", "Заказ и его позиции удалены. Товары остались в каталоге."));
        }
        catch (Exception)
        {
            this.SetNotice(Notice.Error("Ошибка удаления", "Не удалось удалить заказ. Проверьте подключение к базе данных."));
        }

        return RedirectToPage("/Orders");

    }

}
