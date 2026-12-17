using System.ComponentModel.DataAnnotations;

namespace PixelWeb.Models;

public class OrderInput
{
    public int OrderID { get; set; }

    [Required(ErrorMessage = "Введите артикул заказа.")]
    [StringLength(20, ErrorMessage = "Артикул заказа не должен превышать 20 символов.")]
    [Display(Name = "Артикул заказа")]
    public string Article { get; set; } = string.Empty;

    [Required(ErrorMessage = "Выберите статус заказа.")]
    [Display(Name = "Статус заказа")]
    public int? OrderStatusID { get; set; }

    [Required(ErrorMessage = "Введите адрес пункта выдачи.")]
    [StringLength(255, ErrorMessage = "Адрес пункта выдачи не должен превышать 255 символов.")]
    [Display(Name = "Адрес пункта выдачи")]
    public string PickupPointAddress { get; set; } = string.Empty;

    [Required(ErrorMessage = "Введите дату заказа.")]
    [Display(Name = "Дата заказа")]
    public DateTime? OrderDate { get; set; }

    [Required(ErrorMessage = "Введите дату выдачи.")]
    [Display(Name = "Дата выдачи")]
    public DateTime? IssueDate { get; set; }
}
