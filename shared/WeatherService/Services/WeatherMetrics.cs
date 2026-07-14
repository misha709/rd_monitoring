using System.Diagnostics.Metrics;

namespace WeatherService.Services;

public class WetherMetrics
{
    private readonly Counter<int> _weatherGet;

    public WetherMetrics(IMeterFactory meterFactory)
    {
        var meter = meterFactory.Create("WeatherService");
        _weatherGet = meter.CreateCounter<int>("weather_endpoint_calls", description: "Total number of calls to the weather endpoint");
    }

    public void WeatherEndpointCalled()
    {
        _weatherGet.Add(1);
    }
}