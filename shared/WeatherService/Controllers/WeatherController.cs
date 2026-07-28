using Microsoft.AspNetCore.Mvc;
using WeatherService.Services;

namespace WeatherService.Controllers;

[ApiController]
[Route("[controller]")]
public class WeatherController(ILogger<WeatherController> logger, WetherMetrics metrics) : ControllerBase
{
    private const int MaxDurationSeconds = 300;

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
        
        if (throwError)
        {
            throw new Exception("Simulated error");
        }
        
        var forecast = new
        {
            Date = DateTime.Now.ToString("yyyy-MM-dd"),
            TemperatureC = Random.Shared.Next(-10, 35),
            Summary = Summaries[Random.Shared.Next(Summaries.Length)]
        };

        logger.LogInformation("Weather requested with counter: {@Forecast}", forecast);

        return Ok(forecast);
    }

    [HttpGet("cpu-load")]
    public IActionResult CpuLoad([FromQuery] int durationSeconds = 10, [FromQuery] int threads = 0)
    {
        if (durationSeconds < 1 || durationSeconds > MaxDurationSeconds)
        {
            return BadRequest($"durationSeconds must be between 1 and {MaxDurationSeconds}");
        }

        var maxThreads = Environment.ProcessorCount;
        var workers = threads <= 0 ? maxThreads : Math.Min(threads, maxThreads);
        var endTime = DateTime.UtcNow.AddSeconds(durationSeconds);

        Parallel.For(0, workers, _ =>
        {
            double acc = 0;

            while (DateTime.UtcNow < endTime)
            {
                // Keep CPUs busy with floating-point work to generate sustained load.
                acc += Math.Sqrt(Random.Shared.NextDouble() * 1000);

                if (acc > 1_000_000)
                {
                    acc = 0;
                }
            }
        });

        logger.LogInformation("CPU load test completed. Duration: {DurationSeconds}s, Threads: {Threads}", durationSeconds, workers);

        return Ok(new
        {
            Message = "CPU load generated",
            DurationSeconds = durationSeconds,
            Threads = workers
        });
    }
}