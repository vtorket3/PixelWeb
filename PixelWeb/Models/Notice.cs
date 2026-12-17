using System.Text.Json;

namespace PixelWeb.Models;

public class Notice
{
    public const string SuccessKind = "success";

    public const string ErrorKind = "error";

    public const string WarningKind = "warning";

    public string Title { get; set; } = string.Empty;

    public string Text { get; set; } = string.Empty;

    public string Kind { get; set; } = SuccessKind;

    public static Notice Success(string title, string text)
    {
        return new Notice { Title = title, Text = text, Kind = SuccessKind };
    }

    public static Notice Error(string title, string text)
    {
        return new Notice { Title = title, Text = text, Kind = ErrorKind };
    }

    public static Notice Warning(string title, string text)
    {
        return new Notice { Title = title, Text = text, Kind = WarningKind };
    }

    public string ToJson()
    {
        return JsonSerializer.Serialize(this);
    }

    public static Notice? FromJson(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            return JsonSerializer.Deserialize<Notice>(json);
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
