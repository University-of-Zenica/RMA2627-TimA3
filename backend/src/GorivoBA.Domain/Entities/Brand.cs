namespace GorivoBA.Domain.Entities;

public sealed class Brand
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? LogoUrl { get; set; }

    public ICollection<Station> Stations { get; set; } = new List<Station>();
}
