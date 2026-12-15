namespace PixelWeb.Models;

public class UserAccount
{
    public int UserID { get; set; }

    public string FullName { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    public string RoleName { get; set; } = string.Empty;
}
