using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using PixelWeb.Data;
using PixelWeb.Models;
using System.Security.Claims;

namespace PixelWeb.Pages;

public class LoginModel : PageModel
{
    private readonly UserRepository _userRepository;

    public LoginModel(IConfiguration configuration)
    {
        _userRepository = new UserRepository(configuration);
    }

    [BindProperty]
    public LoginInput Input { get; set; } = new();

    public string? ErrorMessage { get; set; }

    public IActionResult OnGet()
    {
        if (User.Identity?.IsAuthenticated == true)
        {
            return RedirectToPage("/Products");
        }

        return Page();
    }

    public async Task<IActionResult> OnPostAsync()
    {
        string login = Input.Login.Trim();

        string password = Input.Password;

        if (login.Length == 0 || password.Length == 0)
        {
            ErrorMessage = "Неверный логин или пароль.";
            return Page();
        }

        UserAccount? user;

        try
        {
            user = await _userRepository.FindByLoginAsync(login);
        }
        catch (Exception)
        {
            ErrorMessage = "Не удалось проверить логин и пароль. Проверьте подключение к базе данных.";
            return Page();
        }

        if (user == null || !string.Equals(user.Password, password, StringComparison.Ordinal))
        {
            ErrorMessage = "Неверный логин или пароль.";
            return Page();
        }

        await SignInAsync(user.UserID.ToString(), user.FullName, user.RoleName);

        return RedirectToPage("/Products");
    }

    public async Task<IActionResult> OnPostGuestAsync()
    {
        await SignInAsync("0", AppRoles.Guest, AppRoles.Guest);

        return RedirectToPage("/Products");
    }

    private async Task SignInAsync(string userId, string displayName, string role)
    {
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, userId),
            new(ClaimTypes.Name, displayName),
            new(ClaimTypes.Role, role)
        };

        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);

        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
    }
}
