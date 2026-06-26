using Microsoft.AspNetCore.Mvc;

namespace WeatherService.Controllers;

[ApiController]
[Route("[controller]")]
public class WeatherController(ILogger<WeatherController> logger) : ControllerBase
{
    private static readonly string[] Summaries =
    [
        "Sunny", "Cloudy", "Rainy", "Snowy", "Windy", "Stormy"
    ];

    [HttpGet]
    public IActionResult Get()
    {
        var forecast = new
        {
            Date = DateTime.Now.ToString("yyyy-MM-dd"),
            TemperatureC = Random.Shared.Next(-10, 35),
            Summary = Summaries[Random.Shared.Next(Summaries.Length)]
        };

        logger.LogInformation("Weather requested: {@Forecast}", forecast);

        return Ok(forecast);
    }
}