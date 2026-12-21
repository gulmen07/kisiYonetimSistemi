using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PersonsApi.Data;
using PersonsApi.Models;
//mobil uygulamadan gelen kisi listeleme ekleme guncelleme ve silme isteklerini gerceklestirmek

namespace PersonsApi.Controllers;


[ApiController]//json govdeyi otomatik baglar, kurala uymayan istege 400 doner
[Route("api/[controller]")]
public class PersonsController : ControllerBase
{
    private readonly AppDbContext _db;

    
    public PersonsController(AppDbContext db)//veritabi nesnesini disaridan alir

    {
        _db = db;//gelen nesneyi db olarak kaydedder
    }

    
    [HttpGet]
    public async Task<ActionResult<List<Person>>> GetAll()//butun kisileri getiren metod
    {
        var persons = await _db.Persons.OrderBy(p => p.FullName).ToListAsync();//veritabanindaki kisileri ada gore siralayi aliyor
        return Ok(persons);
    }

   
    [HttpGet("{id:int}")]
    public async Task<ActionResult<Person>> GetById(int id) //istenen kisinin numarasi alir
    {
        var person = await _db.Persons.FindAsync(id);//bu numaraya sahip kisiyi arar
        if (person is null)//kisi bulunamadiysa
        {
            return NotFound();//bulunamadi mesaji verir
        }
        return Ok(person);//kisi bulunduysa bilgileri gonderir
    }

    
    [HttpPost]//yeni kisiyi veritabanina kaydetmek
    public async Task<ActionResult<Person>> Create(Person person)//yeni kisinin bilgilerini alir
    {
        person.Id = 0; //veri tabani yeni kisinin idsini belirler
        _db.Persons.Add(person);//kisiyi eklemek icin hazirlar
        await _db.SaveChangesAsync(); //veritabanina kaydeder
        return CreatedAtAction(nameof(GetById), new { id = person.Id }, person);
    }

   //mevcut kisi bilgilerini guncellemek
    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, Person input)
    {
        var person = await _db.Persons.FindAsync(id);
        if (person is null)//kisi bulunmazsa 
        {
            return NotFound();//hata mesaji gonder 
        }

        person.FullName=input.FullName;//guncellemeler yapar
        person.Department = input.Department;
        person.PhotoUrl = input.PhotoUrl;
        person.BirthPlace = input.BirthPlace;
        person.BirthDate = input.BirthDate;
        person.Email = input.Email;
        person.Phone = input.Phone;

        await _db.SaveChangesAsync();//degisiklikleri kaydeder
        return NoContent();// basarili yaniti gonderir
    }

    
    [HttpDelete("{id:int}")]//istenen kisiyi silmek
    public async Task<IActionResult> Delete(int id)//silinecek kisinin id numarasini alir
    {
        var person = await _db.Persons.FindAsync(id);//kisiyi arar
        if (person is null)//bulamazsa hata mesaji
        {
            return NotFound();//hata mesaji
        }

        _db.Persons.Remove(person);//silinmek uzere isaretler
        await _db.SaveChangesAsync(); // DELETE calisir ve siler
        return NoContent();//basarili mesaji
    }
}
