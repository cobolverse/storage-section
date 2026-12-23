       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRECTOR.
      *----------------------------------------------------------------
      * Cuts the video. The page CALLs it once per frame with the time
      * in the song, and it says which program draws and in what inks.
      * Move a WHEN and you have moved a cut.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * The band slows down a little, so a beat is not always as long.
      * Beat B is at FIRST-BEAT + B * BEAT-LENGTH + B * B * DRAG.
       01 FIRST-BEAT           COMP-2 VALUE 0.145.
       01 BEAT-LENGTH          COMP-2 VALUE 0.65174.
       01 DRAG                 COMP-2 VALUE 0.0000165.
      * Change these while it plays.
       01 PUNCH                COMP-2 VALUE 1.0.
          88 PUNCH-RANGE       VALUE 0 THRU 3.
       01 SCRATCHING           COMP-2 VALUE 1.0.
          88 SCRATCHING-RANGE  VALUE 0 THRU 3.
       LOCAL-STORAGE SECTION.
       01 FROM-BAR             COMP-2.
       01 IN-BEAT              COMP-2.
       01 T                    COMP-2.
       01 T2                   COMP-2.
       LINKAGE SECTION.
       01 SONG.
          05 SONG-TIME         COMP-2.
      * Which program is on, by the name of its file.
       01 SCENE.
          05 SCENE-NAME        PIC X(8).
       01 CUT.
          05 BAR-AT            COMP-2.
          05 BEAT-AT           COMP-2.
          05 SCENE-AGE         COMP-2.
          05 HOOK-NO           COMP-2.
          05 KICK              COMP-2.
          05 SNARE             COMP-2.
          05 PLATTER           COMP-2.
          05 DEPTH             COMP-2.
          05 COUNTER           COMP-2.
          05 SCRATCH           COMP-2.
          05 SHARED            COMP-2.
          05 SHUTTER           COMP-2.
          05 CONFETTI          COMP-2.
      *    Red, green and blue of the paper and the three inks.
          05 PAPER-R           COMP-2.
          05 PAPER-G           COMP-2.
          05 PAPER-B           COMP-2.
          05 INK-1-R           COMP-2.
          05 INK-1-G           COMP-2.
          05 INK-1-B           COMP-2.
          05 INK-2-R           COMP-2.
          05 INK-2-G           COMP-2.
          05 INK-2-B           COMP-2.
          05 INK-K-R           COMP-2.
          05 INK-K-G           COMP-2.
          05 INK-K-B           COMP-2.
       PROCEDURE DIVISION USING SONG SCENE CUT.
       MAIN-LINE.
           PERFORM COUNT-BEATS
           PERFORM CHOOSE-SCENE
           PERFORM MOVE-THINGS
           PERFORM CUT-IN
           GOBACK.

       COUNT-BEATS.
           COMPUTE T = BEAT-LENGTH * BEAT-LENGTH
                     - 4 * DRAG * (FIRST-BEAT - SONG-TIME)
           COMPUTE BEAT-AT = (FUNCTION SQRT(T) - BEAT-LENGTH)
                           / (2 * DRAG)
           IF BEAT-AT < 0
               MOVE 0 TO BEAT-AT
           END-IF
           COMPUTE BAR-AT = BEAT-AT / 4
           COMPUTE IN-BEAT = FUNCTION MOD(BEAT-AT, 2)
      *    Kick on one and three, snare on two and four.
           COMPUTE KICK = PUNCH * FUNCTION EXP(0 - 5 * IN-BEAT)
           MOVE 0 TO SNARE
           IF IN-BEAT >= 1
               COMPUTE SNARE = PUNCH
                             * FUNCTION EXP(0 - 5 * (IN-BEAT - 1))
           END-IF
           IF BAR-AT < 4
               MULTIPLY 0.3 BY KICK
               MULTIPLY 0.3 BY SNARE
           END-IF.

       CHOOSE-SCENE.
           MOVE 0 TO HOOK-NO
           EVALUATE TRUE
               WHEN BAR-AT < 8
                   MOVE "TAPE" TO SCENE-NAME
                   MOVE 0 TO FROM-BAR
                   PERFORM BLUEPRINT
               WHEN BAR-AT < 16
                   MOVE "TOWER" TO SCENE-NAME
                   MOVE 8 TO FROM-BAR
                   PERFORM NIGHT-SHIFT
               WHEN BAR-AT < 21
                   MOVE "RECORD" TO SCENE-NAME
                   MOVE 16 TO FROM-BAR
                   MOVE 1 TO HOOK-NO
                   PERFORM BATTLE-FLYER
               WHEN BAR-AT < 33
                   MOVE "FRAMES" TO SCENE-NAME
                   MOVE 21 TO FROM-BAR
                   PERFORM PINK-SLIP
               WHEN BAR-AT < 37
                   MOVE "RECORD" TO SCENE-NAME
                   MOVE 33 TO FROM-BAR
                   MOVE 2 TO HOOK-NO
                   PERFORM BATTLE-FLYER
               WHEN BAR-AT < 45
                   MOVE "TRACKS" TO SCENE-NAME
                   MOVE 37 TO FROM-BAR
                   PERFORM TRAIN-YARD
               WHEN BAR-AT < 51
                   MOVE "SWEEP" TO SCENE-NAME
                   MOVE 45 TO FROM-BAR
                   PERFORM CARBON-COPY
               WHEN BAR-AT < 56
                   MOVE "RECORD" TO SCENE-NAME
                   MOVE 51 TO FROM-BAR
                   MOVE 3 TO HOOK-NO
                   PERFORM BATTLE-FLYER
               WHEN OTHER
                   MOVE "BORROW" TO SCENE-NAME
                   MOVE 56 TO FROM-BAR
                   PERFORM BLUEPRINT
           END-EVALUATE
           COMPUTE SCENE-AGE = BAR-AT - FROM-BAR.

       MOVE-THINGS.
      *    The record goes round once in 1.8 seconds, as records do,
      *    and gets dragged back and forth at the end of each bar.
           COMPUTE T = FUNCTION MOD(BAR-AT, 1)
           MOVE 0 TO T2
           IF HOOK-NO > 0 AND T > 0.75
               COMPUTE T2 = SCRATCHING * 1.3
                     * FUNCTION SIN((T - 0.75) * 50.2655)
           END-IF
           COMPUTE PLATTER = SONG-TIME * 3.49 + T2
      *    Bars one to four of verse 2 are INITIAL: DEPTH starts from
      *    its VALUE each time. After that every CALL goes deeper, and
      *    the last bar but one is the GOBACK, all the way up.
           EVALUATE TRUE
               WHEN SCENE-AGE < 4
                   COMPUTE T = FUNCTION MOD(SCENE-AGE, 1)
                   COMPUTE DEPTH = 2.5 * T * T * (3 - 2 * T)
               WHEN SCENE-AGE < 10
                   COMPUTE DEPTH = (SCENE-AGE - 4) * 2
               WHEN SCENE-AGE < 11
                   COMPUTE T = SCENE-AGE - 10
                   COMPUTE DEPTH = 12 * (1 - T * T * (3 - 2 * T))
               WHEN OTHER
                   COMPUTE DEPTH = (SCENE-AGE - 11) * 10
           END-EVALUATE
      *    The counter gets to 42 on the fourth bar and keeps it.
           COMPUTE COUNTER = FUNCTION INTEGER(
                   FUNCTION MIN(42, SCENE-AGE * 14))
      *    EXTERNAL slides in over every track, then leaves.
           MOVE 0 TO SHARED
           IF SCENE-AGE < 4
               COMPUTE SHARED = FUNCTION MIN(1, SCENE-AGE * 2)
           ELSE
               COMPUTE SHARED = FUNCTION MAX(0, 1 -
                       (SCENE-AGE - 4) * 2)
           END-IF
           MOVE 0 TO SHUTTER
           IF BAR-AT > 62
               COMPUTE SHUTTER = FUNCTION MIN(1, (BAR-AT - 62) * 1.6)
           END-IF
      *    Chads fall on every hook, more each time.
           COMPUTE CONFETTI = HOOK-NO / 3.

       CUT-IN.
      *    A scratch across the paper at the start of every scene.
           MOVE 0 TO SCRATCH
           IF SCENE-AGE < 0.20 AND FROM-BAR > 0
               COMPUTE SCRATCH = SCRATCHING * (1 - SCENE-AGE * 5)
           END-IF.

      *    ---- The paper and the inks -------------------------------
       BLUEPRINT.
           MOVE 0.93 TO PAPER-R MOVE 0.92 TO PAPER-G
           MOVE 0.86 TO PAPER-B
           MOVE 0.07 TO INK-1-R MOVE 0.27 TO INK-1-G
           MOVE 0.56 TO INK-1-B
           MOVE 0.97 TO INK-2-R MOVE 0.42 TO INK-2-G
           MOVE 0.16 TO INK-2-B
           MOVE 0.04 TO INK-K-R MOVE 0.09 TO INK-K-G
           MOVE 0.22 TO INK-K-B.

       NIGHT-SHIFT.
           MOVE 0.98 TO PAPER-R MOVE 0.88 TO PAPER-G
           MOVE 0.62 TO PAPER-B
           MOVE 0.18 TO INK-1-R MOVE 0.24 TO INK-1-G
           MOVE 0.52 TO INK-1-B
           MOVE 0.95 TO INK-2-R MOVE 0.36 TO INK-2-G
           MOVE 0.20 TO INK-2-B
           MOVE 0.09 TO INK-K-R MOVE 0.08 TO INK-K-G
           MOVE 0.18 TO INK-K-B.

       BATTLE-FLYER.
           MOVE 0.96 TO PAPER-R MOVE 0.93 TO PAPER-G
           MOVE 0.84 TO PAPER-B
           MOVE 0.00 TO INK-1-R MOVE 0.42 TO INK-1-G
           MOVE 0.62 TO INK-1-B
           MOVE 0.98 TO INK-2-R MOVE 0.72 TO INK-2-G
           MOVE 0.05 TO INK-2-B
           MOVE 0.10 TO INK-K-R MOVE 0.07 TO INK-K-G
           MOVE 0.08 TO INK-K-B.

       PINK-SLIP.
           MOVE 0.98 TO PAPER-R MOVE 0.86 TO PAPER-G
           MOVE 0.83 TO PAPER-B
           MOVE 0.00 TO INK-1-R MOVE 0.47 TO INK-1-G
           MOVE 0.46 TO INK-1-B
           MOVE 0.91 TO INK-2-R MOVE 0.18 TO INK-2-G
           MOVE 0.38 TO INK-2-B
           MOVE 0.13 TO INK-K-R MOVE 0.06 TO INK-K-G
           MOVE 0.15 TO INK-K-B.

       TRAIN-YARD.
           MOVE 0.90 TO PAPER-R MOVE 0.92 TO PAPER-G
           MOVE 0.80 TO PAPER-B
           MOVE 0.10 TO INK-1-R MOVE 0.50 TO INK-1-G
           MOVE 0.33 TO INK-1-B
           MOVE 0.98 TO INK-2-R MOVE 0.47 TO INK-2-G
           MOVE 0.12 TO INK-2-B
           MOVE 0.05 TO INK-K-R MOVE 0.13 TO INK-K-G
           MOVE 0.13 TO INK-K-B.

       CARBON-COPY.
           MOVE 0.95 TO PAPER-R MOVE 0.94 TO PAPER-G
           MOVE 0.90 TO PAPER-B
           MOVE 0.33 TO INK-1-R MOVE 0.27 TO INK-1-G
           MOVE 0.68 TO INK-1-B
           MOVE 0.96 TO INK-2-R MOVE 0.30 TO INK-2-G
           MOVE 0.24 TO INK-2-B
           MOVE 0.14 TO INK-K-R MOVE 0.12 TO INK-K-G
           MOVE 0.30 TO INK-K-B.
