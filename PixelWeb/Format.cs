using System.Globalization;

namespace PixelWeb;

public static class Format
{
    private static readonly CultureInfo DisplayCulture = new CultureInfo("ru-RU");

    public static string Money(decimal value)
    {
        return value.ToString("N2", DisplayCulture);
    }
}
