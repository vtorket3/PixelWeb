using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Models;

namespace PixelWeb.Pages;

[Authorize]
public class AccessDeniedModel : PageModel
{
    public void OnGet()
    {
    }
}
