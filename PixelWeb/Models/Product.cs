namespace PixelWeb.Models;

public class Product
{
    public int ProductID { get; set; }

    public string Article { get; set; } = string.Empty;

    public string Name { get; set; } = string.Empty;

    public string Category { get; set; } = string.Empty;

    public string Description { get; set; } = string.Empty;

    public string Manufacturer { get; set; } = string.Empty;

    public string Supplier { get; set; } = string.Empty;

    public decimal Price { get; set; }

    public string Unit { get; set; } = string.Empty;

    public int StockQuantity { get; set; }

    public decimal Discount { get; set; }

    public decimal FinalPrice { get; set; }

    public string PhotoPath { get; set; } = "picture.png";

    public string PhotoUrl { get; set; } = "/picture.png";
}
