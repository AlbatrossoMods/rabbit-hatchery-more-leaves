using HarmonyLib;
using RabbitHatcheryMod.Patches;
using Sons.Gameplay.Breeding;
using Sons.Inventory;

namespace RabbitHatcheryMod;

public sealed class RabbitHatcheryFeature
{
    internal const int LeafCapacity = 500;

    private const string HarmonyId = "RabbitHatcheryMod.FoodCapacity";

    private static RabbitHatcheryFeature? _activeFeature;

    private readonly Action<string> _log;
    private HarmonyLib.Harmony? _harmony;
    private bool _isEnabled;
    private bool _hasLoggedPatchFailure;
    private bool _hasLoggedCapacityApplication;

    public RabbitHatcheryFeature(Action<string> log)
    {
        _log = log ?? throw new ArgumentNullException(nameof(log));
    }

    public void Enable()
    {
        if (_isEnabled)
        {
            return;
        }

        HarmonyLib.Harmony? harmony = null;

        try
        {
            harmony = new HarmonyLib.Harmony(HarmonyId);
            var refreshItemsMethod = AccessTools.Method(
                typeof(InWorldLayoutItemGroup),
                nameof(InWorldLayoutItemGroup.RefreshItems),
                Type.EmptyTypes);

            if (refreshItemsMethod is null)
            {
                throw new MissingMethodException(
                    typeof(InWorldLayoutItemGroup).FullName,
                    nameof(InWorldLayoutItemGroup.RefreshItems));
            }

            var refreshItemsPrefix = new HarmonyMethod(
                typeof(RabbitHutchFoodRefreshItemsPatch),
                nameof(RabbitHutchFoodRefreshItemsPatch.Prefix));

            _activeFeature = this;
            harmony.Patch(refreshItemsMethod, prefix: refreshItemsPrefix);
            _harmony = harmony;
            _isEnabled = true;
        }
        catch
        {
            try
            {
                harmony?.UnpatchSelf();
            }
            catch
            {
                _harmony = harmony;
                _isEnabled = true;
                throw;
            }

            if (ReferenceEquals(_activeFeature, this))
            {
                _activeFeature = null;
            }

            throw;
        }
    }

    public void Disable()
    {
        if (!_isEnabled || _harmony is null)
        {
            return;
        }

        _harmony.UnpatchSelf();
        _harmony = null;

        if (ReferenceEquals(_activeFeature, this))
        {
            _activeFeature = null;
        }

        _isEnabled = false;
    }

    internal static void RouteCapacityCheck(InWorldLayoutItemGroup? layoutGroup)
    {
        _activeFeature?.TryApplyCapacity(layoutGroup);
    }

    internal static void ReportPatchFailure(Exception exception)
    {
        try
        {
            _activeFeature?.LogPatchFailure(exception);
        }
        catch
        {
        }
    }

    private void TryApplyCapacity(InWorldLayoutItemGroup? layoutGroup)
    {
        if (layoutGroup == null || layoutGroup.ItemId <= 0)
        {
            return;
        }

        var breedingStructure = layoutGroup.GetComponentInParent<BreedingStructure>();

        if (breedingStructure == null || breedingStructure._foodStorage != layoutGroup)
        {
            return;
        }

        layoutGroup._maxAmount = LeafCapacity;
        layoutGroup.Storage?.ItemInstanceManager?.SetItemMaxCount(layoutGroup.ItemId, LeafCapacity);
        LogCapacityApplication();
    }

    private void LogPatchFailure(Exception exception)
    {
        try
        {
            if (_hasLoggedPatchFailure)
            {
                return;
            }

            _hasLoggedPatchFailure = true;
            _log($"Rabbit Hutch food storage patch failed: {exception}");
        }
        catch
        {
        }
    }

    private void LogCapacityApplication()
    {
        if (_hasLoggedCapacityApplication)
        {
            return;
        }

        _hasLoggedCapacityApplication = true;
        _log($"Rabbit Hutch food leaf capacity set to {LeafCapacity}.");
    }
}
