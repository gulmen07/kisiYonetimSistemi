using Microsoft.EntityFrameworkCore;
using PersonsApi.Models;

namespace PersonsApi.Data;


public class AppDbContext : DbContext//veri tabani yonetim sinifi tanimlanir
{
   
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) // Program.cs'te belirlenen veritabanı ayarlarını alır.
    {
    }

   
    public DbSet<Person> Persons => Set<Person>(); //veri tabanindaki kisiler uzerinde islem yapilmasini saglar 
}
