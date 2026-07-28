using Microsoft.AspNetCore.Mvc;
using WeatherService.Services;

namespace WeatherService.Controllers;

[ApiController]
[Route("[controller]")]
public class WeatherController(ILogger<WeatherController> logger, WetherMetrics metrics) : ControllerBase
{
    private static readonly string[] Summaries =
    [
        "Sunny", "Cloudy", "Rainy", "Snowy", "Windy", "Stormy"
    ];

    [HttpGet]
    public IActionResult Get(bool throwError = false)
    {
        if (throwError)
        {
            throw new Exception("Simulated error");
        }

        metrics.WeatherEndpointCalled(); // Increment the Prometheus counter for the weather endpoint
        
        var forecast = new
        {
            Date = DateTime.Now.ToString("yyyy-MM-dd"),
            TemperatureC = Random.Shared.Next(-10, 35),
            Summary = Summaries[Random.Shared.Next(Summaries.Length)]
        };

        logger.LogInformation("Weather requested with counter: {@Forecast}", forecast);

        return Ok(forecast);
    }
}