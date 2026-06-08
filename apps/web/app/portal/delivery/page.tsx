import { FormerShell } from "../../../components/shells";
import { DeliveryTrackingPanel } from "../../../components/delivery-widgets";
import { PageHeader } from "../../../components/ui";
import { loadPortalData } from "../../../lib/api";

export default async function PortalDeliveryPage() {
  const data = await loadPortalData();
  return (
    <FormerShell section="Delivery">
      <PageHeader
        title="Delivery tracking"
        description="Track official document package progress with safe, canonical statuses."
      />
      <DeliveryTrackingPanel employeeView events={data.deliveryEvents} order={data.deliveryOrder} />
    </FormerShell>
  );
}
