using Sons.Inventory;

namespace RabbitHatcheryMod.Patches;

internal static class RabbitHutchFoodRefreshItemsPatch
{
    internal static void Prefix(InWorldLayoutItemGroup __instance)
    {
        try
        {
            RabbitHatcheryFeature.RouteCapacityCheck(__instance);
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
