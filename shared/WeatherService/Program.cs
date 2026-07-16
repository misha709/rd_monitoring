using Prometheus;
using Serilog;
using WeatherService.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddOpenApi();

builder.Host.UseSerilog((context, services, configuration) =>
{
    configuration
        .ReadFrom.Configuration(context.Configuration)
        .ReadFrom.Services(services)
        .Enrich.FromLogContext()
        .WriteTo.Console();
});

builder.Services.AddSingleton<WetherMetrics>();
builder.Services.AddControllers();
var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();

app.UseRouting();
app.UseHttpMetrics();
app.UseAuthorization();

app.MapControllers();
app.MapMetrics(); // expose /metrics endpoint
app.MapGet("/", () => "Weather Service");

app.Run();