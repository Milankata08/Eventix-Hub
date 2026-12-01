using EventTixHub.Web.Entities;

namespace EventTixHub.Web.Repositories;

public interface IRepository<T> where T : IEntity
{
    IQueryable<T> Query();
    Task<T?> GetByIdAsync(int id);
    Task AddAsync(T entity);
    Task UpdateAsync(T entity);
    Task RemoveAsync(T entity);
    Task<int> SaveChangesAsync();
}
