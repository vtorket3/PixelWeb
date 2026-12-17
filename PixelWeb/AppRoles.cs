namespace PixelWeb;


public static class AppRoles
{
    public const string Administrator = "Администратор";

    public const string Manager = "Менеджер";

    public const string Client = "Клиент";

    public const string Guest = "Гость";
}

public static class AppPolicies
{
    public const string StaffOnly = "StaffOnly";

    public const string AdminOnly = "AdminOnly";
}
