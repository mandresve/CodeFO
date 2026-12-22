using CommunityToolkit.Mvvm.ComponentModel;

namespace App;

/// <summary>What the main window shows and does, without knowing how it looks.</summary>
public partial class MainViewModel : ObservableObject
{
    [ObservableProperty]
    public partial string Title { get; set; } = Core.Info.Name;
}
