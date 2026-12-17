namespace PixelWeb.Services;

/// <summary>
/// Ошибка с текстом, который можно показать пользователю.
/// </summary>
public class AppException : Exception
{
    public AppException(string message)
        : base(message)
    {
    }
}
