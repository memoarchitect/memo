# Messaging extension

<!-- layer-element-overview:start -->
[![All definitions in the messaging extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-messaging.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-messaging.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-messaging.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Payloads and delivery guarantees

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="messagingmessage"></span>[`MessagingMessage`](#messagingmessage) | A message payload with a stated message schema. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingmessage) |
| <span id="messagingdeliverykind"></span>[`MessagingDeliveryKind`](#messagingdeliverykind) | Delivery guarantees: atMostOnce, atLeastOnce or exactlyOnce. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingdeliverykind) |

### Communication endpoints and topic interfaces

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="messagingpublisher"></span>[`MessagingPublisher`](#messagingpublisher) | An output endpoint with a payload, topic reference, delivery guarantee and publication rate. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingpublisher) |
| <span id="messagingsubscriber"></span>[`MessagingSubscriber`](#messagingsubscriber) | An input endpoint with a payload, topic reference, delivery guarantee and loss behavior. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingsubscriber) |
| <span id="messagingtopicinterface"></span>[`MessagingTopicInterface`](#messagingtopicinterface) | An interface connecting a publisher to a subscriber with a message flow. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingtopicinterface) |

### Brokers

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="messagingbroker"></span>[`MessagingBroker`](#messagingbroker) | A message broker component with its product name and persistence setting. | [API](../../sysml-api/extensions/messaging/src/messaging_extension.md#messagingbroker) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the Messaging extension for communication through topics and message payloads. Publishers and subscribers are port definitions, messages are item definitions, and a topic interface connects the endpoints. The definitions do not assume a particular messaging protocol.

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

The publisher states `@MemoDirectionWords { :>> outWord = "publishes"; }` and the subscriber `inWord = "subscribes to"`, so a document about a component says it publishes or subscribes to a topic rather than sends or receives. A specialization that needs other words states its own.

Place publisher and subscriber ports on the software components that send and receive the messages. Connect the ports with `MessagingTopicInterface`; it defines a payload flow from publisher to subscriber. Use `MessagingBroker` only when the design includes a broker component.

## Record delivery behavior

Set `deliverySemantics` on each endpoint to `atMostOnce`, `atLeastOnce` or `exactlyOnce`. Record the publisher's `publishRateHz` with a frequency unit. Use the subscriber's `lossBehaviour` to explain what it does when a message is missing. These declarations record the intended communication behavior; a connection alone does not demonstrate that the deployed protocol meets it.
