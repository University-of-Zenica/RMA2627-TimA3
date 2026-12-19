using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

public sealed class CijeneGorivaApiClient(HttpClient httpClient, ILogger<CijeneGorivaApiClient> logger)
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    public Task<CijeneGorivaStatusDto> GetStatusAsync(CancellationToken cancellationToken) =>
        GetAsync<CijeneGorivaStatusDto>("api/v1/status.json", cancellationToken);

    public Task<CijeneGorivaNationalPricesDto> GetNationalPricesAsync(CancellationToken cancellationToken) =>
        GetAsync<CijeneGorivaNationalPricesDto>("api/v1/cijene.json", cancellationToken);

    public Task<CijeneGorivaCityIndexDto> GetCitiesAsync(CancellationToken cancellationToken) =>
        GetAsync<CijeneGorivaCityIndexDto>("api/v1/gradovi.json", cancellationToken);

    public Task<CijeneGorivaCityDetailDto> GetCityAsync(string citySlug, CancellationToken cancellationToken) =>
        GetAsync<CijeneGorivaCityDetailDto>($"api/v1/gradovi/{Uri.EscapeDataString(citySlug)}", cancellationToken);

    private async Task<T> GetAsync<T>(string path, CancellationToken cancellationToken)
    {
        try
        {
            using var response = await httpClient.GetAsync(path, cancellationToken);
            if (response.StatusCode == HttpStatusCode.NotFound)
            {
                throw new HttpRequestException($"CijeneGoriva resurs nije pronađen: {path}", null, response.StatusCode);
            }

            if (!response.IsSuccessStatusCode)
            {
                var body = await response.Content.ReadAsStringAsync(cancellationToken);
                logger.LogWarning(
                    "CijeneGoriva GET {Path} nije uspio ({StatusCode}): {Body}",
                    path,
                    (int)response.StatusCode,
                    body);
                throw new HttpRequestException(
                    $"CijeneGoriva GET {path} vratio {(int)response.StatusCode}.",
                    null,
                    response.StatusCode);
            }

            var payload = await response.Content.ReadFromJsonAsync<T>(JsonOptions, cancellationToken);
            if (payload is null)
            {
                throw new InvalidOperationException($"CijeneGoriva GET {path} vratio prazan JSON.");
            }

            return payload;
        }
        catch (TaskCanceledException ex) when (!cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning(ex, "CijeneGoriva GET {Path} je istekao.", path);
            throw new TimeoutException($"CijeneGoriva GET {path} je istekao.", ex);
        }
        catch (HttpRequestException ex)
        {
            logger.LogWarning(ex, "CijeneGoriva GET {Path} nije uspio.", path);
            throw;
        }
        catch (JsonException ex)
        {
            logger.LogWarning(ex, "CijeneGoriva GET {Path} vratio neispravan JSON.", path);
            throw;
        }
    }
}
