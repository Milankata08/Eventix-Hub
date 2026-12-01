using EventTixHub.Tests.TestHelpers;
using EventTixHub.Web.Repositories;
using EventTixHub.Web.Entities;
using EventTixHub.Web.Services;
using MockQueryable;
using Microsoft.EntityFrameworkCore;
using Moq;

namespace EventTixHub.Tests.Unit;

public class EventServiceTests : IDisposable
{
    private static readonly DateTimeOffset Now = new(2026, 10, 10, 12, 0, 0, TimeSpan.Zero);

    private readonly Event _event = new() { Id = 1, Title = "Филм", Genre = "Драма", DurationMinutes = 120 };
    private readonly List<Showtime> _showtimes = [];
    private readonly List<Ticket> _tickets = [];
    private readonly Mock<IRepository<Showtime>> _showtimeRepo = new();
    private readonly Mock<IRepository<Event>> _eventRepo = new();
    private readonly TempWebRoot _web = new();

    public EventServiceTests()
    {
        _showtimes.Add(new Showtime
        {
            Id = 1, EventId = 1, Event = _event, VenueId = 1, StartsAt = Now.DateTime.AddDays(1).Date.AddHours(18)
        });
    }

    public void Dispose() => _web.Dispose();

    private EventService Service()
    {
        var events = _eventRepo;
        events.Setup(r => r.GetByIdAsync(1)).ReturnsAsync(_event);
        events.Setup(r => r.Query()).Returns(new List<Event> { _event }.BuildMock());
        _showtimeRepo.Setup(r => r.Query()).Returns(_showtimes.BuildMock());
        var tickets = new Mock<IRepository<Ticket>>();
        tickets.Setup(r => r.Query()).Returns(_tickets.BuildMock());
        return new EventService(events.Object, _showtimeRepo.Object, tickets.Object,
            new Mock<IRepository<Venue>>().Object, _web.Posters, new FakeClock(Now));
    }

    private Showtime NewShowtime(DateTime startsAt) =>
        new() { EventId = 1, VenueId = 1, StartsAt = startsAt, StandardPrice = 10m, VipPrice = 20m };

    [Fact]
    public async Task CreateShowtime_RejectsOverlapInSameVenue()
    {
        // Existing 18:00-20:00 tomorrow; new one starts 19:00.
        var overlapping = NewShowtime(_showtimes[0].StartsAt.AddHours(1));

        await Assert.ThrowsAsync<BookingException>(() => Service().CreateShowtimeAsync(overlapping));

        _showtimeRepo.Verify(r => r.SaveChangesAsync(), Times.Never);
    }

    [Fact]
    public async Task CreateShowtime_AllowsBackToBack()
    {
        var next = NewShowtime(_showtimes[0].StartsAt.AddMinutes(120));

        await Service().CreateShowtimeAsync(next);

        _showtimeRepo.Verify(r => r.AddAsync(next), Times.Once);
    }

    [Fact]
    public async Task CreateShowtime_RejectsStartInThePast()
    {
        await Assert.ThrowsAsync<BookingException>(() =>
            Service().CreateShowtimeAsync(NewShowtime(Now.DateTime.AddMinutes(-1))));
    }

    [Fact]
    public async Task DeleteShowtime_WithTickets_IsRefused()
    {
        _showtimes[0].Tickets.Add(new Ticket { ShowtimeId = 1 });
        _tickets.Add(new Ticket { ShowtimeId = 1 });

        await Assert.ThrowsAsync<BookingException>(() => Service().DeleteShowtimeAsync(1));

        _showtimeRepo.Verify(r => r.RemoveAsync(It.IsAny<Showtime>()), Times.Never);
    }

    [Fact]
    public async Task UpdateEvent_SaveFails_RemovesUploadedFile()
    {
        var service = Service();
        _eventRepo.Setup(r => r.SaveChangesAsync()).ThrowsAsync(new DbUpdateException());

        await Assert.ThrowsAsync<DbUpdateException>(() => service.UpdateEventAsync(
            new Event { Id = 1, Title = "Нов", Genre = "Драма", DurationMinutes = 90 }, TempWebRoot.Png(), false));

        Assert.Empty(_web.Files());
    }
}

