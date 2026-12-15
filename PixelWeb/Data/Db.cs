using Microsoft.Data.SqlClient;

namespace PixelWeb.Data;

public static class Db
{
    public static SqlConnection CreateConnection(IConfiguration configuration)
    {
        string? connectionString = configuration.GetConnectionString("PixelDb");
        return new SqlConnection(connectionString);
    }
}
