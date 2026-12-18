// Opt-in messaging vocabulary, technology-neutral across DDS, MQTT, AMQP, and
// Kafka. Specializes native MEMO item, port, and interface families;
// publication and subscription are expressed by port direction plus native
// flows/messages. Import explicitly (`public import memo_middleware_messaging::*;`
// or `public import memo::middleware::messaging::*;`) when a project models
// publish/subscribe channels.
package memo_middleware_messaging {
    @memo_core_common::MemoIdentity { :>> label = "Messaging"; }

    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_architecture_implementation_software_interfaces::*;
    private import memo_architecture_implementation_software_structure::*;
    private import memo_architecture_implementation_software_runtime::*;

    // What a broker guarantees about each message. Safety-relevant: an alarm
    // published at-most-once can be silently dropped, and an at-least-once
    // command can be applied twice.
    enum def MessagingDeliveryKind {
        enum atMostOnce;
        enum atLeastOnce;
        enum exactlyOnce;
    }

    // Message/payload definition: the wire format. A named topic is an item
    // usage of a concrete message definition; the definition states the schema,
    // while the usage supplies the deployed topic identity.
    //
    // A message is not information, so it does not specialize DataItem: it is
    // a thing exchanged at a software boundary, an InterfaceItem. It carries no
    // meaning of its own: which information a topic carries comes from the data
    // flow allocated to it, and which field holds which part of that information
    // from a `MessageMapping`.
    item def MessagingMessage specializes InterfaceItem {
        @MemoIdentity { :>> label = "Messaging message"; }
        attribute messageSchema : String;
        attribute schemaIdentifier : String;
        attribute schemaVersion : String;
    }

    // Endpoint roles. Direction is native on both the port's payload feature
    // and the port usage placed on a component. The shared `topic` reference
    // points every endpoint at the same named item usage.
    port def MessagingPublisher specializes SoftwarePort {
        @MemoIdentity { :>> label = "Messaging publisher"; }
        @MemoDirectionWords { :>> outWord = "publishes"; }
        out item payload : MessagingMessage;
        ref item topic : MessagingMessage;
        attribute deliverySemantics : MessagingDeliveryKind;
        attribute publishRateHz : FrequencyValue;
    }

    port def MessagingSubscriber specializes SoftwarePort {
        @MemoIdentity { :>> label = "Messaging subscriber"; }
        @MemoDirectionWords { :>> inWord = "subscribes to"; }
        in item payload : MessagingMessage;
        ref item topic : MessagingMessage;
        attribute deliverySemantics : MessagingDeliveryKind;
        attribute lossBehaviour : String;
    }

    interface def MessagingTopicInterface specializes SoftwareInterface {
        @MemoIdentity { :>> label = "Messaging topic interface"; }
        end publisher : MessagingPublisher :>> source;
        end subscriber : MessagingSubscriber :>> target;
        flow messagingMessageFlow of MessagingMessage from publisher.payload to subscriber.payload;
    }

    // Which field of a message holds which part of some information. One
    // mapping per pair of information type and message type: every topic of
    // that message type that carries that information reuses it, so the
    // meaning of a field is stated once and not per port, per topic or per hop.
    //
    // A field maps to whatever level it holds: a leaf value, a part, or the
    // whole information. A message may hold only some of the information (the
    // rest is visibly not on that wire), and one message may hold fields from
    // several parts.
    //
    //     occurrence def TrackingInPoseMsg :> MessageMapping {
    //         item :>> information : TrackingData;
    //         item :>> wire : PoseStampedMsg;
    //         bind information.tipPose.position.x = wire.pose.position.x;
    //         bind information.tipPose.orientation = wire.pose.orientation;
    //         bind information.measuredNs = wire.header.stampNs;
    //     }
    abstract occurrence def MessageMapping specializes MemoElement {
        @MemoIdentity { :>> label = "Message mapping"; }
        item information : DataItem;
        // `wire`, not `message`: `message` is a reserved word in SysML v2.
        item wire : MessagingMessage;
    }

    part def MessagingBroker specializes SoftwareComponent {
        @MemoIdentity { :>> label = "Messaging broker"; }
        attribute brokerProduct : String;
        attribute persistenceEnabled : Boolean;
    }
}
