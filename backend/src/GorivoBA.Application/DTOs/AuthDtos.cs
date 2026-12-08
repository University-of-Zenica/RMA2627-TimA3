using GorivoBA.Domain.Enums;

namespace GorivoBA.Application.DTOs;

public sealed record RegisterRequest(string Email, string DisplayName, string Password);

public sealed record LoginRequest(string Email, string Password);

public sealed record AuthResponse(
    Guid UserId,
    string Email,
    string DisplayName,
    UserRole Role,
    string AccessToken);
