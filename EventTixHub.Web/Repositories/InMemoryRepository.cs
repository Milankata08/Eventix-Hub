using System.Collections.Concurrent;
using EventTixHub.Web.Entities;

namespace EventTixHub.Web.Repositories;

public class InMemoryRepository<T> : IRepository<T> where T : IEntity
{
    private readonly ConcurrentDictionary<int, T> _store = new();
    private int _nextId = 1;

    public IQueryable<T> Query() => _store.Values.AsQueryable();

    public Task<T?> GetByIdAsync(int id)
    {
        _store.TryGetValue(id, out var entity);
        return Task.FromResult(entity);
    }

    public Task AddAsync(T entity)
    {
        var id = Interlocked.Increment(ref _nextId);
        entity.Id = id;
        if (!_store.TryAdd(id, entity))
        {
            // Should not happen with incrementing IDs, but handle gracefully
            throw new InvalidOperationException($"Entity with ID {id} already exists.");
        }
        return Task.CompletedTask;
    }

    public Task UpdateAsync(T entity)
    {
        if (entity.Id <= 0)
            throw new ArgumentException("Entity must have a valid ID to update.");

        if (!_store.TryUpdate(entity.Id, entity, _store[entity.Id]))
        {
            throw new KeyNotFoundException($"Entity with ID {entity.Id} not found.");
        }
        return Task.CompletedTask;
    }

    public Task RemoveAsync(T entity)
    {
        if (entity.Id <= 0)
            throw new ArgumentException("Entity must have a valid ID to remove.");

        _store.TryRemove(entity.Id, out _);
        return Task.CompletedTask;
    }

    public Task<int> SaveChangesAsync()
    {
        // In-memory repository has no pending changes to save
        return Task.FromResult(0);
    }
}