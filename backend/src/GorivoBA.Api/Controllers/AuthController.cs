using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Domain.Entities;
using GorivoBA.Domain.Enums;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/auth")]
public sealed class AuthController(IAppDbContext db) : ControllerBase
{
    [HttpPost("register")]
    [ProducesResponseType(typeof(AuthResponse), StatusCodes.Status200OK)]
    public async Task<ActionResult<AuthResponse>> Register(RegisterRequest request, CancellationToken cancellationToken)
    {
        var exists = await db.Users.AnyAsync(u => u.Email == request.Email, cancellationToken);
        if (exists)
        {
            return Conflict("Korisnik sa ovim emailom već postoji.");
        }

        var user = new AppUser
        {
            Id = Guid.NewGuid(),
            Email = request.Email,
            DisplayName = request.DisplayName,
            Role = UserRole.Driver,
            PasswordPlaceholder = request.Password
        };

        db.Users.Add(user);
        await db.SaveChangesAsync(cancellationToken);

        return Ok(ToResponse(user));
    }

    [HttpPost("login")]
    [ProducesResponseType(typeof(AuthResponse), StatusCodes.Status200OK)]
    public async Task<ActionResult<AuthResponse>> Login(LoginRequest request, CancellationToken cancellationToken)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == request.Email, cancellationToken);
        if (user is null || user.PasswordPlaceholder != request.Password)
        {
            return Unauthorized("Neispravni podaci za prijavu.");
        }

        return Ok(ToResponse(user));
    }

    private static AuthResponse ToResponse(AppUser user) =>
        new(user.Id, user.Email, user.DisplayName, user.Role, $"dev-token-{user.Id:N}");
}
