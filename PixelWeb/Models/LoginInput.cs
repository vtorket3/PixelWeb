using System.ComponentModel.DataAnnotations;

namespace PixelWeb.Models;

public class LoginInput
{
    [Display(Name = "Логин")]
    public string Login { get; set; } = string.Empty;

    [Display(Name = "Пароль")]
    [DataType(DataType.Password)]
    public string Password { get; set; } = string.Empty;
}
