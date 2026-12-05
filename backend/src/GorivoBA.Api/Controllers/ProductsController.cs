using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/products")]
public sealed class ProductsController(IAppDbContext db) : ControllerBase
{
    [HttpGet("categories")]
    [ProducesResponseType(typeof(IReadOnlyList<ProductCategoryDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ProductCategoryDto>>> GetCategories(CancellationToken cancellationToken)
    {
        var items = await db.ProductCategories
            .AsNoTracking()
            .OrderBy(c => c.Name)
            .Select(c => new ProductCategoryDto(c.Id, c.Name))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<ProductDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ProductDto>>> Get(
        [FromQuery] Guid? categoryId,
        [FromQuery] Guid? stationId,
        CancellationToken cancellationToken)
    {
        var query = db.Products.AsNoTracking().Include(p => p.Category).AsQueryable();

        if (categoryId is not null)
        {
            query = query.Where(p => p.CategoryId == categoryId);
        }

        if (stationId is not null)
        {
            query = query.Where(p => p.StationId == null || p.StationId == stationId);
        }

        var items = await query
            .OrderBy(p => p.Name)
            .Select(p => new ProductDto(
                p.Id,
                p.CategoryId,
                p.Category.Name,
                p.StationId,
                p.Name,
                p.Description,
                p.Price,
                p.Currency,
                p.ImageUrl))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }
}
