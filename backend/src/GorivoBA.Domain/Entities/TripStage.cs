namespace GorivoBA.Domain.Entities;

public sealed class TripStage
{
    public Guid Id { get; set; }
    public Guid TripId { get; set; }
    public int DayNumber { get; set; }
    public string FromLabel { get; set; } = string.Empty;
    public string ToLabel { get; set; } = string.Empty;
    public double DistanceKm { get; set; }
    public int DurationMinutes { get; set; }

    public Trip Trip { get; set; } = null!;
    public ICollection<TripStop> Stops { get; set; } = new List<TripStop>();
}
