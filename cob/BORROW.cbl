       IDENTIFICATION DIVISION.
       PROGRAM-ID. BORROW.
      *----------------------------------------------------------------
      * The outro. LINKAGE SECTION is an empty box at the end of a
      * wire. What shows in it belongs to the caller.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 WIRE-SWING           COMP-1 VALUE 0.24.
          88 WIRE-SWING-RANGE  VALUE 0 THRU 0.80.
       01 PULSES-PER-BAR       COMP-1 VALUE 2.
          88 PULSES-RANGE      VALUE 0.5 THRU 8.
       01 STARS                COMP-1 VALUE 0.05.
          88 STARS-RANGE       VALUE 0 THRU 0.50.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 D                    COMP-1.
       01 T                    COMP-1.
       01 WIRE-Y               COMP-1.
       01 SLOPE                COMP-1.
       01 PULSE-AT             COMP-1.
       01 GLOW                 COMP-1.
       01 LOAN                 COMP-1.
       01 BX                   COMP-1.
       01 BY-Y                 COMP-1.
       01 CELL-X               COMP-1.
       01 CELL-Y               COMP-1.
       01 DICE                 COMP-1.
       01 BULB                 COMP-1.
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM DRAW-NIGHT
           PERFORM DRAW-CALLER
           PERFORM DRAW-WIRE
           PERFORM DRAW-BOX
           GOBACK.

       DRAW-NIGHT.
           MOVE 0 TO INK-2
           COMPUTE INK-1 = 0.98 - 0.20 * (V + 1)
           COMPUTE INK-K = 0.62 + 0.18 * V
           COMPUTE CELL-X = FUNCTION INTEGER(U * 14)
           COMPUTE CELL-Y = FUNCTION INTEGER(V * 14)
           COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
               FUNCTION SIN(CELL-X * 12.9898 + CELL-Y * 78.233)
               * 43758.5))
           COMPUTE D = FUNCTION SQRT(
                 (U * 14 - CELL-X - 0.2 - 0.6 * DICE) ** 2
               + (V * 14 - CELL-Y - 0.5) ** 2)
           IF DICE < STARS AND D < 0.10 + 0.05 * FUNCTION SIN(
               CLOCK * 2 + DICE * 900)
               MOVE 0 TO INK-1
               MOVE 0 TO INK-K
           END-IF.

       DRAW-CALLER.
      *    Whoever owns the bytes: a lit building, half off the page.
           COMPUTE T = 0 - 1.05
           IF U < T AND V < 0.62
               MOVE 1 TO INK-K
               COMPUTE CELL-X = FUNCTION INTEGER((U + 4) * 12)
               COMPUTE CELL-Y = FUNCTION INTEGER((V + 4) * 9)
               COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
                   FUNCTION SIN(CELL-X * 7.13 + CELL-Y * 31.7) * 758.5))
               IF FUNCTION MOD((U + 4) * 12, 1) > 0.35
                   AND FUNCTION MOD((V + 4) * 9, 1) > 0.40
                   AND DICE > 0.30 AND U < T - 0.05 AND V < 0.54
                   MOVE 0 TO INK-K
                   MOVE 0 TO INK-1
                   IF DICE > 0.72
                       MOVE 0.8 TO INK-2
                   END-IF
               END-IF
           END-IF.

       DRAW-WIRE.
           COMPUTE T = (U + 1.05) / 1.55
           COMPUTE PULSE-AT = FUNCTION MOD(BAR-AT * PULSES-PER-BAR, 1)
           COMPUTE LOAN = FUNCTION MAX(0, 1 - 1.4 * PULSE-AT)
           IF T > 0 AND < 1
               COMPUTE WIRE-Y = 0.10 + WIRE-SWING
                   * FUNCTION SIN(T * 6.2832) * FUNCTION COS(
                   CLOCK * 0.7) - 0.30 * T * (1 - T) * 2
               COMPUTE SLOPE = WIRE-SWING * 4.05
                   * FUNCTION COS(T * 6.2832) * FUNCTION COS(
                   CLOCK * 0.7) - 0.39 * (1 - 2 * T)
               COMPUTE D = FUNCTION ABS(V - WIRE-Y)
                   / FUNCTION SQRT(1 + SLOPE * SLOPE)
               COMPUTE GLOW = FUNCTION EXP(0 - 90 * (T - PULSE-AT) ** 2)
               IF D < 0.17
                   COMPUTE INK-K = INK-K * (1 - GLOW * (1 - D * 5.9))
                   COMPUTE INK-1 = INK-1 * (1 - GLOW * (1 - D * 5.9))
                   COMPUTE INK-2 = GLOW * (1 - D * 5.9)
               END-IF
               IF D < 0.016 + 0.020 * GLOW
                   MOVE 0 TO INK-1
                   MOVE 0 TO INK-K
                   MOVE GLOW TO INK-2
               END-IF
           END-IF.

       DRAW-BOX.
      *    PIC X(8), and not one byte of it is ours.
           COMPUTE BX = U - 0.98
           COMPUTE BY-Y = V - 0.10
           COMPUTE D = FUNCTION MAX(FUNCTION ABS(BX) - 0.48
                       FUNCTION ABS(BY-Y) - 0.26)
           IF D < 0
               COMPUTE INK-1 = 1 - LOAN
               COMPUTE INK-K = 0.75 * (1 - LOAN)
               COMPUTE INK-2 = LOAN * 0.9
               COMPUTE SPOT-X = (BX + 0.44) / 0.11
               COMPUTE SPOT-Y = (BY-Y + 0.075) / 0.15
               MOVE 0 TO BULB
               IF SPOT-Y > 0 AND < 1 AND SPOT-X > 0 AND < 8
                   IF LOAN > 0.25
                       CALL "DRAW-TEXT" USING "THE DATA" SPOT BULB
                   ELSE
                       CALL "DRAW-TEXT" USING "0 BYTES " SPOT BULB
                   END-IF
               END-IF
               IF BULB > 0.5
                   MOVE 0 TO INK-1
                   MOVE 0 TO INK-2
                   MOVE 0 TO INK-K
                   IF LOAN > 0.25
                       MOVE 1 TO INK-K
                   END-IF
               END-IF
           END-IF
      *    A dashed outline: only the shape is declared here.
           IF FUNCTION ABS(D) < 0.012
               MOVE 1 TO INK-K
               IF FUNCTION MOD(BX + BY-Y + CLOCK * 0.08, 0.10) < 0.06
                   MOVE 0 TO INK-K
                   MOVE 0 TO INK-1
                   MOVE 0 TO INK-2
               END-IF
           END-IF.
