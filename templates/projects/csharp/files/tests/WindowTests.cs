using App;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Headless;
using Avalonia.Headless.XUnit;
using Xunit;

[assembly: AvaloniaTestApplication(typeof(Tests.TestApp))]

namespace Tests;

/// <summary>The application without a screen: windows are real, and drawn nowhere.</summary>
public static class TestApp
{
    public static AppBuilder BuildAvaloniaApp() => AppBuilder.Configure<App.Application>().UseHeadless(new AvaloniaHeadlessPlatformOptions());
}

public class WindowTests
{
    [AvaloniaFact]
    public void The_window_shows_its_name()
    {
        var window = new MainWindow { DataContext = new MainViewModel() };
        window.Show();

        Assert.Equal("@NAME@", window.Title);
        Assert.Equal("@NAME@", window.FindControl<TextBlock>("Heading")?.Text);
    }
}
