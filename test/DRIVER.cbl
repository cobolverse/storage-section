       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRIVER.
      * CALLs DIRECTOR and LYRICS the way the page does, twice a
      * second through the song, and prints what they say.
      * compare.mjs checks that against what cobgl makes of them.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N                    PIC 9(4).
       01 I                    PIC 9(4).
       01 SHOWN                PIC -(5)9.9(3).
       01 SONG.
          05 SONG-TIME         COMP-2.
       01 SCENE                PIC X(8).
       01 CUT.
          05 CUT-ITEM          COMP-2 OCCURS 25.
       01 BAR-NOW              COMP-2.
       01 SUNG                 PIC X(60).
       01 SUNG-TIMES.
          05 SUNG-ITEM         COMP-2 OCCURS 4.
       PROCEDURE DIVISION.
       MAIN-LINE.
           PERFORM VARYING N FROM 0 BY 1 UNTIL N > 334
               COMPUTE SONG-TIME = N / 2
               CALL "DIRECTOR" USING SONG SCENE CUT
               MOVE CUT-ITEM (1) TO BAR-NOW
               CALL "LYRICS" USING BAR-NOW SUNG SUNG-TIMES
               DISPLAY SCENE "|" SUNG WITH NO ADVANCING
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 25
                   COMPUTE SHOWN ROUNDED = CUT-ITEM (I)
                   DISPLAY "|" SHOWN WITH NO ADVANCING
               END-PERFORM
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
                   COMPUTE SHOWN ROUNDED = SUNG-ITEM (I)
                   DISPLAY "|" SHOWN WITH NO ADVANCING
               END-PERFORM
               DISPLAY " "
           END-PERFORM
           STOP RUN.
