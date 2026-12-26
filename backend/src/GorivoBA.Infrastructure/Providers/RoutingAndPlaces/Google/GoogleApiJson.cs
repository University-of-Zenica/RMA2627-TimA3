using System.Text.Json;
using System.Text.Json.Serialization;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

internal static class GoogleApiJson
{
    public static readonly JsonSerializerOptions Options = new()
    {
        PropertyNameCaseInsensitive = true,
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
    };
}
