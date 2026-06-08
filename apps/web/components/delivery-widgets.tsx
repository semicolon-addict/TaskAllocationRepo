import { formatDate, statusTone } from "../lib/status";
import type { DeliveryOrder, TimelineEvent } from "../lib/types";
import { StatusBadge } from "./ui";

export function ShipmentProgress({ order }: { order: DeliveryOrder }) {
  return (
    <ol className="shipment-progress" aria-label="Shipment progress">
      {order.progress.map((step, index) => (
        <li className={`shipment-step-${statusTone(step.status)}`} key={step.id}>
          <span className="progress-node">{index + 1}</span>
          <div>
            <strong>{step.label}</strong>
            <StatusBadge status={step.status} />
            <p>{step.detail}</p>
          </div>
        </li>
      ))}
    </ol>
  );
}

export function DeliveryTrackingPanel({
  order,
  events,
  employeeView = false,
  compact = false,
}: {
  order: DeliveryOrder;
  events: TimelineEvent[];
  employeeView?: boolean;
  compact?: boolean;
}) {
  return (
    <section className={compact ? "delivery-panel delivery-panel-compact" : "delivery-panel"}>
      <header className="delivery-track-header">
        <p>Shipment Track</p>
        <strong>Order tracking: {order.orderNumber}</strong>
        <dl>
          <div>
            <dt>Shipped via</dt>
            <dd>{employeeView ? "Protected courier" : order.provider}</dd>
          </div>
          <div>
            <dt>Status</dt>
            <dd>{order.currentStatus}</dd>
          </div>
          <div>
            <dt>Expected date</dt>
            <dd>{formatDate(order.expectedDelivery)}</dd>
          </div>
        </dl>
      </header>

      <ShipmentProgress order={order} />

      <div className="delivery-receipt">
        <section
          className="delivery-details delivery-recipient"
          aria-labelledby="delivery-details-title"
        >
          <h3 id="delivery-details-title">Order details</h3>
          <dl className="detail-list">
            <div>
              <dt>Recipient</dt>
              <dd>{order.recipientName}</dd>
            </div>
            <div>
              <dt>Contact</dt>
              <dd>{order.maskedPhone}</dd>
            </div>
            <div>
              <dt>Address</dt>
              <dd>{order.maskedAddress}</dd>
            </div>
            <div>
              <dt>Package seal</dt>
              <dd>{order.packageSeal}</dd>
            </div>
            <div>
              <dt>Proof</dt>
              <dd>{order.proofStatus}</dd>
            </div>
            {!employeeView ? (
              <div>
                <dt>Tracking</dt>
                <dd>
                  {order.provider} / {order.awb}
                </dd>
              </div>
            ) : null}
          </dl>
        </section>

        <section
          className="delivery-details delivery-current"
          aria-labelledby="delivery-history-title"
        >
          <div>
            <p className="eyebrow">Tracking No.</p>
            <strong>{employeeView ? order.caseNumber : order.awb}</strong>
          </div>
          <div className="delivery-current-status">
            <span>Your order is</span>
            <h3>{order.currentStatus}</h3>
            <StatusBadge status={order.currentStatus} />
            <p>{order.statusDetail}</p>
          </div>
          <div className="delivery-safe-actions" aria-label="Delivery support actions">
            <button className="button secondary" type="button">
              Report issue
            </button>
            <button className="button secondary" type="button">
              Contact support
            </button>
          </div>
          <h3 id="delivery-history-title">Tracking history</h3>
          <ol className="timeline delivery-history" aria-label="Delivery progress">
            {events.map((event) => (
              <li key={event.id}>
                <StatusBadge status={event.status} />
                <div>
                  <strong>{event.title}</strong>
                  {event.isNew ? <span className="new-marker">New</span> : null}
                  <p>{event.detail}</p>
                  <time dateTime={event.occurredAt}>{formatDate(event.occurredAt)}</time>
                </div>
              </li>
            ))}
          </ol>
        </section>
      </div>
    </section>
  );
}
