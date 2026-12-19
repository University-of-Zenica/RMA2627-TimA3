using GorivoBA.Application.Interfaces.Services;
using GorivoBA.Infrastructure.Options;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Jobs;

public sealed class CijeneGorivaSyncBackgroundService(
    IServiceScopeFactory scopeFactory,
    IOptions<CijeneGorivaOptions> options,
    ILogger<CijeneGorivaSyncBackgroundService> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var sync = options.Value.Sync;
        if (!sync.Enabled)
        {
            logger.LogInformation("CijeneGoriva pozadinska sinhronizacija je isključena (CijeneGoriva:Sync:Enabled).");
            return;
        }

        var intervalHours = sync.IntervalHours < 1 ? 24 : sync.IntervalHours;
        logger.LogInformation(
            "CijeneGoriva pozadinska sinhronizacija je uključena. Interval: {IntervalHours} h.",
            intervalHours);

        if (sync.RunOnStartup)
        {
            await RunOnceAsync(stoppingToken);
        }

        using var timer = new PeriodicTimer(TimeSpan.FromHours(intervalHours));
        while (await timer.WaitForNextTickAsync(stoppingToken))
        {
            await RunOnceAsync(stoppingToken);
        }
    }

    private async Task RunOnceAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var scope = scopeFactory.CreateScope();
            var syncService = scope.ServiceProvider.GetRequiredService<ICijeneGorivaSyncService>();
            var result = await syncService.SyncAsync(cancellationToken);
            logger.LogInformation(
                "CijeneGoriva background sync: success={Success}, cities={Cities}, stations={Stations}, prices={Prices}, errors={ErrorCount}.",
                result.Success,
                result.CitiesProcessed,
                result.StationsProcessed,
                result.PricesProcessed,
                result.Errors.Count);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "CijeneGoriva background sync nije uspio.");
        }
    }
}
