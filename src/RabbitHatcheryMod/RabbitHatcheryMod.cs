using SonsSdk;

namespace RabbitHatcheryMod;

public sealed class RabbitHatcheryMod : SonsMod
{
    protected override void OnInitializeMod()
    {
        Log("Rabbit Hatchery Mod loaded.");
    }

    protected override void OnDeinitializeMod()
    {
        Log("Rabbit Hatchery Mod unloaded.");
    }
}
