var builder = WebApplication.CreateBuilder(args);

// TODO: registracija servisa iz Application / Infrastructure
builder.Services.AddOpenApi();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

// TODO: mapirati API endpointi (controllers ili minimal APIs)

app.Run();
