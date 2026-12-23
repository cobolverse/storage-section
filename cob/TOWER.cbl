       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOWER.
      *----------------------------------------------------------------
      * Verse 1. Every window is a byte of WORKING-STORAGE. A snare
      * switches some of them on, and they stay on: LIT below is
      * WORKING-STORAGE, so the GPU remembers it between frames.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 MOVE-IN-RATE         COMP-1 VALUE 0.07.
          88 MOVE-IN-RANGE     VALUE 0 THRU 1.
       01 MOON-SIZE            COMP-1 VALUE 0.34.
          88 MOON-RANGE        VALUE 0 THRU 0.90.
       01 LEAN                 COMP-1 VALUE 0.16.
          88 LEAN-RANGE        VALUE 0 THRU 0.40.
      * One per pixel, and nobody resets it.
       01 LIT                  COMP-1 VALUE 0.
       01 HAS-BEEN-CALLED      COMP-1 VALUE 0.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 S                    COMP-1.
       01 T                    COMP-1.
       01 WIDE                 COMP-1.
       01 CELL-X               COMP-1.
       01 CELL-Y               COMP-1.
       01 IN-X                 COMP-1.
       01 IN-Y                 COMP-1.
       01 D                    COMP-1.
       01 DICE                 COMP-1.
       01 LAYER                COMP-1.
       01 ROOF                 COMP-1.
       01 BULB                 COMP-1.
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       01 SHOWN.
          05 SHOWN-DIGITS      PIC 9(5).
       01 SHOWN-TEXT REDEFINES SHOWN PIC X(5).
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM DRAW-SKY
           PERFORM DRAW-SKYLINE
           PERFORM DRAW-TOWER
           PERFORM DRAW-BOOMBOX
           GOBACK.

       DRAW-SKY.
           COMPUTE INK-1 = 0.62 + 0.30 * V
           COMPUTE INK-2 = 0.55 - 0.75 * (V + 0.6)
           MOVE 0 TO INK-K
           COMPUTE D = FUNCTION SQRT((U - 1.22) ** 2
                     + (V - 0.50) ** 2)
           IF D < MOON-SIZE
               COMPUTE INK-1 = 0.10 + 0.10 * FUNCTION SIN(U * 9)
                             * FUNCTION SIN(V * 11 + U * 4)
               MOVE 0 TO INK-2
           ELSE
               COMPUTE INK-1 = INK-1 - 0.35
                     * FUNCTION EXP((MOON-SIZE - D) * 6)
           END-IF.

       DRAW-SKYLINE.
      *    Two rows of other people's buildings, sliding slowly.
           PERFORM VARYING LAYER FROM 1 BY 1 UNTIL LAYER > 2
               COMPUTE S = (U + 3 + SCENE-AGE * 0.02 * LAYER)
                         * (5 - LAYER * 1.3)
               COMPUTE CELL-X = FUNCTION INTEGER(S)
               COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
                       FUNCTION SIN(CELL-X * 91.7 + LAYER * 17) * 4375))
               COMPUTE ROOF = 0.05 - 0.30 * LAYER + 0.55 * DICE
               COMPUTE IN-X = S - CELL-X
               IF IN-X > 0.42 AND < 0.47 AND DICE > 0.5
                   ADD 0.14 TO ROOF
               END-IF
               IF V < ROOF
                   COMPUTE INK-1 = 0.55 + 0.30 * LAYER
                   MOVE 0 TO INK-2
                   COMPUTE INK-K = 0.40 * LAYER - 0.15
                   COMPUTE D = FUNCTION INTEGER(S * 8) * 3.1
                         + FUNCTION INTEGER(V * 22) * 7.7 + LAYER
                   COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
                           FUNCTION SIN(D) * 5471))
                   IF DICE > 0.80 AND FUNCTION MOD(S * 8, 1) > 0.40
                       AND FUNCTION MOD(V * 22, 1) > 0.45
                       MOVE 0 TO INK-1
                       MOVE 0 TO INK-K
                   END-IF
               END-IF
           END-PERFORM.

       DRAW-TOWER.
      *    Seen from the pavement, so it narrows on the way up.
           COMPUTE WIDE = 0.86 - LEAN * V + 0.012 * KICK
           COMPUTE S = (U + 0.22) / WIDE
           COMPUTE T = (V + 1.2) / WIDE
           IF FUNCTION ABS(S) < 1.0 AND V < 0.94
               MOVE 1 TO INK-K
               MOVE 0 TO INK-1
               MOVE 0 TO INK-2
               IF S > 0.86 OR V > 0.90
                   MOVE 0.70 TO INK-K
                   MOVE 0.80 TO INK-1
               ELSE
                   PERFORM DRAW-WINDOW
               END-IF
           ELSE
               MOVE 0 TO LIT
           END-IF.

       DRAW-WINDOW.
      *    40 windows across: five digits of eight.
           COMPUTE CELL-X = FUNCTION INTEGER((S + 0.94) * 22.6)
           COMPUTE CELL-Y = FUNCTION INTEGER(T * 21)
           COMPUTE IN-X = (S + 0.94) * 22.6 - CELL-X
           COMPUTE IN-Y = T * 21 - CELL-Y
           COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
               FUNCTION SIN(CELL-X * 12.9898 + CELL-Y * 78.233
               + FUNCTION INTEGER(BEAT-AT) * 3.11) * 43758.5))
           IF SNARE > 0.5 AND DICE < MOVE-IN-RATE
               MOVE 1 TO LIT
           END-IF
      *    Somebody jumped to the middle of the verse: catch up.
           IF HAS-BEEN-CALLED = 0
               MOVE 1 TO HAS-BEEN-CALLED
               IF DICE < SCENE-AGE * 2 * MOVE-IN-RATE * 0.7
                   MOVE 1 TO LIT
               END-IF
           END-IF
           MOVE COUNTER TO SHOWN-DIGITS
           COMPUTE SPOT-X = (CELL-X + 0.5) / 8
           COMPUTE SPOT-Y = (CELL-Y - 23.5) / 8
           MOVE 0 TO BULB
           IF SPOT-Y > 0 AND < 1
               CALL "DRAW-TEXT" USING SHOWN-TEXT SPOT BULB
           END-IF
           IF IN-X > 0.18 AND < 0.82 AND IN-Y > 0.16 AND < 0.84
               EVALUATE TRUE
                   WHEN BULB > 0.5
                       MOVE 0 TO INK-K
                       MOVE 0 TO INK-1
                       MOVE 1 TO INK-2
                   WHEN SPOT-Y > -0.15 AND < 1.12
                       MOVE 0.86 TO INK-K
                   WHEN LIT > 0.5
                       MOVE 0 TO INK-K
                       MOVE 0.05 TO INK-1
                       IF IN-Y < 0.40
                           MOVE 0.35 TO INK-2
                       END-IF
                   WHEN OTHER
                       MOVE 0.80 TO INK-K
                       MOVE 0.60 TO INK-1
               END-EVALUATE
           END-IF.

       DRAW-BOOMBOX.
      *    On the ledge across the street, doing the actual work.
           IF V < -0.80
               MOVE 1 TO INK-K
               IF V > -0.83
                   MOVE 0.3 TO INK-K
               END-IF
           END-IF
           COMPUTE S = (U - 1.12) / (1 + 0.03 * KICK)
           COMPUTE T = (V + 0.52) / (1 + 0.03 * KICK)
           COMPUTE D = FUNCTION MAX(FUNCTION ABS(S) - 0.50
                       FUNCTION ABS(T) - 0.25)
      *    The handle.
           IF T > 0.20 AND T < 0.42 AND FUNCTION ABS(S) < 0.36
               AND (T > 0.37 OR FUNCTION ABS(S) > 0.32)
               MOVE 1 TO INK-K
           END-IF
           IF D < 0
               MOVE 1 TO INK-K
               MOVE 0 TO INK-2
               MOVE 0 TO INK-1
               IF D < -0.016
                   MOVE 0 TO INK-K
                   MOVE 0.75 TO INK-2
               END-IF
               PERFORM DRAW-SPEAKER
           END-IF.

       DRAW-SPEAKER.
           COMPUTE D = FUNCTION SQRT((FUNCTION ABS(S) - 0.31) ** 2
                     + (T + 0.04) ** 2)
           IF D < 0.165
               MOVE 1 TO INK-K
               COMPUTE D = D / (1 + 0.22 * KICK + 0.12 * BASS)
               IF D < 0.135 AND D > 0.055
                   COMPUTE INK-K = 0.45 + 0.35 * FUNCTION SIN(D * 190)
                   MOVE 0.6 TO INK-1
                   MOVE 0 TO INK-2
               END-IF
               IF D < 0.045
                   MOVE 0 TO INK-K
                   MOVE 0 TO INK-2
               END-IF
           END-IF
      *    The cassette and the dial.
           IF FUNCTION ABS(S) < 0.12 AND T < 0.06 AND T > -0.17
               MOVE 1 TO INK-K
               IF FUNCTION ABS(S) < 0.10 AND T < 0.04 AND T > -0.15
                   MOVE 0.05 TO INK-K
                   MOVE 0 TO INK-2
                   COMPUTE D = FUNCTION SQRT((FUNCTION ABS(S) - 0.05)
                       ** 2 + (T + 0.05) ** 2)
                   IF D < 0.028 AND D > 0.012
                       MOVE 1 TO INK-K
                   END-IF
               END-IF
           END-IF
           IF T > 0.13 AND T < 0.20 AND FUNCTION ABS(S) < 0.44
               MOVE 0 TO INK-K
               MOVE 0 TO INK-2
               IF FUNCTION MOD(S * 22, 1) < 0.18 AND T > 0.155
                   MOVE 1 TO INK-K
               END-IF
               IF FUNCTION ABS(S - 0.30 * FUNCTION SIN(BAR-AT)) < 0.012
                   MOVE 1 TO INK-2
                   MOVE 0 TO INK-K
               END-IF
           END-IF.
