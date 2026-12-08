using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Domain.Entities;
using GorivoBA.Domain.Enums;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api")]
public sealed class OrdersController(IAppDbContext db) : ControllerBase
{
    [HttpGet("cart")]
    [ProducesResponseType(typeof(CartDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<CartDto>> GetCart([FromQuery] Guid? userId, CancellationToken cancellationToken)
    {
        var uid = userId ?? await db.Users.Select(u => u.Id).FirstOrDefaultAsync(cancellationToken);
        var cart = await db.Carts
            .AsNoTracking()
            .Include(c => c.Items).ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(c => c.UserId == uid, cancellationToken);

        if (cart is null)
        {
            return Ok(new CartDto(Guid.Empty, uid, [], 0));
        }

        return Ok(MapCart(cart));
    }

    [HttpPost("cart/items")]
    [ProducesResponseType(typeof(CartDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<CartDto>> AddCartItem(
        [FromQuery] Guid? userId,
        AddCartItemRequest request,
        CancellationToken cancellationToken)
    {
        var uid = userId ?? await db.Users.Select(u => u.Id).FirstOrDefaultAsync(cancellationToken);
        var cart = await db.Carts
            .Include(c => c.Items).ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(c => c.UserId == uid, cancellationToken);

        if (cart is null)
        {
            cart = new Cart { Id = Guid.NewGuid(), UserId = uid };
            db.Carts.Add(cart);
        }

        var existing = cart.Items.FirstOrDefault(i => i.ProductId == request.ProductId);
        if (existing is null)
        {
            cart.Items.Add(new CartItem
            {
                Id = Guid.NewGuid(),
                ProductId = request.ProductId,
                Quantity = Math.Max(1, request.Quantity)
            });
        }
        else
        {
            existing.Quantity += Math.Max(1, request.Quantity);
        }

        await db.SaveChangesAsync(cancellationToken);

        cart = await db.Carts
            .Include(c => c.Items).ThenInclude(i => i.Product)
            .FirstAsync(c => c.Id == cart.Id, cancellationToken);

        return Ok(MapCart(cart));
    }

    [HttpGet("orders")]
    [ProducesResponseType(typeof(IReadOnlyList<OrderDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<OrderDto>>> GetOrders([FromQuery] Guid? userId, CancellationToken cancellationToken)
    {
        var query = db.Orders.AsNoTracking().Include(o => o.Items).ThenInclude(i => i.Product).AsQueryable();
        if (userId is not null)
        {
            query = query.Where(o => o.UserId == userId);
        }

        var orders = await query.OrderByDescending(o => o.CreatedAt).ToListAsync(cancellationToken);
        return Ok(orders.Select(MapOrder).ToList());
    }

    [HttpPost("orders")]
    [ProducesResponseType(typeof(OrderDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<OrderDto>> CreateOrder(
        [FromQuery] Guid? userId,
        CreateOrderRequest request,
        CancellationToken cancellationToken)
    {
        var uid = userId ?? await db.Users.Select(u => u.Id).FirstOrDefaultAsync(cancellationToken);
        var cart = await db.Carts
            .Include(c => c.Items).ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(c => request.CartId == null ? c.UserId == uid : c.Id == request.CartId, cancellationToken);

        if (cart is null || cart.Items.Count == 0)
        {
            return BadRequest("Korpa je prazna.");
        }

        var order = new Order
        {
            Id = Guid.NewGuid(),
            UserId = uid,
            Status = OrderStatus.Pending,
            CreatedAt = DateTimeOffset.UtcNow,
            TotalAmount = cart.Items.Sum(i => i.Quantity * i.Product.Price)
        };

        foreach (var item in cart.Items)
        {
            order.Items.Add(new OrderItem
            {
                Id = Guid.NewGuid(),
                ProductId = item.ProductId,
                Quantity = item.Quantity,
                UnitPrice = item.Product.Price,
                Currency = item.Product.Currency
            });
        }

        db.Orders.Add(order);
        db.CartItems.RemoveRange(cart.Items);
        await db.SaveChangesAsync(cancellationToken);

        order = await db.Orders.Include(o => o.Items).ThenInclude(i => i.Product).FirstAsync(o => o.Id == order.Id, cancellationToken);
        return Ok(MapOrder(order));
    }

    private static CartDto MapCart(Cart cart)
    {
        var items = cart.Items.Select(i => new CartItemDto(
            i.Id,
            i.ProductId,
            i.Product.Name,
            i.Quantity,
            i.Product.Price,
            i.Product.Currency)).ToList();

        return new CartDto(cart.Id, cart.UserId, items, items.Sum(i => i.Quantity * i.UnitPrice));
    }

    private static OrderDto MapOrder(Order order) =>
        new(
            order.Id,
            order.UserId,
            order.Status,
            order.CreatedAt,
            order.TotalAmount,
            order.Items.Select(i => new OrderItemDto(
                i.ProductId,
                i.Product.Name,
                i.Quantity,
                i.UnitPrice,
                i.Currency)).ToList());
}
