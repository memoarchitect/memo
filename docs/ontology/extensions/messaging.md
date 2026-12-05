# Messaging extension

Use the Messaging extension for communication through topics and message payloads. Publishers and subscribers are port definitions, messages are item definitions, and a topic interface connects the endpoints. The definitions do not assume a particular messaging protocol.

## Elements added by this extension

### Values

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="messagingdeliverykind"></span>[`MessagingDeliveryKind`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingdeliverykind) | Native SysML | Delivery guarantees: atMostOnce, atLeastOnce or exactlyOnce. |

### Messages

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="messagingmessage"></span>[`MessagingMessage`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingmessage) | `DataItem` | A message payload with a stated message schema. |

### Ports

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="messagingpublisher"></span>[`MessagingPublisher`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingpublisher) | `SoftwarePort` | An output endpoint with a payload, topic reference, delivery guarantee and publication rate. |
| <span id="messagingsubscriber"></span>[`MessagingSubscriber`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingsubscriber) | `SoftwarePort` | An input endpoint with a payload, topic reference, delivery guarantee and loss behavior. |

### Interfaces

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="messagingtopicinterface"></span>[`MessagingTopicInterface`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingtopicinterface) | `SoftwareInterface` | An interface connecting a publisher to a subscriber with a message flow. |

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="messagingbroker"></span>[`MessagingBroker`](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingbroker) | `SoftwareComponent` | A message broker component with its product name and persistence setting. |

## Import the extension

Use the public package `memo_extension_messaging`. Its source is in `extensions/messaging/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Describe the payload before the endpoints

Declare a specialization of `MessagingMessage` for the payload schema. Use that type for the shared topic item. A publisher and subscriber refer to that same item through their `topic` features. A publisher has an outgoing payload; a subscriber has an incoming payload.

```sysml
package observation_messages {
    public import memo_extension_messaging::*;
    item def ObservationMessage specializes MessagingMessage {
        attribute :>> messageSchema = "observation-v1";
    }
    item observations : ObservationMessage;
}
```

Place publisher and subscriber ports on the software components that send and receive the messages. Connect the ports with `MessagingTopicInterface`; it defines a payload flow from publisher to subscriber. Use `MessagingBroker` only when the design includes a broker component.

## Record delivery behavior

Set `deliverySemantics` on each endpoint to `atMostOnce`, `atLeastOnce` or `exactlyOnce`. Record the publisher's `publishRateHz` with a frequency unit. Use the subscriber's `lossBehaviour` to explain what it does when a message is missing. These declarations record the intended communication behavior; a connection alone does not demonstrate that the deployed protocol meets it.
