using SonsSdk;

namespace RabbitHatcheryMod;

public sealed class RabbitHatcheryMod : SonsMod
{
    private readonly RabbitHatcheryFeature _rabbitHatcheryFeature;

    public RabbitHatcheryMod()
    {
        _rabbitHatcheryFeature = new RabbitHatcheryFeature(Log);
    }

    protected override void OnInitializeMod()
    {
        Log("Rabbit Hatchery More Leaves loaded.");
    }

    protected override void OnSdkInitialized()
    {
        try
        {
            _rabbitHatcheryFeature.Enable();
            Log("Rabbit Hatchery More Leaves food capacity feature enabled.");
        }
        catch (Exception exception)
        {
            Log($"Rabbit Hatchery More Leaves food capacity feature could not be enabled: {exception}");
        }
    }

    protected override void OnDeinitializeMod()
    {
        try
        {
            _rabbitHatcheryFeature.Disable();
        }
        catch (Exception exception)
        {
            Log($"Rabbit Hatchery More Leaves food capacity feature could not be disabled: {exception}");
            return;
        }

        Log("Rabbit Hatchery More Leaves unloaded.");
    }
}
