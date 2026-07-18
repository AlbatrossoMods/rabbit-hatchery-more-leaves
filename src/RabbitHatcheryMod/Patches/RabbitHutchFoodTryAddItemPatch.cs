using Sons.Inventory;

namespace RabbitHatcheryMod.Patches;

internal static class RabbitHutchFoodTryAddItemPatch
{
    internal static void Prefix(InWorldLayoutItemGroup __instance, int itemId)
    {
        try
        {
            RabbitHatcheryFeature.RouteTryAddItem(__instance, itemId);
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
