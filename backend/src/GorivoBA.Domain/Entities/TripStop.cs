namespace GorivoBA.Domain.Entities;

public sealed class TripStop
{
    public Guid Id { get; set; }
    public Guid TripStageId { get; set; }
    public Guid? StationId { get; set; }
    public int Sequence { get; set; }
    public string Kind { get; set; } = "Fuel";
    public string? Note { get; set; }

    public TripStage Stage { get; set; } = null!;
    public Station? Station { get; set; }
}
