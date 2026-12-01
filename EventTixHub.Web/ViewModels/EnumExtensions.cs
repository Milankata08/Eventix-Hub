using System.ComponentModel.DataAnnotations;
using EventTixHub.Web.Entities;
using EventTixHub.Web.Services;

namespace EventTixHub.Web.ViewModels;

public static class EnumExtensions
{
    private static readonly Dictionary<Enum, string> DisplayNameMap = new()
    {
        // EventType
        { EventType.Movie, "Филм" },
        { EventType.Concert, "Концерт" },
        { EventType.Theatre, "Театър" },

        // SeatCategory
        { SeatCategory.Standard, "Стандартно" },
        { SeatCategory.Vip, "VIP" },

        // OrderStatus
        { OrderStatus.Pending, "Чакаща" },
        { OrderStatus.Paid, "Платена" },
        { OrderStatus.Cancelled, "Отказана" },

        // TicketStatus
        { TicketStatus.Reserved, "Резервиран" },
        { TicketStatus.Paid, "Платен" },
        { TicketStatus.Cancelled, "Отказан" },

        // ConcessionType
        { ConcessionType.Regular, "Редовен" },
        { ConcessionType.Student, "Студент" },
        { ConcessionType.Pensioner, "Пенсионер" },

        // PromoState
        { PromoState.Inactive, "Неактивен" },
        { PromoState.Expired, "Изтекъл" },
        { PromoState.NotStarted, "Предстоящ" },
        { PromoState.Exhausted, "Изчерпан" },
        { PromoState.Usable, "Активен" }
    };

    // Bulgarian [Display(Name)] of an enum member, falling back to its name.
    public static string DisplayName(this Enum value) =>
        DisplayNameMap.TryGetValue(value, out var name) ? name : value.ToString();

    public static string TypeClass(this EventType type) => type switch
    {
        EventType.Concert => "type-concert",
        EventType.Theatre => "type-theatre",
        _ => "type-movie"
    };

    public static string ShowtimeNoun(this EventType type, bool plural = false) => (type, plural) switch
    {
        (EventType.Concert, false) => "концерт",
        (EventType.Concert, true) => "концерти",
        (EventType.Theatre, false) => "представление",
        (EventType.Theatre, true) => "представления",
        (_, false) => "прожекция",
        _ => "прожекции"
    };

    public static string ShowtimeThis(this EventType type) => type switch
    {
        EventType.Concert => "този",
        EventType.Theatre => "това",
        _ => "тази"
    };

    public static string StartedShowtime(this EventType type) => type switch
    {
        EventType.Concert => "започнал концерт",
        EventType.Theatre => "започнало представление",
        _ => "започнала прожекция"
    };

    public static string HallFront(this EventType type) => type == EventType.Movie ? "ЕКРАН" : "СЦЕНА";

    public static string InvitationLine(this EventType type) => type switch
    {
        EventType.Concert => "Очакваме ви на концерта",
        EventType.Theatre => "Очакваме ви на представлението",
        _ => "Очакваме ви на прожекцията"
    };
}