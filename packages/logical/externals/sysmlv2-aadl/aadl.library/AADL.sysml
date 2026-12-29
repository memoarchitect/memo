/* SysML v2 Domain Library for AADL:
 * references:
 * SAE AS-5506D AADL 2.3 chapters 4 to 10
 * OMG SysML 2.0 formal/2025-09-03 */

standard library package AADL {

	// Give visibility to all AADL standard property sets enum values with a single import of AADL::*
	public import AADL_Project::*;
	public import Deployment_Properties::*;
	public import Thread_Properties::*;
	public import Timing_Properties::*;
	public import Communication_Properties::*;
	public import Memory_Properties::*;
	public import Programming_Properties::*;
	public import Data_Model::*;
	public import Behavior_Properties::*;

	// SysMLv2 libraries
	private import Actions::*;
	private import Flows::*;
	private import Interfaces::BinaryInterface;

	enum def ComponentCategory {
		enum Abstract;
		enum Bus;
		enum Data;
		enum Device;
		enum Memory;
		enum Process;
		enum Processor;
		enum System;
		enum Subprogram;
		enum SubprogramGroup;
		enum Thread;
		enum ThreadGroup;
		enum VirtualProcessor;
		enum VirtualBus;
	}

	abstract part def Component {
		attribute category : ComponentCategory;
 	}

	// PD: redefining an Abstract into a concrete category generates dupplicate declarations
	part def Abstract :> Component {
		// doc AADL_Doc /* Abstract component, see AADLv2.3 (4.6) */

		// attribute :>> category default ComponentCategory::Abstract;
	}

	part def Bus :> Component {
		doc AADL_Doc /* Bus component, see AADLv2.3 (6.4) */

		attribute :>> category = ComponentCategory::Bus;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Access_Right : Memory_Properties::Access_Right default new Memory_Properties::Access_Right(Read_Write);
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Hardware_Description_Source_Text : Programming_Properties::Hardware_Description_Source_Text;
		attribute Hardware_Source_Language : Programming_Properties::Hardware_Source_Language;
		attribute Latency : Communication_Properties::Latency;
		attribute Period : Timing_Properties::Period;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Transmission_Time : Communication_Properties::Transmission_Time;
		attribute Transmission_Type : Communication_Properties::Transmission_Type;
	}

	// Rationale for Data (after discussion with BRL and Pierre)
	// in AADL,
	// 1. a Data has an structural meaning: it uses memory resources, that
	// in turns "cost" CPU time, bandwidth, etc. This is typically inferred from attributes
	// 2. A data also has semantics that can be leveraged for computation, hence an item/attribute
	// Remember that a part usage *is * an item usage, so it is perfectly fine to use Data for data ports.
	part def Data :> Component {
		doc AADL_Doc /* Data component, see AADLv2.3 (5.1) */

		attribute :>> category = ComponentCategory::Data;

		attribute Access_Right : Memory_Properties::Access_Right default new Memory_Properties::Access_Right(Read_Write);
		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Concurrency_Control_Protocol : Thread_Properties::Concurrency_Control_Protocol;
	    attribute Data_Size : Memory_Properties::Data_Size;
	    attribute Period : Timing_Properties::Period;
		attribute Priority : Thread_Properties::Priority;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
        attribute Type_Source_Name : Programming_Properties::Type_Source_Name;

		attribute value: Base::DataValue;
	}

	part def Device :> Component {
		doc AADL_Doc /* Device component, see AADLv2.3 (6.6) */

		attribute :>> category = ComponentCategory::Device;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Compute_Execution_Time : Timing_Properties::Compute_Execution_Time;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deadline : Timing_Properties::Deadline;
		attribute Dispatch_Protocol : Thread_Properties::Dispatch_Protocol;
		attribute Hardware_Description_Source_Text : Programming_Properties::Hardware_Description_Source_Text;
		attribute Hardware_Source_Language : Programming_Properties::Hardware_Source_Language;
		attribute Latency : Communication_Properties::Latency;
		attribute Period : Timing_Properties::Period;
		attribute Priority : Thread_Properties::Priority;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Stack_Size : Memory_Properties::Stack_Size;
	}

	part def Memory :> Component {
		doc AADL_Doc /* Memory component, see AADLv2.3 (6.3) */

		attribute :>> category = ComponentCategory::Memory;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Hardware_Description_Source_Text : Programming_Properties::Hardware_Description_Source_Text;
		attribute Hardware_Source_Language : Programming_Properties::Hardware_Source_Language;
		attribute Latency : Communication_Properties::Latency;
		attribute Memory_Protocol : Deployment_Properties::Memory_Protocol default new Deployment_Properties::Memory_Protocol (Deployment_Properties::Read_Write);
		attribute Memory_Size : Memory_Properties::Memory_Size;
		attribute Read_Time : Memory_Properties::Read_Time;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Word_Size : Memory_Properties::Word_Size;
	}

	part def Process :> Component {
		doc AADL_Doc /* Process component, see AADLv2.3 (5.6) */
		attribute :>> category = ComponentCategory::Process;

		// attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default Abort;
		attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default new Thread_Properties::Active_Thread_Handling_Protocol(AADL_Project::Abort);
		// attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default Flush;
		attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Queue_Handling_Protocol default new Thread_Properties::Active_Thread_Queue_Handling_Protocol(Thread_Properties::Flush);
		// attribute Deactivation_Policy : Thread_Properties::Deactivation_Policy default Inactive;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deactivation_Policy : Thread_Properties::Deactivation_Policy default new Thread_Properties::Deactivation_Policy (Thread_Properties::Inactive);
		attribute Deadline : Timing_Properties::Deadline;
		attribute Load_Deadline : Timing_Properties::Load_Deadline;
		attribute Load_Time : Timing_Properties::Load_Time;
		attribute Period : Timing_Properties::Period;
		attribute Priority : Thread_Properties::Priority;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		// attribute Runtime_Protection : Thread_Properties::Runtime_Protection default true;
		attribute Runtime_Protection : Thread_Properties::Runtime_Protection default new Thread_Properties::Runtime_Protection (true);
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Startup_Deadline : Timing_Properties::Startup_Deadline;
		attribute Startup_Execution_Time : Timing_Properties::Startup_Execution_Time;
		attribute Time_Slot : Thread_Properties::Time_Slot;
	}

	part def Processor :> Component {
		doc AADL_Doc /* Processor component, see AADLv2.3 (6.1) */
		attribute :>> category = ComponentCategory::Processor;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Assign_Time : Memory_Properties::Assign_Time;
		attribute Clock_Jitter : Timing_Properties::Clock_Jitter;
		attribute Clock_Period : Timing_Properties::Clock_Period;
		attribute Clock_Period_Range : Timing_Properties::Clock_Period_Range;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deactivation_Policy : Thread_Properties::Deactivation_Policy default new Thread_Properties::Deactivation_Policy (Thread_Properties::Inactive);
		attribute Frame_Period : Timing_Properties::Frame_Period;
		attribute Hardware_Description_Source_Text : Programming_Properties::Hardware_Description_Source_Text;
		attribute Hardware_Source_Language : Programming_Properties::Hardware_Source_Language;
		attribute Latency : Communication_Properties::Latency;
		attribute Memory_Size : Memory_Properties::Memory_Size;
		attribute Preemptive_Scheduler : Deployment_Properties::Preemptive_Scheduler;
		attribute Process_Swap_Execution_Time : Timing_Properties::Process_Swap_Execution_Time;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Runtime_Protection_Support : Deployment_Properties::Runtime_Protection_Support;
		attribute Scheduler_Quantum : Timing_Properties::Scheduler_Quantum;
		attribute Scheduling_Protocol : Deployment_Properties::Scheduling_Protocol;
		attribute Slot_Time : Timing_Properties::Slot_Time;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Stack_Size : Memory_Properties::Stack_Size;
		attribute Startup_Deadline : Timing_Properties::Startup_Deadline;
		attribute Startup_Execution_Time : Timing_Properties::Startup_Execution_Time;
		attribute Supported_Source_Language : Programming_Properties::Supported_Source_Language;
		attribute Thread_Limit : Deployment_Properties::Thread_Limit;
		attribute Thread_Swap_Execution_Time : Timing_Properties::Thread_Swap_Execution_Time;
	}

	part def Subprogram :> Component {
		doc AADL_Doc /* Subprogram component, see AADLv2.3 (5.2) */
		attribute :>> category = ComponentCategory::Subprogram;

		attribute Client_Subprogram_Execution_Time : Timing_Properties::Client_Subprogram_Execution_Time;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Compute_Execution_Time : Timing_Properties::Compute_Execution_Time;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Heap_Size : Memory_Properties::Heap_Size;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Subprogram_Call_Type : Thread_Properties::Subprogram_Call_Type default new Thread_Properties::Subprogram_Call_Type(Synchronous);
		attribute Stack_Size : Memory_Properties::Stack_Size;
        attribute Type_Source_Name : Programming_Properties::Type_Source_Name;
        attribute Urgency : Thread_Properties::Urgency;
	}

	part def SubprogramGroup :> Component {
		doc AADL_Doc /* Subprogram Group component, see AADLv2.3 (5.3) */
		attribute :>> category = ComponentCategory::SubprogramGroup;
	}

	part def System :> Component {
		doc AADL_Doc /* System component, see AADLv2.3 (7.1) */
		attribute :>> category = ComponentCategory::System;

		attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default new Thread_Properties::Active_Thread_Handling_Protocol(AADL_Project::Abort);
		attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Queue_Handling_Protocol default new Thread_Properties::Active_Thread_Queue_Handling_Protocol(Thread_Properties::Flush);
		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Clock_Jitter : Timing_Properties::Clock_Jitter;
		attribute Clock_Period : Timing_Properties::Clock_Period;
		attribute Clock_Period_Range : Timing_Properties::Clock_Period_Range;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deadline : Timing_Properties::Deadline;
		attribute Hardware_Description_Source_Text : Programming_Properties::Hardware_Description_Source_Text;
		attribute Hardware_Source_Language : Programming_Properties::Hardware_Source_Language;
		attribute Latency : Communication_Properties::Latency;
		attribute Load_Deadline : Timing_Properties::Load_Deadline;
		attribute Load_Time : Timing_Properties::Load_Time;
		attribute Memory_Size : Memory_Properties::Memory_Size;
		attribute Period : Timing_Properties::Period;
		attribute Priority : Thread_Properties::Priority;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Runtime_Protection : Thread_Properties::Runtime_Protection default new Thread_Properties::Runtime_Protection (true);
		attribute Scheduling_Protocol : Deployment_Properties::Scheduling_Protocol;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Startup_Deadline : Timing_Properties::Startup_Deadline;
		attribute Startup_Execution_Time : Timing_Properties::Startup_Execution_Time;
		attribute Supported_Source_Language : Programming_Properties::Supported_Source_Language;
		attribute Thread_Swap_Execution_Time : Timing_Properties::Thread_Swap_Execution_Time;
		attribute Time_Slot : Thread_Properties::Time_Slot;
	}

	part def Thread :> Component {
		doc AADL_Doc /* Thread component, see AADLv2.3 (5.4) */

		attribute :>> category = ComponentCategory::Thread;

        attribute Activate_Deadline : Timing_Properties::Activate_Deadline;
        attribute Activate_Execution_Time : Timing_Properties::Activate_Execution_Time;
		attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default new Thread_Properties::Active_Thread_Handling_Protocol(AADL_Project::Abort);
		attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Queue_Handling_Protocol default new Thread_Properties::Active_Thread_Queue_Handling_Protocol(Thread_Properties::Flush);
		attribute Code_Size : Memory_Properties::Code_Size;
        attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Compute_Execution_Time : Timing_Properties::Compute_Execution_Time;
		attribute Criticality : Thread_Properties::Criticality;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deactivate_Deadline : Timing_Properties::Deactivate_Deadline;
		attribute Deactivate_Execution_Time : Timing_Properties::Deactivate_Execution_Time;
		attribute Deactivation_Policy : Thread_Properties::Deactivation_Policy default new Thread_Properties::Deactivation_Policy (Thread_Properties::Inactive);
		attribute Deadline : Timing_Properties::Deadline;
		attribute Dequeue_Protocol : Thread_Properties::Dequeue_Protocol;
		attribute Dispatch_Able : Thread_Properties::Dispatch_Able;
		attribute Dispatch_Protocol : Thread_Properties::Dispatch_Protocol;
		attribute Dispatch_Jitter : Timing_Properties::Dispatch_Jitter;
		attribute Dispatch_Offset : Timing_Properties::Dispatch_Offset;
		attribute Execution_Time : Timing_Properties::Execution_Time;
        attribute Finalize_Deadline : Timing_Properties::Finalize_Deadline;
		attribute Finalize_Execution_Time : Timing_Properties::Finalize_Execution_Time;
		attribute First_Dispatch_Time : Timing_Properties::First_Dispatch_Time;
		attribute Heap_Size : Memory_Properties::Heap_Size;
		attribute Initialize_Deadline : Timing_Properties::Initialize_Deadline;
        attribute Initialize_Execution_Time : Timing_Properties::Initialize_Execution_Time;
		attribute Period : Timing_Properties::Period;
		attribute POSIX_Scheduling_Policy : Thread_Properties::POSIX_Scheduling_Policy;
		attribute Priority : Thread_Properties::Priority;
		attribute Recover_Deadline : Timing_Properties::Recover_Deadline;
		attribute Recover_Execution_Time : Timing_Properties::Recover_Execution_Time;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Stack_Size : Memory_Properties::Stack_Size;
		attribute Synchronized_Component : Thread_Properties::Synchronized_Component default new Thread_Properties::Synchronized_Component(true);
		attribute Time_Slot : Thread_Properties::Time_Slot;

		// PDI005 Dispatch event port for threads, to be used with AADL BA transition condition: On Dispatch
		// it corresponds to the "enabled" condition for clock-triggered threads
		// JH: TBD when we address dispatching conditition. In particular, AADL has default ports we should consider
		port def Dispatch_t;
		port Dispatch : Dispatch_t;
	}

	part def ThreadGroup :> Component {
		doc AADL_Doc /* Thread Group component, see AADLv2.3 (5.5) */
		attribute :>> category = ComponentCategory::ThreadGroup;

		// attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default Abort;
		attribute Active_Thread_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default new Thread_Properties::Active_Thread_Handling_Protocol(AADL_Project::Abort);
		// attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Handling_Protocol default Flush;
		attribute Active_Thread_Queue_Handling_Protocol : Thread_Properties::Active_Thread_Queue_Handling_Protocol default new Thread_Properties::Active_Thread_Queue_Handling_Protocol(Thread_Properties::Flush);
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Criticality : Thread_Properties::Criticality;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deadline : Timing_Properties::Deadline;
		attribute Dispatch_Jitter : Timing_Properties::Dispatch_Jitter;
		attribute First_Dispatch_Time : Timing_Properties::First_Dispatch_Time;
		attribute POSIX_Scheduling_Policy : Thread_Properties::POSIX_Scheduling_Policy;
		attribute Period : Timing_Properties::Period;
		attribute Priority : Thread_Properties::Priority;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Text : Programming_Properties::Source_Text;

		attribute Time_Slot : Thread_Properties::Time_Slot;
	}

	part def VirtualBus :> Component {
		doc AADL_Doc /* Virtual Bus component, see AADLv2.3 (6.5) */
		attribute :>> category = ComponentCategory::VirtualBus;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Latency : Communication_Properties::Latency;
		attribute Period : Timing_Properties::Period;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Transmission_Type : Communication_Properties::Transmission_Type;
	}

	part def VirtualProcessor :> Component {
		doc AADL_Doc /* Virtual Processor, see AADLv2.3 (6.2) */
		attribute :>> category = ComponentCategory::VirtualProcessor;

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Code_Size : Memory_Properties::Code_Size;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Data_Size : Memory_Properties::Data_Size;
		attribute Deactivation_Policy : Thread_Properties::Deactivation_Policy default new Thread_Properties::Deactivation_Policy (Thread_Properties::Inactive);
		attribute Deadline : Timing_Properties::Deadline;
		attribute Dispatch_Protocol : Thread_Properties::Dispatch_Protocol;
		attribute Execution_Time : Timing_Properties::Execution_Time;
		attribute Frame_Period : Timing_Properties::Frame_Period;
		attribute Latency : Communication_Properties::Latency;
		attribute Memory_Size : Memory_Properties::Memory_Size;
		attribute Period : Timing_Properties::Period;
		attribute Process_Swap_Execution_Time : Timing_Properties::Process_Swap_Execution_Time;
		attribute Resumption_Policy : Thread_Properties::Resumption_Policy;
		attribute Runtime_Protection : Thread_Properties::Runtime_Protection default new Thread_Properties::Runtime_Protection (true);
		attribute Runtime_Protection_Support : Deployment_Properties::Runtime_Protection_Support;
		attribute Scheduling_Protocol : Deployment_Properties::Scheduling_Protocol;
		attribute Slot_Time : Timing_Properties::Slot_Time;
		attribute Source_Language : Programming_Properties::Source_Language;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Stack_Size : Memory_Properties::Stack_Size;
		attribute Startup_Deadline : Timing_Properties::Startup_Deadline;
		attribute Startup_Execution_Time : Timing_Properties::Startup_Execution_Time;
		attribute Supported_Source_Language : Programming_Properties::Supported_Source_Language;
		attribute Thread_Limit : Deployment_Properties::Thread_Limit;
		attribute Thread_Swap_Execution_Time : Timing_Properties::Thread_Swap_Execution_Time;
		attribute Time_Slot : Thread_Properties::Time_Slot;
	}

	abstract port def Feature {

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Device_Register_Address : Memory_Properties::Device_Register_Address;
		attribute Latency : Communication_Properties::Latency;
		attribute Source_Name : Programming_Properties::Source_Name;
		attribute Source_Text : Programming_Properties::Source_Text;
		attribute Transmission_Type : Communication_Properties::Transmission_Type;
	}

	port def AbstractFeature :> Feature {
		doc AADL_Doc /* Abstract Feature, see AADLv2.3 (8.1) */
		inout item type : Component;
	}

	port def DataPort :> Feature {
		doc AADL_Doc /* Data Port, see AADLv2.3 (8.3) */
		inout part type : Data;

		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Type_Source_Name : Programming_Properties::Type_Source_Name;
	}

	port def EventDataPort :> Feature {
		doc AADL_Doc /* Event Data Port, see AADLv2.3 (8.3) */
		inout part type : Data;

		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Compute_Execution_Time : Timing_Properties::Compute_Execution_Time;
		attribute Dequeue_Protocol : Thread_Properties::Dequeue_Protocol;
		attribute Dequeued_Items : Thread_Properties::Dequeued_Items;
		attribute Queue_Size : Communication_Properties::Queue_Size default new Communication_Properties::Queue_Size (1);
		attribute Type_Source_Name : Programming_Properties::Type_Source_Name;
		attribute Urgency : Thread_Properties::Urgency;
	}

	port def EventPort :> Feature {
		doc AADL_Doc /* Event Port, see AADLv2.3 (8.3) */

		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Compute_Execution_Time : Timing_Properties::Compute_Execution_Time;
		attribute Dequeue_Protocol : Thread_Properties::Dequeue_Protocol;
		attribute Dequeued_Items : Thread_Properties::Dequeued_Items;
		attribute Queue_Size : Communication_Properties::Queue_Size default new Communication_Properties::Queue_Size (1);
		attribute Type_Source_Name : Programming_Properties::Type_Source_Name;
		attribute Urgency : Thread_Properties::Urgency;
	}

	port def DataAccess :> Feature {
		doc AADL_Doc /* Data Access, see AADLv2.3 (8.6) */
		inout ref type : Component;

		attribute Access_Right : Memory_Properties::Access_Right default new Memory_Properties::Access_Right(Read_Write);
		attribute Base_Address : Memory_Properties::Base_Address;
		attribute Priority : Thread_Properties::Priority;
	}

	port def BusAccess :> Feature {
		doc AADL_Doc /* Bus Access, see AADLv2.3 (8.7) */
		inout ref type : Component;

		attribute Access_Right : Memory_Properties::Access_Right default new Memory_Properties::Access_Right(Read_Write);
	}

	port def VirtualBusAccess :> Feature {
		doc AADL_Doc /* Virtual Bus Access, see AADLv2.3 (8.8) */
		inout ref type : Component;
	}

	port def SubprogramAccess :> Feature {
		doc AADL_Doc /* Subprogram Access, see AADLv2.3 (8.4) */
		inout ref type : Component;

		attribute Compute_Deadline : Timing_Properties::Compute_Deadline;
		attribute Queue_Size : Communication_Properties::Queue_Size default new Communication_Properties::Queue_Size (1);
	}

	port def SubprogramGroupAccess :> Feature {
		doc AADL_Doc /* Subprogram Group Access, see AADLv2.3 (8.4) */
		inout ref type : Component;

		attribute Queue_Size : Communication_Properties::Queue_Size default new Communication_Properties::Queue_Size (1);
	}

	abstract connection def Connection :> Connections::BinaryConnection {

		attribute Actual_Latency : Communication_Properties::Actual_Latency;
		attribute Data_Rate : Communication_Properties::Data_Rate;
		attribute Latency : Communication_Properties::Latency;
		attribute Transmission_Type : Communication_Properties::Transmission_Type;
	}

	connection def FeatureConnection :> Connection {
		doc AADL_Doc /* Feature connection, see AADLv2.3 (9.1) */
		end source : Feature;
		end target : Feature;
	}

	interface def PortConnection :> Connection, BinaryInterface {
		doc AADL_Doc /* Port connection, see AADLv2.3 (9.2) */
		end port source : Feature;
        end port target : Feature;

		attribute Timing : Communication_Properties::Timing;
    }

	connection def ParameterConnection :> Connection {
		doc AADL_Doc /* Parameter connection, see AADLv2.3 (9.3) */
	}

	connection def AccessConnection :> Connection {
		doc AADL_Doc /* Access connection, see AADLv2.3 (9.4) */
	}

	connection def FeatureGroupConnection :> Connection {
		doc AADL_Doc /* Feature Group connection, see AADLv2.3 (9.5) */

	}

	abstract attribute def Property;

	state def Mode;

}
