namespace GorivoBA.Domain.Entities;

public sealed class Trip
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string OriginLabel { get; set; } = string.Empty;
    public string DestinationLabel { get; set; } = string.Empty;
    public double OriginLatitude { get; set; }
    public double OriginLongitude { get; set; }
    public double DestinationLatitude { get; set; }
    public double DestinationLongitude { get; set; }
    public DateOnly StartDate { get; set; }
    public int DayCount { get; set; }

    public AppUser User { get; set; } = null!;
    public ICollection<TripStage> Stages { get; set; } = new List<TripStage>();
}
