package memo_core_enumerations_implementation {
    private import ScalarValues::*;

    // How a physical interface encodes what it carries. InterfaceKind says
    // WHAT crosses (data, control, power); this says HOW the signal is
    // represented, which decides what has to be specified about it:
    enum def SignalingKind {
        doc /* Continuous value: the quantity IS the information (a 0.5-4.5 V
             * sensor output, a 4-20 mA loop). Needs a range, accuracy and
             * noise bound. */
        enum analog;
        doc /* Encoded symbols: the information is bits, serial or parallel,
             * framed by a protocol (SPI, CAN, Ethernet). Needs a protocol,
             * a bit rate and a logic level. */
        enum digital;
        doc /* One level means one of two states (a switch contact, an
             * enable line). Needs a logic level and a debounce, not a
             * protocol. */
        enum discrete;
        doc /* The information is in the timing of edges: PWM duty, step and
             * direction, frequency output. Needs a frequency range and a
             * resolution. */
        enum pulse;
        doc /* Power transfer, not signalling: the quantity is delivered for
             * its energy. Needs a rating, not a protocol. */
        enum powerTransfer;
    }
    // The physical medium a hardware connection runs over.
    enum def PhysicalMediumKind {
        enum electrical;
        enum fluidic;
        enum pneumatic;
        enum mechanical;
        enum optical;
        enum acoustic;
        enum thermal;
        enum radioFrequency;
    }
    // AADL (SAE AS5506) port category. Distinct from InterfaceKind, which says
    // WHAT crosses a port; this says HOW it is delivered, and the difference is
    // safety-relevant: when a deadline is missed a `data` port overwrites the
    // last sample and loses it, while an `event` or `eventData` port queues,
    // and a queue that outgrows its bound is a different failure with a
    // different mitigation. MEMO carried the distinction on items and not on
    // ports, so neither failure could be argued about at the boundary where it
    // happens.
    enum def PortCategoryKind {
        doc /* Sampled. The reader sees the most recent value; a missed
             * deadline drops a sample and never blocks. */
        enum data;
        doc /* Queued signal with no payload. A missed deadline grows the
             * queue; overflow is the failure to bound.
             *
             * Quoted because `event` is reserved in SysML v2 — the same
             * treatment GovernKind's `'use'` already gets. AADL's word is kept
             * rather than paraphrased to `queued`: it is the term the standard
             * and every AADL tool use, and a renamed one would not survive a
             * round trip. */
        enum 'event';
        doc /* Queued signal carrying a payload — the queueing semantics of
             * `event` with the value of `data`. */
        enum eventData;
    }
    enum def ComplexityKind {
        enum low;
        enum medium;
        enum high;
        enum complex;
    }
    enum def InterfaceItemKind {
        enum data;
        enum command;
        enum signal;
        enum 'event';
        enum material;
        enum energy;
        enum fluid;
        enum mechanicalForce;
    }
}
