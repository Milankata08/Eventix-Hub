using EventTixHub.Web.Entities;
using Microsoft.EntityFrameworkCore;

namespace EventTixHub.Web.Repositories;

public class Repository<T>(ApplicationDbContext db) : IRepository<T> where T : class, IEntity
{
    public IQueryable<T> Query() => db.Set<T>();

    public async Task<T?> GetByIdAsync(int id) => await db.Set<T>().FindAsync(id);

    public async Task AddAsync(T entity) => await db.Set<T>().AddAsync(entity);

    public Task UpdateAsync(T entity)
    {
        db.Set<T>().Update(entity);
        return Task.CompletedTask;
    }

    public Task RemoveAsync(T entity)
    {
        db.Set<T>().Remove(entity);
        return Task.CompletedTask;
    }

    public Task<int> SaveChangesAsync() => db.SaveChangesAsync();
}
