namespace PixelWeb.Models;

public class ProductFilter
{
    public string Search { get; set; } = string.Empty;

    public string Sort { get; set; } = "name";

    public string DiscountRange { get; set; } = "all";
}
