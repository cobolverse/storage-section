       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAPE.
      *----------------------------------------------------------------
      * The intro. A tape drive winds up before the first verse.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 REEL-SIZE            COMP-1 VALUE 0.62.
          88 REEL-SIZE-RANGE   VALUE 0.30 THRU 0.90.
       01 REEL-SPEED           COMP-1 VALUE 2.4.
          88 REEL-SPEED-RANGE  VALUE -9 THRU 9.
       01 HOLES                COMP-1 VALUE 3.
          88 HOLES-RANGE       VALUE 1 THRU 8.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 PW                   COMP-1.
       01 SIDE                 COMP-1.
       01 RX                   COMP-1.
       01 RY                   COMP-1.
       01 R                    COMP-1.
       01 A                    COMP-1.
       01 PACK                 COMP-1.
       01 D                    COMP-1.
       01 T                    COMP-1.
       01 LAMP-NO              COMP-1.
       01 LAMP-ROW             COMP-1.
       01 BULB                 COMP-1.
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           COMPUTE PW = 2 / SCREEN-H
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM DRAW-CABINET
           PERFORM DRAW-RIBBON
           PERFORM DRAW-REEL
           PERFORM DRAW-LAMPS
           IF SCENE-AGE > 4
               PERFORM DRAW-TITLE
           END-IF
           GOBACK.

       DRAW-CABINET.
           COMPUTE INK-1 = 0.34 - 0.20 * V
                 + 0.14 * FUNCTION EXP(0 - 3 * FUNCTION ABS(U))
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
      *    A brushed panel, a seam on each side, and the glass door.
           IF FUNCTION ABS(U) > 1.52
               ADD 0.35 TO INK-1
               COMPUTE INK-K = 0.30 + 0.25 * FUNCTION SIN(V * 60)
           END-IF
           COMPUTE D = FUNCTION MAX(FUNCTION ABS(U) - 1.44
                       FUNCTION ABS(V - 0.16) - 0.74)
           IF FUNCTION ABS(D) < 0.012
               MOVE 0.95 TO INK-1
           END-IF
           IF D < 0 AND FUNCTION MOD(U * 0.8 + V, 1.3) < 0.18
               SUBTRACT 0.16 FROM INK-1
           END-IF.

       DRAW-RIBBON.
      *    Off one reel, down past the head, and up to the other.
           COMPUTE T = 0.66 - 0.02 * FUNCTION SIN(CLOCK * 9)
           COMPUTE D = FUNCTION ABS(
               FUNCTION ABS(U) * 0.93 + (V + T) * 0.36 - 0.10) - 0.012
           IF V < 0 AND V > -0.62 AND FUNCTION ABS(U) > 0.10
               AND D < 0
               MOVE 1 TO INK-K
           END-IF
           COMPUTE D = FUNCTION MAX(FUNCTION ABS(U) - 0.20
                       FUNCTION ABS(V + 0.62) - 0.09)
           IF D < 0
               MOVE 0.9 TO INK-1
               MOVE 0.55 TO INK-K
               IF FUNCTION ABS(U) < 0.03
                   MOVE 0 TO INK-K
                   MOVE 0 TO INK-1
                   MOVE 1 TO INK-2
               END-IF
           END-IF.

       DRAW-REEL.
           IF U < 0
               MOVE -1 TO SIDE
           ELSE
               MOVE 1 TO SIDE
           END-IF
           COMPUTE RX = U - SIDE * 0.76
           COMPUTE RY = V - 0.17
           COMPUTE R = FUNCTION SQRT(RX * RX + RY * RY) / REEL-SIZE
           IF R < 1.03
      *        The left reel empties as the right one fills.
               COMPUTE PACK = 0.70 + SIDE * 0.13
                     * (FUNCTION MIN(4, SCENE-AGE) / 4 - 0.5) * 2
               COMPUTE A = FUNCTION ATAN(RY / (RX + 0.00001))
               IF RX < 0
                   ADD 3.14159265 TO A
               END-IF
               COMPUTE A = A + CLOCK * REEL-SPEED + KICK * 0.12
               EVALUATE TRUE
                   WHEN R > 1.0
                       MOVE 1 TO INK-K
                   WHEN R < 0.10
                       MOVE 0 TO INK-1
                       MOVE 1 TO INK-2
                       MOVE 0 TO INK-K
                   WHEN R < 0.25
                       MOVE 0.10 TO INK-1
                       MOVE 0 TO INK-K
                   WHEN R < 0.28
                       MOVE 1 TO INK-K
                   WHEN OTHER
                       COMPUTE INK-1 = 0.16 + 0.10 * FUNCTION SIN(
                           2 * A - 2 * CLOCK * REEL-SPEED)
                       MOVE 0 TO INK-K
                       IF R < PACK
                           COMPUTE INK-K = 0.72 + 0.16
                               * FUNCTION SIN(R * 260)
                           MOVE 0.7 TO INK-1
                       END-IF
      *                Spokes of the front flange, over the tape.
                       COMPUTE T = FUNCTION COS(A * HOLES)
                       IF T < -0.45 + 0.5 * FUNCTION ABS(R - 0.62)
                           OR R > 0.93
                           COMPUTE INK-1 = 0.42 + 0.3 * FUNCTION SIN(
                               2 * A - 2 * CLOCK * REEL-SPEED + 0.8)
                           MOVE 0 TO INK-K
                       END-IF
               END-EVALUATE
           END-IF.

       DRAW-LAMPS.
      *    The console: every lamp is one bit of the bar we are in.
           IF V < -0.76
               MOVE 0.92 TO INK-K
               MOVE 0.8 TO INK-1
               MOVE 0 TO INK-2
               COMPUTE LAMP-NO = FUNCTION INTEGER(U * 9)
               COMPUTE LAMP-ROW = FUNCTION INTEGER((V + 1) * 9)
               COMPUTE D = FUNCTION SQRT(
                     (U * 9 - LAMP-NO - 0.5) ** 2
                   + ((V + 1) * 9 - LAMP-ROW - 0.5) ** 2)
               IF D < 0.30
                   MOVE 0 TO INK-K
                   COMPUTE T = FUNCTION ABS(FUNCTION SIN(
                       LAMP-NO * 12.9 + LAMP-ROW * 78.2
                       + FUNCTION INTEGER(BEAT-AT * 2) * 3.7) * 437)
                   IF FUNCTION FRACTION-PART(T) > 0.55
                       MOVE 0 TO INK-1
                       MOVE 1 TO INK-2
                   ELSE
                       MOVE 0.55 TO INK-1
                       MOVE 0.3 TO INK-K
                   END-IF
               END-IF
           END-IF.

       DRAW-TITLE.
      *    The drums come in on bar four, and the name with them.
           COMPUTE T = 1 + 1.2 * FUNCTION EXP(0 - 14 * (SCENE-AGE - 4))
           COMPUTE A = 0.36 / T
           COMPUTE SPOT-X = U / T / 0.34 + 3.5
           COMPUTE SPOT-Y = (V / T - 0.22) / A
           MOVE 0 TO BULB
           IF SPOT-Y > 0 AND < 1 AND SPOT-X > 0 AND < 8
               CALL "DRAW-TEXT" USING "STORAGE " SPOT BULB
           END-IF
           IF SPOT-Y < 0.5 AND SCENE-AGE > 4.25
               COMPUTE SPOT-X = U / T / 0.34 + 3.5
               COMPUTE SPOT-Y = (V / T + 0.24) / A
               IF SPOT-Y > 0 AND < 1 AND SPOT-X > 0 AND < 8
                   CALL "DRAW-TEXT" USING "SECTION " SPOT BULB
               END-IF
           END-IF
           IF BULB > 0.5
               MOVE 0 TO INK-1
               MOVE 0 TO INK-K
               MOVE 1 TO INK-2
           END-IF.
