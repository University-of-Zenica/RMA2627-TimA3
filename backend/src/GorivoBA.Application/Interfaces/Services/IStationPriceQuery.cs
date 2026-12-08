using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Services;

public interface IStationPriceQuery
{
    Task<IReadOnlyList<StationPriceCardDto>> GetCardsAsync(
        StationPriceCardQuery query,
        CancellationToken cancellationToken);
}
