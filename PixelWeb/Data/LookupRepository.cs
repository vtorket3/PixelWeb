using Microsoft.Data.SqlClient;
using PixelWeb.Models;

namespace PixelWeb.Data;

public class LookupRepository
{
    private readonly IConfiguration _configuration;

    public LookupRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public async Task<List<LookupItem>> GetCategoriesAsync()
    {
        return await GetItemsAsync("SELECT CategoryID, [Name] FROM dbo.Categories ORDER BY [Name]");
    }

    public async Task<List<LookupItem>> GetSuppliersAsync()
    {
        return await GetItemsAsync("SELECT SupplierID, [Name] FROM dbo.Suppliers ORDER BY [Name]");
    }

    public async Task<List<string>> GetManufacturerNamesAsync()
    {
        return await GetNamesAsync("SELECT [Name] FROM dbo.Manufacturers ORDER BY [Name]");
    }

    public async Task<List<LookupItem>> GetOrderStatusesAsync()
    {
        return await GetItemsAsync("SELECT OrderStatusID, [Name] FROM dbo.OrderStatuses ORDER BY OrderStatusID");
    }

    public async Task<List<string>> GetPickupPointAddressesAsync()
    {
        return await GetNamesAsync("SELECT Address FROM dbo.PickupPoints ORDER BY Address");
    }

    private async Task<List<LookupItem>> GetItemsAsync(string sql)
    {
        var items = new List<LookupItem>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = connection.CreateCommand();
        command.CommandText = sql;

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            items.Add(new LookupItem { ID = reader.GetInt32(0), Name = reader.GetString(1) });
        }

        return items;
    }

    private async Task<List<string>> GetNamesAsync(string sql)
    {
        var names = new List<string>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = connection.CreateCommand();
        command.CommandText = sql;

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            names.Add(reader.GetString(0));
        }

        return names;
    }
}
