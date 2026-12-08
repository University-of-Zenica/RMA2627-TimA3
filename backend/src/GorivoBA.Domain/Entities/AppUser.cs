using GorivoBA.Domain.Enums;

namespace GorivoBA.Domain.Entities;

public sealed class AppUser
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string DisplayName { get; set; } = string.Empty;
    public UserRole Role { get; set; } = UserRole.Driver;
    public string PasswordPlaceholder { get; set; } = string.Empty;

    public ICollection<Vehicle> Vehicles { get; set; } = new List<Vehicle>();
    public ICollection<FavoriteStation> FavoriteStations { get; set; } = new List<FavoriteStation>();
    public ICollection<Trip> Trips { get; set; } = new List<Trip>();
    public Cart? Cart { get; set; }
    public ICollection<Order> Orders { get; set; } = new List<Order>();
}
