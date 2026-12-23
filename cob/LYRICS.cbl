       IDENTIFICATION DIVISION.
       PROGRAM-ID. LYRICS.
      *----------------------------------------------------------------
      * The words of "Storage Section" by iladin, one card per line:
      * the bar it starts on, in hundredths, and two rows of text.
      * Give it a bar and it hands back the card.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CARD-DECK.
          05 FILLER            PIC 9(5)  VALUE 00025.
          05 FILLER            PIC X(30) VALUE
             "Yo...".
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 00100.
          05 FILLER            PIC X(30) VALUE
             "IDENTIFICATION DIVISION".
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 00200.
          05 FILLER            PIC X(30) VALUE
             "PROGRAM-ID:".
          05 FILLER            PIC X(30) VALUE
             "the realest".
          05 FILLER            PIC 9(5)  VALUE 00290.
          05 FILLER            PIC X(30) VALUE
             "Let's talk about where".
          05 FILLER            PIC X(30) VALUE
             "your data lives".
          05 FILLER            PIC 9(5)  VALUE 00420.
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 00600.
          05 FILLER            PIC X(30) VALUE
             "A song by iladin".
          05 FILLER            PIC X(30) VALUE
             "pictures by COBOL".
          05 FILLER            PIC 9(5)  VALUE 00780.
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 00800.
          05 FILLER            PIC X(30) VALUE
             "Load-time drop, region's".
          05 FILLER            PIC X(30) VALUE
             "already allocated".
          05 FILLER            PIC 9(5)  VALUE 00900.
          05 FILLER            PIC X(30) VALUE
             "WORKING-STORAGE static,".
          05 FILLER            PIC X(30) VALUE
             "never reinstated".
          05 FILLER            PIC 9(5)  VALUE 01000.
          05 FILLER            PIC X(30) VALUE
             "Call me once, call me twice,".
          05 FILLER            PIC X(30) VALUE
             "I keep what you did".
          05 FILLER            PIC 9(5)  VALUE 01100.
          05 FILLER            PIC X(30) VALUE
             "Counter at forty-two?".
          05 FILLER            PIC X(30) VALUE
             "Still forty-two, kid".
          05 FILLER            PIC 9(5)  VALUE 01200.
          05 FILLER            PIC X(30) VALUE
             "Stays through the CALLs".
          05 FILLER            PIC X(30) VALUE
             "till the run unit's done".
          05 FILLER            PIC 9(5)  VALUE 01300.
          05 FILLER            PIC X(30) VALUE
             "Or CANCEL blows it back".
          05 FILLER            PIC X(30) VALUE
             "for everyone".
          05 FILLER            PIC 9(5)  VALUE 01400.
          05 FILLER            PIC X(30) VALUE
             "PIC 9(5) VALUE ZERO,".
          05 FILLER            PIC X(30) VALUE
             "that's day-one state".
          05 FILLER            PIC 9(5)  VALUE 01500.
          05 FILLER            PIC X(30) VALUE
             "Set at load, not at entry,".
          05 FILLER            PIC X(30) VALUE
             "don't mix the date".
          05 FILLER            PIC 9(5)  VALUE 01600.
          05 FILLER            PIC X(30) VALUE
             "Where your data live?".
          05 FILLER            PIC X(30) VALUE
             "WORKING-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 01700.
          05 FILLER            PIC X(30) VALUE
             "Who gets a fresh copy?".
          05 FILLER            PIC X(30) VALUE
             "LOCAL-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 01800.
          05 FILLER            PIC X(30) VALUE
             "Shared across the run unit?".
          05 FILLER            PIC X(30) VALUE
             "EXTERNAL!".
          05 FILLER            PIC 9(5)  VALUE 01900.
          05 FILLER            PIC X(30) VALUE
             "Every thread its own?".
          05 FILLER            PIC X(30) VALUE
             "THREAD-LOCAL!".
          05 FILLER            PIC 9(5)  VALUE 02000.
          05 FILLER            PIC X(30) VALUE
             "DATA DIVISION,".
          05 FILLER            PIC X(30) VALUE
             "know your sections".
          05 FILLER            PIC 9(5)  VALUE 02050.
          05 FILLER            PIC X(30) VALUE
             "Wrong storage class,".
          05 FILLER            PIC X(30) VALUE
             "that's a memory infection".
          05 FILLER            PIC 9(5)  VALUE 02100.
          05 FILLER            PIC X(30) VALUE
             "PROGRAM-ID IS INITIAL,".
          05 FILLER            PIC X(30) VALUE
             "reset on the hook".
          05 FILLER            PIC 9(5)  VALUE 02200.
          05 FILLER            PIC X(30) VALUE
             "Every call starts back".
          05 FILLER            PIC X(30) VALUE
             "on page one of the book".
          05 FILLER            PIC 9(5)  VALUE 02300.
          05 FILLER            PIC X(30) VALUE
             "WORKING-STORAGE back".
          05 FILLER            PIC X(30) VALUE
             "to each VALUE clause".
          05 FILLER            PIC 9(5)  VALUE 02400.
          05 FILLER            PIC X(30) VALUE
             "Files close on exit,".
          05 FILLER            PIC X(30) VALUE
             "that's the standard's laws".
          05 FILLER            PIC 9(5)  VALUE 02500.
          05 FILLER            PIC X(30) VALUE
             "Now IS RECURSIVE,".
          05 FILLER            PIC X(30) VALUE
             "I can CALL my own name".
          05 FILLER            PIC 9(5)  VALUE 02600.
          05 FILLER            PIC X(30) VALUE
             "But WORKING-STORAGE?".
          05 FILLER            PIC X(30) VALUE
             "One copy, same frame".
          05 FILLER            PIC 9(5)  VALUE 02700.
          05 FILLER            PIC X(30) VALUE
             "Stack it too deep,".
          05 FILLER            PIC X(30) VALUE
             "your counters get hit".
          05 FILLER            PIC 9(5)  VALUE 02800.
          05 FILLER            PIC X(30) VALUE
             "That's why LOCAL-STORAGE".
          05 FILLER            PIC X(30) VALUE
             "is the one you keep".
          05 FILLER            PIC 9(5)  VALUE 02900.
          05 FILLER            PIC X(30) VALUE
             "Per invocation,".
          05 FILLER            PIC X(30) VALUE
             "fresh every time".
          05 FILLER            PIC 9(5)  VALUE 03000.
          05 FILLER            PIC X(30) VALUE
             "VALUE clause lands".
          05 FILLER            PIC X(30) VALUE
             "on every climb".
          05 FILLER            PIC 9(5)  VALUE 03100.
          05 FILLER            PIC X(30) VALUE
             "GOBACK and it's gone,".
          05 FILLER            PIC X(30) VALUE
             "no trace, no stain".
          05 FILLER            PIC 9(5)  VALUE 03200.
          05 FILLER            PIC X(30) VALUE
             "Factorial of ten,".
          05 FILLER            PIC X(30) VALUE
             "each frame its own lane".
          05 FILLER            PIC 9(5)  VALUE 03300.
          05 FILLER            PIC X(30) VALUE
             "Where your data live?".
          05 FILLER            PIC X(30) VALUE
             "WORKING-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 03380.
          05 FILLER            PIC X(30) VALUE
             "Who gets a fresh copy?".
          05 FILLER            PIC X(30) VALUE
             "LOCAL-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 03460.
          05 FILLER            PIC X(30) VALUE
             "Shared across the run unit?".
          05 FILLER            PIC X(30) VALUE
             "EXTERNAL!".
          05 FILLER            PIC 9(5)  VALUE 03540.
          05 FILLER            PIC X(30) VALUE
             "Every thread its own?".
          05 FILLER            PIC X(30) VALUE
             "THREAD-LOCAL!".
          05 FILLER            PIC 9(5)  VALUE 03610.
          05 FILLER            PIC X(30) VALUE
             "DATA DIVISION,".
          05 FILLER            PIC X(30) VALUE
             "know your sections".
          05 FILLER            PIC 9(5)  VALUE 03655.
          05 FILLER            PIC X(30) VALUE
             "Wrong storage class,".
          05 FILLER            PIC X(30) VALUE
             "that's a memory infection".
          05 FILLER            PIC 9(5)  VALUE 03700.
          05 FILLER            PIC X(30) VALUE
             "01 SHARED-AREA IS EXTERNAL,".
          05 FILLER            PIC X(30) VALUE
             "global by name".
          05 FILLER            PIC 9(5)  VALUE 03800.
          05 FILLER            PIC X(30) VALUE
             "Every program in the run".
          05 FILLER            PIC X(30) VALUE
             "unit on the same frame".
          05 FILLER            PIC 9(5)  VALUE 03900.
          05 FILLER            PIC X(30) VALUE
             "No VALUE clause here,".
          05 FILLER            PIC X(30) VALUE
             "you gotta MOVE it in".
          05 FILLER            PIC 9(5)  VALUE 04000.
          05 FILLER            PIC X(30) VALUE
             "Layouts better match".
          05 FILLER            PIC X(30) VALUE
             "or the bytes don't spin".
          05 FILLER            PIC 9(5)  VALUE 04100.
          05 FILLER            PIC X(30) VALUE
             "THREAD-LOCAL-STORAGE,".
          05 FILLER            PIC X(30) VALUE
             "Micro Focus flavor".
          05 FILLER            PIC 9(5)  VALUE 04200.
          05 FILLER            PIC X(30) VALUE
             "Static per thread,".
          05 FILLER            PIC X(30) VALUE
             "each worker's own neighbor".
          05 FILLER            PIC 9(5)  VALUE 04300.
          05 FILLER            PIC X(30) VALUE
             "Keeps between calls,".
          05 FILLER            PIC X(30) VALUE
             "never crosses tracks".
          05 FILLER            PIC 9(5)  VALUE 04400.
          05 FILLER            PIC X(30) VALUE
             "No lock on the counter,".
          05 FILLER            PIC X(30) VALUE
             "no race in the stacks".
          05 FILLER            PIC 9(5)  VALUE 04500.
          05 FILLER            PIC X(30) VALUE
             "INITIALIZE WS-RECORD,".
          05 FILLER            PIC X(30) VALUE
             "watch it go".
          05 FILLER            PIC 9(5)  VALUE 04600.
          05 FILLER            PIC X(30) VALUE
             "Alphanumeric to SPACES,".
          05 FILLER            PIC X(30) VALUE
             "numeric ZEROS too".
          05 FILLER            PIC 9(5)  VALUE 04700.
          05 FILLER            PIC X(30) VALUE
             "FILLER gets skipped".
          05 FILLER            PIC X(30) VALUE
             "unless you say WITH FILLER".
          05 FILLER            PIC 9(5)  VALUE 04800.
          05 FILLER            PIC X(30) VALUE
             "REPLACING NUMERIC DATA BY...".
          05 FILLER            PIC X(30) VALUE
             "hold up, killer".
          05 FILLER            PIC 9(5)  VALUE 04900.
          05 FILLER            PIC X(30) VALUE
             "TO VALUE from the '02,".
          05 FILLER            PIC X(30) VALUE
             "bring the VALUEs back around".
          05 FILLER            PIC 9(5)  VALUE 05000.
          05 FILLER            PIC X(30) VALUE
             "Reset without CANCEL,".
          05 FILLER            PIC X(30) VALUE
             "no need to shut it down".
          05 FILLER            PIC 9(5)  VALUE 05100.
          05 FILLER            PIC X(30) VALUE
             "Where your data live?".
          05 FILLER            PIC X(30) VALUE
             "WORKING-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 05200.
          05 FILLER            PIC X(30) VALUE
             "Who gets a fresh copy?".
          05 FILLER            PIC X(30) VALUE
             "LOCAL-STORAGE!".
          05 FILLER            PIC 9(5)  VALUE 05300.
          05 FILLER            PIC X(30) VALUE
             "Shared across the run unit?".
          05 FILLER            PIC X(30) VALUE
             "EXTERNAL!".
          05 FILLER            PIC 9(5)  VALUE 05400.
          05 FILLER            PIC X(30) VALUE
             "Every thread its own?".
          05 FILLER            PIC X(30) VALUE
             "THREAD-LOCAL!".
          05 FILLER            PIC 9(5)  VALUE 05500.
          05 FILLER            PIC X(30) VALUE
             "DATA DIVISION,".
          05 FILLER            PIC X(30) VALUE
             "know your sections".
          05 FILLER            PIC 9(5)  VALUE 05550.
          05 FILLER            PIC X(30) VALUE
             "Wrong storage class,".
          05 FILLER            PIC X(30) VALUE
             "that's a memory infection".
          05 FILLER            PIC 9(5)  VALUE 05650.
          05 FILLER            PIC X(30) VALUE
             "LINKAGE SECTION?".
          05 FILLER            PIC X(30) VALUE
             "I don't own a byte".
          05 FILLER            PIC 9(5)  VALUE 05800.
          05 FILLER            PIC X(30) VALUE
             "Just an address from the".
          05 FILLER            PIC X(30) VALUE
             "caller, borrowed for the night".
          05 FILLER            PIC 9(5)  VALUE 06000.
          05 FILLER            PIC X(30) VALUE
             "(beep... beep...)".
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 06170.
          05 FILLER            PIC X(30) VALUE
             "STOP RUN.".
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC 9(5)  VALUE 06300.
          05 FILLER            PIC X(30) VALUE
             SPACES.
          05 FILLER            PIC X(30) VALUE
             SPACES.
       01 CARDS REDEFINES CARD-DECK.
          05 CARD              OCCURS 64.
             10 CARD-BAR       PIC 9(5).
             10 CARD-TOP       PIC X(30).
             10 CARD-BOTTOM    PIC X(30).
       LOCAL-STORAGE SECTION.
       01 N                    PIC S9(9) COMP-5.
       01 HERE                 COMP-2.
       01 HIT                  PIC S9(9) COMP-5.
       LINKAGE SECTION.
       01 BAR-NOW              COMP-2.
       01 SUNG.
          05 SUNG-TOP          PIC X(30).
          05 SUNG-BOTTOM       PIC X(30).
       01 SUNG-TIMES.
          05 SUNG-AGE          COMP-2.
          05 SUNG-LENGTH       COMP-2.
      *    How many characters each row really has.
          05 TOP-SIZE          COMP-2.
          05 BOTTOM-SIZE       COMP-2.
       PROCEDURE DIVISION USING BAR-NOW SUNG SUNG-TIMES.
       MAIN-LINE.
           MOVE 0 TO HIT
           MOVE SPACES TO SUNG-TOP
           MOVE SPACES TO SUNG-BOTTOM
           MOVE 0 TO SUNG-AGE
           MOVE 1 TO SUNG-LENGTH
           MOVE 0 TO TOP-SIZE
           MOVE 0 TO BOTTOM-SIZE
           COMPUTE HERE = BAR-NOW * 100
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 64
               IF CARD-BAR (N) <= HERE
                   MOVE N TO HIT
               END-IF
           END-PERFORM
           IF HIT > 0
               MOVE CARD-TOP (HIT) TO SUNG-TOP
               MOVE CARD-BOTTOM (HIT) TO SUNG-BOTTOM
               COMPUTE SUNG-AGE = (HERE - CARD-BAR (HIT)) / 100
               IF HIT < 64
                   COMPUTE SUNG-LENGTH =
                       (CARD-BAR (HIT + 1) - CARD-BAR (HIT)) / 100
               END-IF
           END-IF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 30
               IF SUNG-TOP (N:1) NOT = SPACE
                   MOVE N TO TOP-SIZE
               END-IF
               IF SUNG-BOTTOM (N:1) NOT = SPACE
                   MOVE N TO BOTTOM-SIZE
               END-IF
           END-PERFORM
           GOBACK.
