using GorivoBA.Application.DTOs;
using GorivoBA.Application.Exceptions;
using GorivoBA.Application.Interfaces.Services;
using Microsoft.AspNetCore.Mvc;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/locations")]
public sealed class LocationsController(ILocationSearchService locations) : ControllerBase
{
    [HttpGet("gas-stations")]
    [ProducesResponseType(typeof(IReadOnlyList<GasStationPlaceDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<IReadOnlyList<GasStationPlaceDto>>> SearchGasStations(
        [FromQuery] double? lat,
        [FromQuery] double? lng,
        [FromQuery] int? radiusMeters,
        [FromQuery] string? query,
        CancellationToken cancellationToken)
    {
        try
        {
            var items = await locations.SearchGasStationsAsync(
                new GasStationSearchQuery(lat, lng, radiusMeters, query),
                cancellationToken);
            return Ok(items);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }
        catch (GoogleMapsNotConfiguredException ex)
        {
            return StatusCode(StatusCodes.Status503ServiceUnavailable, ex.Message);
        }
        catch (GoogleMapsRequestException ex)
        {
            return StatusCode(StatusCodes.Status502BadGateway, ex.Message);
        }
    }

    [HttpGet("autocomplete")]
    [ProducesResponseType(typeof(IReadOnlyList<PlaceAutocompleteDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<IReadOnlyList<PlaceAutocompleteDto>>> Autocomplete(
        [FromQuery] string? input,
        [FromQuery] string? sessionToken,
        [FromQuery] string? regionCode,
        CancellationToken cancellationToken)
    {
        try
        {
            var items = await locations.AutocompletePlacesAsync(
                new PlaceAutocompleteQuery(input ?? string.Empty, sessionToken, regionCode),
                cancellationToken);
            return Ok(items);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }
        catch (GoogleMapsNotConfiguredException ex)
        {
            return StatusCode(StatusCodes.Status503ServiceUnavailable, ex.Message);
        }
        catch (GoogleMapsRequestException ex)
        {
            return StatusCode(StatusCodes.Status502BadGateway, ex.Message);
        }
    }

    [HttpGet("geocode")]
    [ProducesResponseType(typeof(GeocodeResultDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<GeocodeResultDto>> Geocode(
        [FromQuery] string? address,
        CancellationToken cancellationToken)
    {
        try
        {
            var result = await locations.GeocodeAsync(address ?? string.Empty, cancellationToken);
            return Ok(result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }
        catch (GoogleMapsNotConfiguredException ex)
        {
            return StatusCode(StatusCodes.Status503ServiceUnavailable, ex.Message);
        }
        catch (GoogleMapsRequestException ex)
        {
            return StatusCode(StatusCodes.Status502BadGateway, ex.Message);
        }
    }
}
