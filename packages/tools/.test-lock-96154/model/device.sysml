
package lock_test_model {
    private import memo_core_common::*;
    private import memo_architecture_logical_structure::*;
    part def LockTestSystem specializes System {
        @MemoIdentity { :>> providedId = "SYS-LOCK"; :>> label = "Lock Test"; }
    }
}
