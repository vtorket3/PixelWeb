using System.ComponentModel.DataAnnotations;

namespace PixelWeb.Models;

public class ProductInput
{

    public string? PhotoPath { get; set; }
    public int ProductID { get; set; }

    public int ManufacturerID { get; set; }

    [Required(ErrorMessage = "Введите артикул товара.")]
    [StringLength(20, ErrorMessage = "Артикул не должен превышать 20 символов.")]
    [Display(Name = "Артикул")]
    public string Article { get; set; } = string.Empty;

    [Required(ErrorMessage = "Введите наименование товара.")]
    [StringLength(150, ErrorMessage = "Наименование не должно превышать 150 символов.")]
    [Display(Name = "Наименование")]
    public string Name { get; set; } = string.Empty;

    [Required(ErrorMessage = "Выберите категорию.")]
    [Display(Name = "Категория")]
    public int? CategoryID { get; set; }

    [StringLength(500, ErrorMessage = "Описание не должно превышать 500 символов.")]
    [Display(Name = "Описание")]
    public string Description { get; set; } = string.Empty;

    [Required(ErrorMessage = "Введите производителя.")]
    [StringLength(100, ErrorMessage = "Название производителя не должно превышать 100 символов.")]
    [Display(Name = "Производитель")]
    public string Manufacturer { get; set; } = string.Empty;

    [Required(ErrorMessage = "Выберите поставщика.")]
    [Display(Name = "Поставщик")]
    public int? SupplierID { get; set; }

    [Required(ErrorMessage = "Введите цену.")]
    [Range(0, 99999999.99, ErrorMessage = "Цена должна быть числом не меньше 0 с точностью до сотых.")]
    [Display(Name = "Цена, руб.")]
    public decimal? Price { get; set; }

    [Required(ErrorMessage = "Введите единицу измерения.")]
    [StringLength(20, ErrorMessage = "Единица измерения не должна превышать 20 символов.")]
    [Display(Name = "Единица измерения")]
    public string Unit { get; set; } = "шт.";

    [Required(ErrorMessage = "Введите количество на складе.")]
    [Range(0, int.MaxValue, ErrorMessage = "Количество должно быть целым числом не меньше 0.")]
    [Display(Name = "Количество на складе")]
    public int? StockQuantity { get; set; }

    [Required(ErrorMessage = "Введите скидку.")]
    [Range(0, 100, ErrorMessage = "Скидка должна быть числом от 0 до 100 с точностью до сотых.")]
    [Display(Name = "Действующая скидка, %")]
    public decimal? Discount { get; set; } = 0;
}
