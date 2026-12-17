using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Models;

namespace PixelWeb.Pages;

public static class PageModelExtensions
{
 
    public static void SetNotice(this PageModel page, Notice notice)
    {
        page.TempData["Notice"] = notice.ToJson();
    }
}
