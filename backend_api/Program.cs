using Microsoft.EntityFrameworkCore;
using PersonsApi.Data;

var builder = WebApplication.CreateBuilder(args);// Sunucunun kurulumunu yapmak için builder nesnesini oluşturur.



builder.Services.AddControllers();//controller altyapisini ekler


builder.Services.AddDbContext<AppDbContext>(options =>//Veritabani baglamini  sisteme kaydeder.
    options.UseSqlite(builder.Configuration.GetConnectionString("Default")));//usesqlite veritabani kullanacaz


builder.Services.AddEndpointsApiExplorer();
//builder.Services.AddSwaggerGen();//api islemlerini tarayicidan gorup test icicn altyapi

var app = builder.Build();//yapilan ayarlarla uygulamayi olusturur




using (var scope = app.Services.CreateScope())//servis kullanmak icin bir kapsam
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>(); //Burada daha once tanimladigimiz AppDbContext ssinifini istiyoruz.
    db.Database.EnsureCreated();//verit yoksa olusturur
    
}




app.Use(async (context, next) =>
{
    await next(); 
    Console.WriteLine($"{DateTime.Now:HH:mm:ss}  {context.Request.Method} {context.Request.Path} -> {context.Response.StatusCode}");
});

//app.UseSwagger();//api belgesi sunar 
//app.UseSwaggerUI();//api test arayuzu acar


app.MapGet("/", () => Results.Redirect("/swagger"));//Sunucunun ana adresine gelen GET istegini Swagger'a yonlendirir.


app.MapControllers();//Bu satir sayesinde Controller siniflarimizdaki API adresleri uygulamaya tanitilir

app.Run();
