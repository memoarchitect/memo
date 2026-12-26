// A SOUP item traced from what is asked of it down to the calls and their tests.
package soup_trace_example {
    private import memo::*;
    private import ScalarValues::*;

    // The library, and one version of it.
    part numericsLibrary : OTSSoftwareModule {
        @MemoIdentity { :>> label = "Numerics library"; }
        attribute :>> supplier = "Example project";
    }
    part numericsLibrary_2_1 : SOUPVersion {
        @MemoIdentity { :>> label = "Numerics library 2.1"; }
        attribute :>> revision = "2.1";
    }
    #ReleaseOf dependency from numericsLibrary_2_1 to numericsLibrary;

    // --8<-- [start:function]
    // What we ask for, without naming a product.
    requirement matrixSupport : Requirement {
        @MemoIdentity { :>> label = "Matrix operations"; }
        attribute :>> requirementType = RequirementTypeKind::software;
        doc /* The SOUP shall support matrix operations. */
    }

    // The SOUP function that answers it, allocated to the library that provides it.
    action performMatrixOperations : ComponentFunction {
        @MemoIdentity { :>> label = "Perform matrix operations"; }
        perform apiMatmul;
        perform apiInverse;
    }
    satisfy matrixSupport by performMatrixOperations;
    allocate performMatrixOperations to numericsLibrary;

    // The calls our code makes, each checked against version 2.1.
    action apiMatmul : APICall { @MemoIdentity { :>> label = "numerics.matmul"; } }
    action apiInverse : APICall { @MemoIdentity { :>> label = "numerics.inverse"; } }
    #CallsVersion dependency from apiMatmul to numericsLibrary_2_1;
    #CallsVersion dependency from apiInverse to numericsLibrary_2_1;
    // --8<-- [end:function]

    // --8<-- [start:tests]
    // One unit test for each call.
    verification testMatmul : VerificationCase {
        @MemoIdentity { :>> label = "Multiply two matrices"; }
        subject verified : Base::Anything = apiMatmul;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> testLevel = TestLevelKind::unit;
        attribute :>> acceptanceCriteria = "The product equals the known product within 1e-12.";
    }
    verification testInverse : VerificationCase {
        @MemoIdentity { :>> label = "Invert a matrix"; }
        subject verified : Base::Anything = apiInverse;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> testLevel = TestLevelKind::unit;
        attribute :>> acceptanceCriteria = "The matrix times its inverse is the identity within 1e-12.";
    }

    // The test case of the function performs the unit tests.
    verification testMatrixOperations : VerificationCase {
        @MemoIdentity { :>> label = "Matrix operations"; }
        subject verified : Base::Anything = performMatrixOperations;
        objective { verify matrixSupport; }
        perform testMatmul;
        perform testInverse;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> testLevel = TestLevelKind::integration;
        attribute :>> acceptanceCriteria = "Every unit test passes on the version under test.";
    }
    // --8<-- [end:tests]

    // A run records the version it was made on.
    part runMatmul_2_1 : TestRun {
        @MemoIdentity { :>> label = "Multiply two matrices on 2.1"; }
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        ref :>> testedItem = apiMatmul;
        ref :>> testedConfiguration = numericsLibrary_2_1;
    }
    connection : ProducesEvidence connect testMatmul to runMatmul_2_1;
}
