using PixelWeb.Services;
using System.Drawing;
using System.Text;

namespace PixelWeb;

public class PhotoService
{
    public const string Placeholder = "picture.png";

    public const string PhotoFolder = "images";

    private const int MaxWidth = 300;
    private const int MaxHeight = 200;
    private const long MaxFileBytes = 5 * 1024 * 1024;

    private static readonly string[] AllowedExtensions = { ".png", ".jpg", ".jpeg", ".gif", ".bmp" };

    private readonly IWebHostEnvironment _environment;

    public PhotoService(IWebHostEnvironment environment)
    {
        _environment = environment;
    }


    public async Task<string> SaveUploadAsync(IFormFile file, string article)
    {
        string extension = Path.GetExtension(file.FileName).ToLowerInvariant();

        if (!AllowedExtensions.Contains(extension))
        {
            throw new AppException("Фото должно быть файлом формата PNG, JPEG, GIF или BMP.");
        }

        if (file.Length > MaxFileBytes)
        {
            throw new AppException("Размер файла фото не должен превышать 5 МБ.");
        }

        string folder = GetPhotoFolder();
        string fileName = MakeSafeFileName(article) + "-" + Guid.NewGuid().ToString("N") + ".png";
        string fullPath = Path.Combine(folder, fileName);

        try
        {
            await using Stream stream = file.OpenReadStream();
            using Image source = Image.FromStream(stream);

 
            double scale = Math.Min(1.0, Math.Min(MaxWidth / (double)source.Width, MaxHeight / (double)source.Height));
            int width = Math.Max(1, (int)Math.Round(source.Width * scale));
            int height = Math.Max(1, (int)Math.Round(source.Height * scale));

            using var bitmap = new Bitmap(width, height);
            using Graphics graphics = Graphics.FromImage(bitmap);
            graphics.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
            graphics.DrawImage(source, 0, 0, width, height);

            bitmap.Save(fullPath, System.Drawing.Imaging.ImageFormat.Png);
        }
        catch (ArgumentException)
        {
            throw new AppException("Не удалось прочитать файл: это не изображение или файл повреждён.");
        }

        return PhotoFolder + "/" + fileName;
    }

    public void DeleteFile(string? photoPath)
    {
        if (string.IsNullOrWhiteSpace(photoPath) || photoPath == Placeholder)
        {
            return;
        }

        string fullPath = Path.Combine(_environment.WebRootPath, photoPath);


        if (fullPath.StartsWith(GetPhotoFolder(), StringComparison.OrdinalIgnoreCase) && File.Exists(fullPath))
        {
            File.Delete(fullPath);
        }
    }

    public string? ResolveUrl(string? photoPath)
    {
        if (string.IsNullOrWhiteSpace(photoPath))
        {
            return "/" + Placeholder;
        }

        bool fileExists = File.Exists(Path.Combine(_environment.WebRootPath, photoPath));

        return fileExists ? "/" + photoPath : "/" + Placeholder;
    }

    private string GetPhotoFolder()
    {
        string folder = Path.Combine(_environment.WebRootPath, PhotoFolder);
        Directory.CreateDirectory(folder);

        return folder;
    }

    private static string MakeSafeFileName(string article)
    {
        var builder = new StringBuilder();

        foreach (char symbol in article)
        {
            builder.Append(char.IsLetterOrDigit(symbol) || symbol == '-' || symbol == '_' ? symbol : '_');
        }

        return builder.Length > 0 ? builder.ToString() : "product";
    }
}
