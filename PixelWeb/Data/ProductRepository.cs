using Microsoft.Data.SqlClient;
using PixelWeb.Models;

namespace PixelWeb.Data;

public class ProductRepository
{
    private readonly IConfiguration _configuration;

    public ProductRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public async Task<List<Product>> GetAllAsync()
    {
        var products = new List<Product>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);

        await connection.OpenAsync();

        await using SqlCommand command = connection.CreateCommand();

        command.CommandText = "SELECT ProductID, Article, [Name], Category, [Description], Manufacturer, Supplier, "
                            + "Price, Unit, StockQuantity, Discount, FinalPrice, PhotoPath "
                            + "FROM dbo.vw_Products "
                            + "ORDER BY [Name]";

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            products.Add(ReadProduct(reader));
        }

        return products;
    }

    private static Product ReadProduct(SqlDataReader reader)
    {
        return new Product
        {
            ProductID = reader.GetInt32(0),
            Article = reader.GetString(1),
            Name = reader.GetString(2),
            Category = reader.GetString(3),
            Description = reader.IsDBNull(4) ? string.Empty : reader.GetString(4),
            Manufacturer = reader.GetString(5),
            Supplier = reader.GetString(6),
            Price = reader.GetDecimal(7),
            Unit = reader.GetString(8),
            StockQuantity = reader.GetInt32(9),
            Discount = reader.GetDecimal(10),
            FinalPrice = reader.GetDecimal(11),
            PhotoPath = reader.IsDBNull(12) ? "picture.png" : reader.GetString(12)
        };
    }
}
