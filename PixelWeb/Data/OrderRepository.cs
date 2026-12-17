using Microsoft.Data.SqlClient;
using PixelWeb.Models;
using System.Data;
using System.Text;

namespace PixelWeb.Data;

public class OrderRepository
{
    private readonly IConfiguration _configuration;

    public OrderRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }


    public async Task<List<OrderRow>> GetAllAsync()
    {
        var orders = new List<OrderRow>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, "SELECT * FROM dbo.vw_Orders ORDER BY OrderDate, OrderID");

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            orders.Add(ReadOrder(reader, 0));
        }

        return orders;
    }

  
    public async Task<OrderInput?> GetByIdAsync(int orderID)
    {
        const string sql = "SELECT o.OrderID, o.Article, o.OrderStatusID, pp.Address, o.OrderDate, o.IssueDate "
                          + "FROM dbo.Orders o "
                          + "INNER JOIN dbo.PickupPoints pp ON pp.PickupPointID = o.PickupPointID "
                          + "WHERE o.OrderID = @id";

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, sql, CreateIntParameter("@id", orderID));

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        if (!await reader.ReadAsync())
        {
            return null;
        }

        return new OrderInput
        {
            OrderID = reader.GetInt32(0),
            Article = reader.GetString(1),
            OrderStatusID = reader.GetInt32(2),
            PickupPointAddress = reader.GetString(3),
            OrderDate = reader.GetDateTime(4),
            IssueDate = reader.GetDateTime(5)
        };
    }

    public async Task<bool> ArticleExistsAsync(string article, int exceptOrderID)
    {
        const string sql = "SELECT COUNT(*) FROM dbo.Orders "
                         + "WHERE Article = @article AND (@exceptId = 0 OR OrderID <> @exceptId)";

        return await GetCountAsync(sql,
            CreateStringParameter("@article", article),
            CreateIntParameter("@exceptId", exceptOrderID)) > 0;
    }

    public async Task CreateAsync(OrderInput input)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlTransaction transaction = (SqlTransaction)await connection.BeginTransactionAsync();

        try
        {
            int pickupPointID = await EnsurePickupPointAsync(connection, transaction, input.PickupPointAddress);

            const string sql = "INSERT INTO dbo.Orders (Article, OrderStatusID, PickupPointID, OrderDate, IssueDate) "
                              + "VALUES (@article, @statusID, @pickupPointID, @orderDate, @issueDate)";

            await ExecuteNonQueryAsync(connection, transaction, sql,
                CreateStringParameter("@article", input.Article),
                CreateIntParameter("@statusID", input.OrderStatusID!.Value),
                CreateIntParameter("@pickupPointID", pickupPointID),
                CreateDateParameter("@orderDate", input.OrderDate!.Value),
                CreateDateParameter("@issueDate", input.IssueDate!.Value));

            await transaction.CommitAsync();
        }
        catch
        {
            await transaction.RollbackAsync();
            throw;
        }
    }

    public async Task UpdateAsync(OrderInput input)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlTransaction transaction = (SqlTransaction)await connection.BeginTransactionAsync();

        try
        {
            int pickupPointID = await EnsurePickupPointAsync(connection, transaction, input.PickupPointAddress);

            const string sql = "UPDATE dbo.Orders SET OrderStatusID = @statusID, PickupPointID = @pickupPointID, "
                             + "OrderDate = @orderDate, IssueDate = @issueDate WHERE OrderID = @id";

            await ExecuteNonQueryAsync(connection, transaction, sql,
                CreateIntParameter("@statusID", input.OrderStatusID!.Value),
                CreateIntParameter("@pickupPointID", pickupPointID),
                CreateDateParameter("@orderDate", input.OrderDate!.Value),
                CreateDateParameter("@issueDate", input.IssueDate!.Value),
                CreateIntParameter("@id", input.OrderID));

            await transaction.CommitAsync();
        }
        catch
        {
            await transaction.RollbackAsync();
            throw;
        }
    }

   
    public async Task DeleteAsync(int orderID)
    {
        await ExecuteNonQueryAsync("DELETE FROM dbo.Orders WHERE OrderID = @id",
            CreateIntParameter("@id", orderID));
    }

    public async Task<List<OrderItemInfo>> GetItemsAsync(int orderID)
    {
        const string sql = "SELECT p.Article, p.[Name], oi.Quantity "
                         + "FROM dbo.OrderItems oi "
                         + "INNER JOIN dbo.Products p ON p.ProductID = oi.ProductID "
                         + "WHERE oi.OrderID = @id ORDER BY p.[Name]";

        var items = new List<OrderItemInfo>();

        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await using SqlCommand command = CreateCommand(connection, sql, CreateIntParameter("@id", orderID));

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            items.Add(new OrderItemInfo
            {
                ProductArticle = reader.GetString(0),
                ProductName = reader.GetString(1),
                Quantity = reader.GetInt32(2)
            });
        }

        return items;
    }

  
    private static async Task<int> EnsurePickupPointAsync(SqlConnection connection, SqlTransaction transaction, string address)
    {
        object? found = await ExecuteScalarAsync(connection, transaction,
            "SELECT PickupPointID FROM dbo.PickupPoints WHERE Address = @address",
            CreateStringParameter("@address", address));

        if (found != null && found != DBNull.Value)
        {
            return Convert.ToInt32(found);
        }

        await ExecuteNonQueryAsync(connection, transaction,
            "INSERT INTO dbo.PickupPoints (Address) VALUES (@address)",
            CreateStringParameter("@address", address));

        object? inserted = await ExecuteScalarAsync(connection, transaction, "SELECT CAST(SCOPE_IDENTITY() AS INT)");

        return Convert.ToInt32(inserted);
    }

    private async Task<int> GetCountAsync(string sql, params SqlParameter[] parameters)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        object? result = await ExecuteScalarAsync(connection, null, sql, parameters);

        return Convert.ToInt32(result ?? 0);
    }

    private async Task ExecuteNonQueryAsync(string sql, params SqlParameter[] parameters)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);
        await connection.OpenAsync();

        await ExecuteNonQueryAsync(connection, null, sql, parameters);
    }

    private static async Task<object?> ExecuteScalarAsync(SqlConnection connection, SqlTransaction? transaction,
        string sql, params SqlParameter[] parameters)
    {
        await using SqlCommand command = CreateCommand(connection, sql, parameters);
        command.Transaction = transaction;

        return await command.ExecuteScalarAsync();
    }

    private static async Task ExecuteNonQueryAsync(SqlConnection connection, SqlTransaction? transaction,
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

    private static SqlParameter CreateIntParameter(string name, int value)
    {
        return new SqlParameter(name, SqlDbType.Int) { Value = value };
    }

    private static SqlParameter CreateDateParameter(string name, DateTime value)
    {
        return new SqlParameter(name, SqlDbType.Date) { Value = value.Date };
    }

    private static OrderRow ReadOrder(SqlDataReader reader, int offset)
    {
        return new OrderRow
        {
            OrderID = reader.GetInt32(offset),
            Article = reader.GetString(offset + 1),
            StatusName = reader.GetString(offset + 2),
            PickupPointAddress = reader.GetString(offset + 3),
            OrderDate = reader.GetDateTime(offset + 4),
            IssueDate = reader.GetDateTime(offset + 5)
        };
    }
}
