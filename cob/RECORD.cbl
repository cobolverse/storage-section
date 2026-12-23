       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTABLE.
      *----------------------------------------------------------------
      * The hook. The record asks a question and a section answers.
      * PLATTER comes from DIRECTOR, which does the scratching.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 RECORD-SIZE          COMP-1 VALUE 0.80.
          88 RECORD-SIZE-RANGE VALUE 0.40 THRU 1.20.
       01 RAYS                 COMP-1 VALUE 14.
          88 RAYS-RANGE        VALUE 2 THRU 40.
       01 GROOVES              COMP-1 VALUE 150.
          88 GROOVES-RANGE     VALUE 20 THRU 400.
       01 BOUNCE               COMP-1 VALUE 0.05.
          88 BOUNCE-RANGE      VALUE 0 THRU 0.30.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 X                    COMP-1.
       01 Y                    COMP-1.
       01 R                    COMP-1.
       01 A                    COMP-1.
       01 TURN                 COMP-1.
       01 D                    COMP-1.
       01 T                    COMP-1.
       01 SHINE                COMP-1.
       01 WHICH                COMP-1.
       01 DISC                 COMP-1.
       01 BAND                 PIC S9(9) COMP-5.
       LINKAGE SECTION.
       COPY SHOT.
       01 SPECTRUM.
          05 LEVEL             OCCURS 64 COMP-1.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT SPECTRUM.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM PLACE-RECORD
           PERFORM DRAW-RAYS
           PERFORM DRAW-SPECTRUM
           IF R < 1
               PERFORM DRAW-VINYL
           END-IF
           PERFORM DRAW-ARM
           GOBACK.

       PLACE-RECORD.
      *    Each hook looks at the deck another way: from above, from
      *    the crowd, and four decks at once.
           MOVE U TO X
           COMPUTE Y = V - 0.10
           COMPUTE DISC = RECORD-SIZE * (1 + BOUNCE * KICK)
           MOVE 0 TO WHICH
           IF HOOK-NO > 1.5 AND < 2.5
               COMPUTE T = 1 - 0.34 * (V - 0.10)
               COMPUTE Y = (V - 0.02) / 0.56 / T
               COMPUTE X = U / T / 1.16
           END-IF
           IF HOOK-NO > 2.5
               COMPUTE WHICH = FUNCTION INTEGER((U + 2.0) / 1.0)
               COMPUTE X = U + 2.0 - WHICH - 0.5
               IF FUNCTION MOD(WHICH, 2) > 0.5
                   COMPUTE Y = V - 0.40
               ELSE
                   COMPUTE Y = V + 0.20
               END-IF
               MULTIPLY 0.60 BY DISC
           END-IF
           COMPUTE R = FUNCTION SQRT(X * X + Y * Y) / DISC
           COMPUTE A = FUNCTION ATAN(Y / (X + 0.00001))
           IF X < 0
               ADD 3.14159265 TO A
           END-IF
           COMPUTE TURN = A + PLATTER * (1 + WHICH * 0.25).

       DRAW-RAYS.
      *    Sunburst behind the deck, one ink at a time.
           MOVE 0 TO INK-1
           MOVE 0 TO INK-K
           COMPUTE T = FUNCTION SIN(A * FUNCTION INTEGER(RAYS)
                     + BEAT-AT * 0.35)
           IF T > 0
               COMPUTE INK-2 = 0.95 - 0.24 * FUNCTION MIN(R, 2.4)
           ELSE
               COMPUTE INK-2 = 0.04 + 0.06 * R
           END-IF.

       DRAW-SPECTRUM.
      *    What you hear, once around the record.
           COMPUTE T = FUNCTION ABS(A - 1.5707963) / 3.14159265
           COMPUTE BAND = 1 + FUNCTION INTEGER(T * 40)
           COMPUTE D = 1.05 + 0.62 * LEVEL (BAND)
           IF R > 1.03 AND < D
               AND FUNCTION MOD(T * 40, 1) < 0.72
               MOVE 1 TO INK-1
               MOVE 0 TO INK-2
               IF FUNCTION MOD(R * 26, 1) < 0.22
                   MOVE 0 TO INK-1
               END-IF
           END-IF.

       DRAW-VINYL.
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 1 TO INK-K
           EVALUATE TRUE
               WHEN R < 0.035
                   MOVE 0 TO INK-K
               WHEN R < 0.34
                   PERFORM DRAW-LABEL
               WHEN R < 0.40
                   MOVE 1 TO INK-K
               WHEN R > 0.97
                   MOVE 0.80 TO INK-K
               WHEN OTHER
      *            Two wedges of light stay still while it turns.
                   COMPUTE SHINE = FUNCTION ABS(FUNCTION COS(A - 0.7))
                   COMPUTE SHINE = SHINE ** 14
                   COMPUTE T = 0.5 + 0.5 * FUNCTION SIN(R * GROOVES)
                   COMPUTE INK-K = 0.97 - SHINE * (0.30 + 0.45 * T)
                   COMPUTE INK-1 = 0.9 * SHINE
      *            The gaps between the tracks.
                   COMPUTE D = FUNCTION MOD(R * 5.1 + 0.2, 1)
                   IF D < 0.05
                       SUBTRACT 0.35 FROM INK-K
                   END-IF
      *            A sticker, so the eye can follow a scratch.
                   IF FUNCTION COS(TURN) > 0.9985 AND R > 0.44
                       MOVE 0 TO INK-K
                       MOVE 0 TO INK-1
                       MOVE 1 TO INK-2
                   END-IF
           END-EVALUATE.

       DRAW-LABEL.
           MOVE 0 TO INK-K
           MOVE 0 TO INK-1
           MOVE 1 TO INK-2
           IF FUNCTION SIN(TURN) > 0
               MOVE 1 TO INK-1
               MOVE 0 TO INK-2
           END-IF
           IF R > 0.30 OR (R > 0.10 AND < 0.12)
               MOVE 0 TO INK-1
               MOVE 0 TO INK-2
           END-IF
      *    Four sections, four pips.
           IF R > 0.18 AND < 0.24 AND FUNCTION SIN(4 * TURN) > 0.55
               MOVE 0 TO INK-1
               MOVE 0 TO INK-2
           END-IF.

       DRAW-ARM.
      *    From the pivot at the right to a groove near the end.
           IF HOOK-NO < 1.5
               COMPUTE T = ((U - 1.18) * (-0.63) + (V - 0.62) * (-0.82))
                         / 1.0693
               COMPUTE T = FUNCTION MAX(0, FUNCTION MIN(1, T))
               COMPUTE D = FUNCTION SQRT((U - 1.18 + 0.63 * T) ** 2
                         + (V - 0.62 + 0.82 * T) ** 2)
               IF D < 0.024 OR (T > 0.90 AND D < 0.052)
                   MOVE 0 TO INK-K
                   MOVE 0 TO INK-2
                   MOVE 0 TO INK-1
                   IF D > 0.014 AND T < 0.90 OR D > 0.040
                       MOVE 1 TO INK-K
                   END-IF
               END-IF
               COMPUTE D = FUNCTION SQRT((U - 1.18) ** 2
                         + (V - 0.62) ** 2)
               IF D < 0.13
                   MOVE 1 TO INK-K
                   IF D < 0.10
                       MOVE 0 TO INK-K
                       MOVE 0 TO INK-2
                       MOVE 1 TO INK-1
                   END-IF
               END-IF
           END-IF.
