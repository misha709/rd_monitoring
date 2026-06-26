using Prometheus;
using Serilog;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddOpenApi();
// Loki logging
builder.Host.UseSerilog((context, services, configuration) =>
{
    configuration
        .ReadFrom.Configuration(context.Configuration)
        .ReadFrom.Services(services)
        .Enrich.FromLogContext()
        .WriteTo.Console();
});


// Prometheus metrics
// Push metrics to PushGateway (if you want to use MetricPusher)
// var pusher = new MetricPusher(new MetricPusherOptions
// {
//     Endpoint = "http://your-pushgateway:9091/metrics",
//     Job = "demoapp",
//     Instance = Environment.MachineName,
//     IntervalMilliseconds = 1000
// });
// pusher.Start();
builder.Services.AddControllers();
var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();

app.UseRouting();
app.UseHttpMetrics(); // Prometheus middleware
app.UseAuthorization();

app.MapControllers();
app.MapMetrics(); // expose /metrics endpoint
app.MapGet("/", () => "Weather Service");

app.Run();