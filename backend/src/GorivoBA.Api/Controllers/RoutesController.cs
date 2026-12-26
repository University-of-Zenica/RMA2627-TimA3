using GorivoBA.Application.DTOs;
using GorivoBA.Application.Exceptions;
using GorivoBA.Application.Interfaces.Services;
using Microsoft.AspNetCore.Mvc;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/routes")]
public sealed class RoutesController(IRouteCalculationService routes) : ControllerBase
{
    [HttpPost("calculate")]
    [ProducesResponseType(typeof(CalculateRouteResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<CalculateRouteResponse>> Calculate(
        CalculateRouteRequest request,
        CancellationToken cancellationToken)
    {
        try
        {
            var result = await routes.ComputeRouteAsync(request, cancellationToken);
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
