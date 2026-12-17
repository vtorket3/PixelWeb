using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Models;

namespace PixelWeb.Pages;

// Страница показывается пользователю без нужной роли
[Authorize]
public class AccessDeniedModel : PageModel
{
    public void OnGet()
    {
    }
}
