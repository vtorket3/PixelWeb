using Microsoft.Data.SqlClient;
using PixelWeb.Models;
using System.Data;

namespace PixelWeb.Data;

public class UserRepository
{
    private readonly IConfiguration _configuration;

    public UserRepository(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public async Task<UserAccount?> FindByLoginAsync(string login)
    {
        await using SqlConnection connection = Db.CreateConnection(_configuration);

        await connection.OpenAsync();

        await using SqlCommand command = connection.CreateCommand();

        command.CommandText = "SELECT u.UserID, u.FullName, u.[Password], r.[Name] "
                            + "FROM dbo.Users u "
                            + "INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID "
                            + "WHERE u.Login = @login";

        command.Parameters.Add("@login", SqlDbType.NVarChar, 50).Value = login;

        await using SqlDataReader reader = await command.ExecuteReaderAsync();

        if (await reader.ReadAsync())
        {
            return new UserAccount
            {
                UserID = reader.GetInt32(0),
                FullName = reader.GetString(1),
                Password = reader.GetString(2),
                RoleName = reader.GetString(3)
            };
        }

        return null;
    }
}
