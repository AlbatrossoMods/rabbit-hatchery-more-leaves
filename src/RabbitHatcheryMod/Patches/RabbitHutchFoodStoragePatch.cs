using Sons.Inventory;

namespace RabbitHatcheryMod.Patches;

internal static class RabbitHutchFoodStoragePatch
{
    internal static void Postfix(InWorldLayoutItemGroup __instance, StructureStorage storage)
    {
        try
        {
            RabbitHatcheryFeature.RouteStorageAssigned(__instance, storage);
        }
        catch (Exception exception)
        {
            try
            {
                RabbitHatcheryFeature.ReportPatchFailure(exception);
            }
            catch
            {
            }
        }
    }
}
