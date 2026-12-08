using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace GorivoBA.Infrastructure.Persistence;

public sealed class AppDbContextFactory : IDesignTimeDbContextFactory<AppDbContext>
{
    public AppDbContext CreateDbContext(string[] args)
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            // dotnet ef koristi ovaj string (ne appsettings). Port 5433 = Docker, jer 5432 zauzima lokalni PostgreSQL.
            .UseNpgsql("Host=localhost;Port=5433;Database=gorivoba;Username=gorivoba;Password=gorivoba")
            .Options;

        return new AppDbContext(options);
    }
}
