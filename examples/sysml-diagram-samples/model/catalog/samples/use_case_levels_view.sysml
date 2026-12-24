package memo_examples_sysml_diagram_samples_samples_use_case_levels_view {
    private import memo::*;
    // Use case level sample. More top-level cases than fit in one column, and a
    // shared case below them, so the level and the line style can be compared.
    private import ScalarValues::*;


    part reader : User { @MemoIdentity { :>> label = "Reader"; } }
    part librarian : User { @MemoIdentity { :>> label = "Librarian"; } }
    part libraryService : System { @MemoIdentity { :>> label = "Library service"; } }

    use case findBook : OperationalUseCase {
        @MemoIdentity { :>> label = "Find a book"; }
        subject supportingSystem = libraryService;
        actor readerActor = reader;
    }
    use case borrowBook : OperationalUseCase {
        @MemoIdentity { :>> label = "Borrow a book"; }
        include identifyReader;
        subject supportingSystem = libraryService;
        actor readerActor = reader;
        actor librarianActor = librarian;
    }
    use case returnBook : OperationalUseCase {
        @MemoIdentity { :>> label = "Return a book"; }
        subject supportingSystem = libraryService;
        actor readerActor = reader;
    }
    use case reserveBook : OperationalUseCase {
        @MemoIdentity { :>> label = "Reserve a book"; }
        include identifyReader;
        subject supportingSystem = libraryService;
        actor readerActor = reader;
    }
    use case addBook : OperationalUseCase {
        @MemoIdentity { :>> label = "Add a book to the shelves"; }
        subject supportingSystem = libraryService;
        actor librarianActor = librarian;
    }
    use case identifyReader : OperationalUseCase {
        @MemoIdentity { :>> label = "Identify the reader"; }
        subject supportingSystem = libraryService;
    }
}
