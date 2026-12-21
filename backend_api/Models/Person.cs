using System.ComponentModel.DataAnnotations;

namespace PersonsApi.Models;



public class Person //bir kisiyi temsil eden sinif
{
    
    public int Id { get; set; }

    [Required(ErrorMessage = "Ad-Soyad zorunludur.")]
    [StringLength(100)]//karakter sayisi
    public string FullName { get; set; } = string.Empty;// kisinin adini soyadini tutar

    [Required(ErrorMessage = "Departman zorunludur.")]
    [StringLength(100)]
    public string Department { get; set; } = string.Empty;

    
    [Url(ErrorMessage = "Fotoğraf adresi http:// veya https:// ile başlamalıdır.")]
    public string? PhotoUrl { get; set; }

    [StringLength(60)]
    public string? BirthPlace { get; set; }

    
    public DateOnly? BirthDate { get; set; }

    [Required(ErrorMessage = "E-posta zorunludur.")]
    [EmailAddress(ErrorMessage = "Geçerli bir e-posta adresi girin.")]
    public string Email { get; set; } = string.Empty;

    [Required(ErrorMessage = "Telefon zorunludur.")]
    [Phone(ErrorMessage = "Geçerli bir telefon numarası girin.")]
    public string Phone { get; set; } = string.Empty;
}   // kisinin bilgilerini ve bu bilgilerin dogrulama kurallarini tanimlamak