import { InternalShell } from "../../../components/shells";
import { DeliveryTrackingPanel } from "../../../components/delivery-widgets";
import { PageHeader } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function InternalDeliveriesPage() {
  const data = await loadPortalData();
  return (
    <InternalShell section="Deliveries">
      <PageHeader
        title="Deliveries"
        description="Track official document packages and reconciliation state."
      />
      <DeliveryTrackingPanel events={data.deliveryEvents} order={data.deliveryOrder} />
    </InternalShell>
  );
}
