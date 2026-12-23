       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRAMES.
      *----------------------------------------------------------------
      * Verse 2. IS INITIAL starts over on every bar. IS RECURSIVE
      * keeps going down, and every call opens a frame of its own.
      * DEPTH comes from DIRECTOR.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 SHRINK               COMP-1 VALUE 0.62.
          88 SHRINK-RANGE      VALUE 0.35 THRU 0.85.
       01 TWIST                COMP-1 VALUE 0.16.
          88 TWIST-RANGE       VALUE -0.8 THRU 0.8.
       01 SWAY                 COMP-1 VALUE 0.10.
          88 SWAY-RANGE        VALUE 0 THRU 0.40.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 N                    PIC S9(9) COMP-5.
       01 LEVEL-NO             COMP-1.
       01 PART                 COMP-1.
       01 SIZE-OF              COMP-1.
       01 ANGLE                COMP-1.
       01 CA                   COMP-1.
       01 SA                   COMP-1.
       01 CX                   COMP-1.
       01 CY                   COMP-1.
       01 X                    COMP-1.
       01 Y                    COMP-1.
       01 D                    COMP-1.
       01 EDGE                 COMP-1.
       01 KIND                 COMP-1.
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           COMPUTE PART = DEPTH - FUNCTION INTEGER(DEPTH)
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
           PERFORM VARYING N FROM 0 BY 1 UNTIL N > 11
               PERFORM OPEN-FRAME
               IF D < 0
                   PERFORM PAINT-FRAME
               END-IF
           END-PERFORM
           GOBACK.

       OPEN-FRAME.
      *    Frame N is SHRINK times the size of the one that called it.
           COMPUTE LEVEL-NO = N + FUNCTION INTEGER(DEPTH)
           COMPUTE SIZE-OF = 2.6 * FUNCTION EXP((N - PART)
                           * FUNCTION LOG(SHRINK))
           COMPUTE ANGLE = (N - PART) * TWIST
                         + 0.03 * FUNCTION SIN(BEAT-AT * 0.785)
           COMPUTE CX = SWAY * FUNCTION SIN((N - PART) * 0.9
                      + CLOCK * 0.6) * (1 - SIZE-OF / 2.6)
           COMPUTE CY = 0.10 + SWAY * FUNCTION COS((N - PART) * 0.7
                      + CLOCK * 0.5) * (1 - SIZE-OF / 2.6)
           COMPUTE CA = FUNCTION COS(ANGLE)
           COMPUTE SA = FUNCTION SIN(ANGLE)
           COMPUTE X = ((U - CX) * CA + (V - CY) * SA) / SIZE-OF
           COMPUTE Y = ((V - CY) * CA - (U - CX) * SA) / SIZE-OF
           COMPUTE D = FUNCTION MAX(FUNCTION ABS(X) - 1
                       FUNCTION ABS(Y) - 0.72).

       PAINT-FRAME.
      *    Its own copy of everything: no two frames share a plate.
           COMPUTE KIND = FUNCTION MOD(LEVEL-NO, 4)
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
           COMPUTE EDGE = 0 - D
           EVALUATE TRUE
               WHEN KIND < 0.5
                   COMPUTE INK-1 = 0.95 - 1.5 * EDGE
               WHEN KIND < 1.5
                   COMPUTE INK-2 = 0.14 + 0.9 * EDGE
               WHEN KIND < 2.5
                   COMPUTE INK-2 = 0.95 - 1.2 * EDGE
               WHEN OTHER
                   COMPUTE INK-1 = 0.12 + 0.8 * EDGE
           END-EVALUATE
      *    The title bar, three buttons, and the border.
           IF Y > 0.60
               MOVE 0 TO INK-1
               MOVE 0 TO INK-2
               MOVE 1 TO INK-K
               COMPUTE D = FUNCTION INTEGER((X + 0.97) / 0.10)
               IF D < 3 AND FUNCTION SQRT((X + 0.92 - D * 0.10) ** 2
                   + (Y - 0.66) ** 2) < 0.030
                   MOVE 0 TO INK-K
                   IF D < 0.5
                       MOVE 1 TO INK-2
                   END-IF
               END-IF
           END-IF
           IF EDGE < 0.020
               MOVE 1 TO INK-K
           END-IF
      *    The caller's frame is a little darker under its callee.
           IF KICK > 0.02 AND N = 0
               COMPUTE INK-K = FUNCTION MAX(INK-K, KICK * 0.10)
           END-IF.
