namespace GorivoBA.Domain.Entities;

public sealed class FavoriteStation
{
    public Guid UserId { get; set; }
    public Guid StationId { get; set; }

    public AppUser User { get; set; } = null!;
    public Station Station { get; set; } = null!;
}
