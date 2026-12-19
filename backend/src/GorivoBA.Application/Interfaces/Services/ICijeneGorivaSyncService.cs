using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Services;

public interface ICijeneGorivaSyncService
{
    Task<CijeneGorivaSyncResultDto> SyncAsync(CancellationToken cancellationToken = default);
}
