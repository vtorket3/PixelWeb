using Microsoft.Data.SqlClient;
using PixelWeb.Models;
using System.Data;
using System.Text;

namespace PixelWeb.Data;

public class ProductRepository
{
    private const string ListColumns = "ProductID, Article, [Name], Category, [Description], Manufacturer, Supplier, "
                                   + "Price, Unit, StockQuantity, Discount, FinalPrice, PhotoPath";

    private const string TableColumns = "ProductID, Article, [Name], CategoryID, [Description], ManufacturerID, "
                                        + "SupplierID, Price, Unit, StockQuantity, Discount, PhotoPath";

    private readonly IConfiguration _configuration;

    public ProductRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }

  
    public async Task<List<Product>> GetFilteredAsync(ProductFilter filter)
    {
        var sql = new StringBuilder("SELECT " + ListColumns + " FROM dbo.vw_Products WHERE 1 = 1");
        var parameters = new List<SqlParameter>();
        int index = 0;

     
        foreach (string word in SplitWords(filter.Search))
        {
            string parameterName = "@w" + index++;

            sql.Append(" AND ([Article] LIKE " + parameterName);
            sql.Append(" OR [Name] LIKE " + parameterName);
            sql.Append(" OR Category LIKE " + parameterName);
            sql.Append(" OR [Description] LIKE " + parameterName);
            sql.Append(" OR Manufacturer LIKE " + parameterName);
            sql.Append(" OR Supplier LIKE " + parameterName);
            sql.Append(" OR Unit LIKE " + parameterName + ")");

            parameters.Add(CreateStringParameter(parameterName, "%" + EscapeLike(word) + "%"));
        }

        switch (filter.DiscountRange)
        {
            case "low":
                sql.Append(" AND Discount >= 0 AND Discount < 10");
                break;
            case "mid":
                sql.Append(" AND Discount >= 10 AND Discount < 20");
                break;
            case "high":
                sql.Append(" AND Discount >= 20");
                break;
        }

        sql.Append(" ORDER BY ").Append(GetSortExpression(filter.Sort));

        var products = new List<Product>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, sql.ToString(), parameters.ToArray());

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            products.Add(ReadProduct(reader));
        }

        return products;
    }

    public async Task<ProductInput?> GetByIdAsync(int productID)
    {
        const string sql = "SELECT p.ProductID, p.Article, p.[Name], p.CategoryID, p.[Description], "
                          + "m.ManufacturerID, m.[Name], p.SupplierID, p.Price, p.Unit, p.StockQuantity, p.Discount, p.PhotoPath "
                          + "FROM dbo.Products p "
                          + "INNER JOIN dbo.Manufacturers m ON m.ManufacturerID = p.ManufacturerID "
                          + "WHERE p.ProductID = @id";

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, sql, CreateIntParameter("@id", productID));

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        if (!await reader.ReadAsync())
        {
            return null;
        }

        return new ProductInput
        {
            ProductID = reader.GetInt32(0),
            Article = reader.GetString(1),
            Name = reader.GetString(2),
            CategoryID = reader.GetInt32(3),
            Description = reader.IsDBNull(4) ? string.Empty : reader.GetString(4),
            ManufacturerID = reader.GetInt32(5),
            Manufacturer = reader.GetString(6),
            SupplierID = reader.GetInt32(7),
            Price = reader.GetDecimal(8),
            Unit = reader.GetString(9),
            StockQuantity = reader.GetInt32(10),
            Discount = reader.GetDecimal(11),
            PhotoPath = reader.IsDBNull(12) ? null : reader.GetString(12)
        };
    }

    public async Task<bool> ArticleExistsAsync(string article, int exceptProductID)
    {
        const string sql = "SELECT COUNT(*) FROM dbo.Products "
                         + "WHERE Article = @article AND (@exceptId = 0 OR ProductID <> @exceptId)";

        return await ExecuteScalarAsync(sql,
            CreateStringParameter("@article", article),
            CreateIntParameter("@exceptId", exceptProductID)) > 0;
    }


    public async Task<int> CreateAsync(ProductInput input, string? photoPath)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlTransaction transaction = (SqlTransaction)await connection.BeginTransactionAsync();

        try
        {
            int productID = Convert.ToInt32(await ExecuteScalarAsync(connection, transaction,
                "SELECT ISNULL(MAX(ProductID), 0) + 1 FROM dbo.Products"));

            int manufacturerID = await EnsureManufacturerAsync(connection, transaction, input.Manufacturer);

            string sql = "INSERT INTO dbo.Products (" + TableColumns + ") VALUES ("
                       + "@id, @article, @name, @categoryID, @description, @manufacturerID, @supplierID, "
                       + "@price, @unit, @stockQuantity, @discount, @photoPath)";

            await ExecuteNonQueryAsync(connection, transaction, "SET IDENTITY_INSERT dbo.Products ON");

            try
            {
                await ExecuteNonQueryAsync(connection, transaction, sql,
                    CreateIntParameter("@id", productID),
                    CreateStringParameter("@article", input.Article),
                    CreateStringParameter("@name", input.Name),
                    CreateIntParameter("@categoryID", input.CategoryID!.Value),
                    CreateStringParameter("@description", input.Description),
                    CreateIntParameter("@manufacturerID", manufacturerID),
                    CreateIntParameter("@supplierID", input.SupplierID!.Value),
                    CreateDecimalParameter("@price", input.Price!.Value),
                    CreateStringParameter("@unit", input.Unit),
                    CreateIntParameter("@stockQuantity", input.StockQuantity!.Value),
                    CreateDecimalParameter("@discount", input.Discount!.Value),
                    CreateNullableStringParameter("@photoPath", photoPath));
            }
            finally
            {
                await ExecuteNonQueryAsync(connection, transaction, "SET IDENTITY_INSERT dbo.Products OFF");
            }

            await transaction.CommitAsync();

            return productID;
        }
        catch
        {
            await transaction.RollbackAsync();
            throw;
        }
    }

    public async Task UpdateAsync(ProductInput input, string? photoPath)
    {
        const string sql = "UPDATE dbo.Products SET [Name] = @name, CategoryID = @categoryID, "
                         + "[Description] = @description, ManufacturerID = @manufacturerID, SupplierID = @supplierID, "
                         + "Price = @price, Unit = @unit, StockQuantity = @stockQuantity, Discount = @discount, "
                         + "PhotoPath = @photoPath WHERE ProductID = @id";

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlTransaction transaction = (SqlTransaction)await connection.BeginTransactionAsync();

        try
        {
            int manufacturerID = await EnsureManufacturerAsync(connection, transaction, input.Manufacturer);

            await ExecuteNonQueryAsync(connection, transaction, sql,
                CreateStringParameter("@name", input.Name),
                CreateIntParameter("@categoryID", input.CategoryID!.Value),
                CreateStringParameter("@description", input.Description),
                CreateIntParameter("@manufacturerID", manufacturerID),
                CreateIntParameter("@supplierID", input.SupplierID!.Value),
                CreateDecimalParameter("@price", input.Price!.Value),
                CreateStringParameter("@unit", input.Unit),
                CreateIntParameter("@stockQuantity", input.StockQuantity!.Value),
                CreateDecimalParameter("@discount", input.Discount!.Value),
                CreateNullableStringParameter("@photoPath", photoPath),
                CreateIntParameter("@id", input.ProductID));

            await transaction.CommitAsync();
        }
        catch
        {
            await transaction.RollbackAsync();
            throw;
        }
    }

    public async Task<bool> IsProductInOrdersAsync(int productID)
    {
        const string sql = "SELECT COUNT(*) FROM dbo.OrderItems WHERE ProductID = @id";

        return await ExecuteScalarAsync(sql, CreateIntParameter("@id", productID)) > 0;
    }

    public async Task<bool> IsPhotoUsedByOtherProductsAsync(string photoPath, int exceptProductID)
    {
        const string sql = "SELECT COUNT(*) FROM dbo.Products "
                         + "WHERE PhotoPath = @photoPath AND ProductID <> @id";

        return await ExecuteScalarAsync(sql,
            CreateStringParameter("@photoPath", photoPath),
            CreateIntParameter("@id", exceptProductID)) > 0;
    }

    public async Task DeleteAsync(int productID)
    {
        const string sql = "DELETE FROM dbo.Products WHERE ProductID = @id";

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, sql, CreateIntParameter("@id", productID));

        await command.ExecuteNonQueryAsync();
    }

    private static async Task<int> EnsureManufacturerAsync(SqlConnection connection, SqlTransaction transaction, string name)
    {
        object? found = await ExecuteScalarAsync(connection, transaction,
            "SELECT ManufacturerID FROM dbo.Manufacturers WHERE [Name] = @name",
            CreateStringParameter("@name", name));

        if (found != null)
        {
            return Convert.ToInt32(found);
        }

   
        await ExecuteNonQueryAsync(connection, transaction,
            "INSERT INTO dbo.Manufacturers ([Name]) VALUES (@name)",
            CreateStringParameter("@name", name));

        object? inserted = await ExecuteScalarAsync(connection, transaction, "SELECT CAST(SCOPE_IDENTITY() AS INT)");

        return Convert.ToInt32(inserted);
    }

    private static string GetSortExpression(string sort)
    {
        return sort switch
        {
            "priceAsc" => "Price ASC, [Name]",
            "priceDesc" => "Price DESC, [Name]",
            "stockAsc" => "StockQuantity ASC, [Name]",
            "stockDesc" => "StockQuantity DESC, [Name]",
            _ => "[Name]"
        };
    }

    private static IEnumerable<string> SplitWords(string search)
    {
        return search.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                      .Take(10);
    }

    private static string EscapeLike(string value)
    {
        return value.Replace("[", "[[]");
    }

  
    private async Task<int> ExecuteScalarAsync(string sql, params SqlParameter[] parameters)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        object? result = await ExecuteScalarAsync(connection, null, sql, parameters);

        return Convert.ToInt32(result ?? 0);
    }

    private static async Task<object?> ExecuteScalarAsync(SqlConnection connection, SqlTransaction? transaction,
        string sql, params SqlParameter[] parameters)
    {
        await using SqlCommand command = CreateCommand(connection, sql, parameters);
        command.Transaction = transaction;

        return await command.ExecuteScalarAsync();
    }

    private static async Task ExecuteNonQueryAsync(SqlConnection connection, SqlTransaction transaction,
        string sql, params SqlParameter[] parameters)
    {
        await using SqlCommand command = CreateCommand(connection, sql, parameters);
        command.Transaction = transaction;

        await command.ExecuteNonQueryAsync();
    }

    private static SqlCommand CreateCommand(SqlConnection connection, string sql, params SqlParameter[] parameters)
    {
        SqlCommand command = connection.CreateCommand();
        command.CommandText = sql;
        command.Parameters.AddRange(parameters);

        return command;
    }

    private static SqlParameter CreateStringParameter(string name, string value)
    {
        return new SqlParameter(name, SqlDbType.NVarChar, 255) { Value = value };
    }

    private static SqlParameter CreateNullableStringParameter(string name, string? value)
    {
        return new SqlParameter(name, SqlDbType.NVarChar, 255) { Value = (object?)value ?? DBNull.Value };
    }

    private static SqlParameter CreateIntParameter(string name, int value)
    {
        return new SqlParameter(name, SqlDbType.Int) { Value = value };
    }

    private static SqlParameter CreateDecimalParameter(string name, decimal value)
    {
        return new SqlParameter(name, SqlDbType.Decimal) { Precision = 10, Scale = 2, Value = value };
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
