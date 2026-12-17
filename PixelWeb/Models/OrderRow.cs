namespace PixelWeb.Models;

public class OrderRow
{
    public int OrderID { get; set; }

    public string Article { get; set; } = string.Empty;

    public string StatusName { get; set; } = string.Empty;

    public string PickupPointAddress { get; set; } = string.Empty;

    public DateTime OrderDate { get; set; }

    public DateTime IssueDate { get; set; }
}
