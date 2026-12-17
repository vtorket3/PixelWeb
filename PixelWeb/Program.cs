using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Localization;
using PixelWeb;
using System.Globalization;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorPages();

builder.Services.AddSingleton<PhotoService>();

builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/Login";
        options.LogoutPath = "/Logout";
        options.AccessDeniedPath = "/AccessDenied";
    });

builder.Services.AddAuthorization(options =>
{
    options.AddPolicy(AppPolicies.StaffOnly, policy => policy.RequireRole(AppRoles.Administrator, AppRoles.Manager));
    options.AddPolicy(AppPolicies.AdminOnly, policy => policy.RequireRole(AppRoles.Administrator));
});


var requestCulture = new CultureInfo("ru-RU");
requestCulture.NumberFormat.NumberDecimalSeparator = ".";

builder.Services.Configure<RequestLocalizationOptions>(options =>
{
    options.DefaultRequestCulture = new RequestCulture(requestCulture);
    options.SupportedCultures = new List<CultureInfo> { requestCulture };
    options.SupportedUICultures = options.SupportedCultures;
});

var app = builder.Build();

app.UseExceptionHandler("/Error");
app.UseRouting();
app.UseRequestLocalization();
app.UseStaticFiles();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/", () => Results.Redirect("/Login"));
app.MapRazorPages();

app.Run();