namespace GorivoBA.Domain.Entities;

public sealed class City
{
    public Guid Id { get; set; }
    public string? ExternalId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Region { get; set; } = string.Empty;
    public double Latitude { get; set; }
    public double Longitude { get; set; }

    public ICollection<Station> Stations { get; set; } = new List<Station>();
}
