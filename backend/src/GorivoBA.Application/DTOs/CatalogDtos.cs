using GorivoBA.Domain.Enums;

namespace GorivoBA.Application.DTOs;

public sealed record ProductCategoryDto(Guid Id, string Name);

public sealed record ProductDto(
    Guid Id,
    Guid CategoryId,
    string CategoryName,
    Guid? StationId,
    string Name,
    string Description,
    decimal Price,
    CurrencyCode Currency,
    string? ImageUrl);

public sealed record CartItemDto(
    Guid Id,
    Guid ProductId,
    string ProductName,
    int Quantity,
    decimal UnitPrice,
    CurrencyCode Currency);

public sealed record CartDto(
    Guid Id,
    Guid UserId,
    IReadOnlyList<CartItemDto> Items,
    decimal Total);

public sealed record AddCartItemRequest(Guid ProductId, int Quantity);

public sealed record CreateOrderRequest(Guid? CartId);

public sealed record OrderItemDto(
    Guid ProductId,
    string ProductName,
    int Quantity,
    decimal UnitPrice,
    CurrencyCode Currency);

public sealed record OrderDto(
    Guid Id,
    Guid UserId,
    OrderStatus Status,
    DateTimeOffset CreatedAt,
    decimal TotalAmount,
    IReadOnlyList<OrderItemDto> Items);
