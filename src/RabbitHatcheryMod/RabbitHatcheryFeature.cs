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
    private bool _hasLoggedMissingLayoutGroup;
    private bool _hasLoggedMissingStorage;
    private bool _hasLoggedInvalidLeafItemId;
    private bool _hasLoggedMissingItemInstanceManager;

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
            var setStorageMethod = AccessTools.Method(
                typeof(InWorldLayoutItemGroup),
                nameof(InWorldLayoutItemGroup.SetStorage),
                new[] { typeof(StructureStorage) });

            if (setStorageMethod is null)
            {
                throw new MissingMethodException(
                    typeof(InWorldLayoutItemGroup).FullName,
                    nameof(InWorldLayoutItemGroup.SetStorage));
            }

            var postfix = new HarmonyMethod(
                typeof(RabbitHutchFoodStoragePatch),
                nameof(RabbitHutchFoodStoragePatch.Postfix));

            _activeFeature = this;
            harmony.Patch(setStorageMethod, postfix: postfix);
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

    internal static void RouteStorageAssigned(InWorldLayoutItemGroup? layoutGroup, StructureStorage? storage)
    {
        _activeFeature?.TryApplyCapacity(layoutGroup, storage);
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

    private void TryApplyCapacity(InWorldLayoutItemGroup? layoutGroup, StructureStorage? storage)
    {
        if (layoutGroup == null)
        {
            LogMissingLayoutGroup();
            return;
        }

        if (storage == null)
        {
            LogMissingStorage();
            return;
        }

        var breedingStructure = layoutGroup.GetComponentInParent<BreedingStructure>();

        if (breedingStructure == null || breedingStructure._foodStorage != layoutGroup)
        {
            return;
        }

        var leafItemId = layoutGroup.ItemId;
        var itemInstanceManager = storage.ItemInstanceManager;

        if (leafItemId <= 0)
        {
            LogInvalidLeafItemId(leafItemId);
            return;
        }

        if (itemInstanceManager == null)
        {
            LogMissingItemInstanceManager();
            return;
        }

        itemInstanceManager.SetItemMaxCount(leafItemId, LeafCapacity);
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

    private void LogMissingLayoutGroup()
    {
        if (_hasLoggedMissingLayoutGroup)
        {
            return;
        }

        _hasLoggedMissingLayoutGroup = true;
        _log("Rabbit Hutch food leaf capacity was not applied because the layout group is unavailable.");
    }

    private void LogMissingStorage()
    {
        if (_hasLoggedMissingStorage)
        {
            return;
        }

        _hasLoggedMissingStorage = true;
        _log("Rabbit Hutch food leaf capacity was not applied because the storage is unavailable.");
    }

    private void LogInvalidLeafItemId(int leafItemId)
    {
        if (_hasLoggedInvalidLeafItemId)
        {
            return;
        }

        _hasLoggedInvalidLeafItemId = true;
        _log($"Rabbit Hutch food leaf capacity was not applied because the leaf item ID is invalid ({leafItemId}).");
    }

    private void LogMissingItemInstanceManager()
    {
        if (_hasLoggedMissingItemInstanceManager)
        {
            return;
        }

        _hasLoggedMissingItemInstanceManager = true;
        _log("Rabbit Hutch food leaf capacity was not applied because the item instance manager is unavailable.");
    }
}
