       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRESS.
      *----------------------------------------------------------------
      * Prints the picture. The scene hands over three plates, one per
      * ink. Each goes through a screen of dots at its own angle, and
      * is laid on the paper a little out of line, as cheap record
      * sleeves are. Then the words are pasted on top.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 DOTS                 COMP-1 VALUE 150.
          88 DOTS-RANGE        VALUE 20 THRU 300.
       01 MISPRINT             COMP-1 VALUE 3.
          88 MISPRINT-RANGE    VALUE 0 THRU 30.
       01 GRAIN                COMP-1 VALUE 0.35.
          88 GRAIN-RANGE       VALUE 0 THRU 1.
       01 INK-TURN             COMP-1 VALUE 0.
          88 INK-TURN-RANGE    VALUE 0 THRU 1.
       01 GHOST                COMP-1 VALUE 0.12.
          88 GHOST-RANGE       VALUE 0 THRU 0.97.
       01 LETTER-SIZE          COMP-1 VALUE 0.088.
          88 LETTER-SIZE-RANGE VALUE 0.03 THRU 0.20.
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 AT-X                 COMP-1.
       01 AT-Y                 COMP-1.
       01 PUSH-X               COMP-1.
       01 PUSH-Y               COMP-1.
       01 COL-NO               PIC S9(9) COMP-5.
       01 ROW-NO               PIC S9(9) COMP-5.
       01 DENSITY              COMP-1.
       01 ANGLE                COMP-1.
       01 COVER                COMP-1.
       01 SX                   COMP-1.
       01 SY                   COMP-1.
       01 SHARP                COMP-1.
       01 DICE                 COMP-1.
       01 STRIP                COMP-1.
       01 R                    COMP-1.
       01 G                    COMP-1.
       01 B                    COMP-1.
       01 GREY                 COMP-1.
       01 TC                   COMP-1.
       01 TS                   COMP-1.
       01 WIDE                 COMP-1.
       01 POP                  COMP-1.
       01 TILT                 COMP-1.
       01 LX                   COMP-1.
       01 LY                   COMP-1.
       01 D                    COMP-1.
       01 HOLE                 COMP-1.
       01 BULB                 COMP-1.
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       LINKAGE SECTION.
       01 PRESS-ORDER.
          05 SCREEN-W          COMP-1.
          05 SCREEN-H          COMP-1.
          05 BEAT-AT           COMP-1.
          05 KICK              COMP-1.
          05 SCRATCH           COMP-1.
          05 SHUTTER           COMP-1.
       01 INKS.
          05 PAPER-R           COMP-1.
          05 PAPER-G           COMP-1.
          05 PAPER-B           COMP-1.
          05 INK-1-R           COMP-1.
          05 INK-1-G           COMP-1.
          05 INK-1-B           COMP-1.
          05 INK-2-R           COMP-1.
          05 INK-2-G           COMP-1.
          05 INK-2-B           COMP-1.
          05 INK-K-R           COMP-1.
          05 INK-K-G           COMP-1.
          05 INK-K-B           COMP-1.
       01 SUNG.
          05 SUNG-TOP          PIC X(30).
          05 SUNG-BOTTOM       PIC X(30).
          05 SUNG-AGE          COMP-1.
          05 TOP-SIZE          COMP-1.
          05 BOTTOM-SIZE       COMP-1.
       01 PLATE.
          05 PLATE-ROW         OCCURS 2160.
             10 PLATE-COL      OCCURS 3840.
                15 PLATE-1     COMP-1.
                15 PLATE-2     COMP-1.
                15 PLATE-K     COMP-1.
       01 LAST-FRAME.
          05 LAST-ROW          OCCURS 2160.
             10 LAST-COL       OCCURS 3840.
                15 LAST-R      COMP-1.
                15 LAST-G      COMP-1.
                15 LAST-B      COMP-1.
       01 PIXEL.
          05 PIXEL-X           COMP-1.
          05 PIXEL-Y           COMP-1.
       01 COLOR-OUT.
          05 OUT-R             COMP-1.
          05 OUT-G             COMP-1.
          05 OUT-B             COMP-1.
       PROCEDURE DIVISION USING PRESS-ORDER INKS SUNG PLATE LAST-FRAME
                                PIXEL COLOR-OUT.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM FEED-PAPER
           PERFORM LAY-INKS
           PERFORM PASTE-WORDS
           PERFORM CLOSE-SHUTTER
           PERFORM TURN-INKS
           PERFORM KEEP-GHOST
           GOBACK.

       FEED-PAPER.
      *    A scratch tears the paper into strips and drags them.
           COMPUTE STRIP = FUNCTION INTEGER(V * 7 + 0.4 * U + 20)
           COMPUTE DICE = FUNCTION SIN(STRIP * 91.7
                        + FUNCTION INTEGER(BEAT-AT * 8) * 7.3)
           COMPUTE AT-X = PIXEL-X + DICE * SCRATCH * SCREEN-H * 0.30
           MOVE PIXEL-Y TO AT-Y
      *    How sharp a dot can be depends on how many pixels it gets.
           COMPUTE SHARP = FUNCTION MAX(1.2,
                   FUNCTION MIN(6, SCREEN-H / DOTS * 0.55))
           COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
               FUNCTION SIN(FUNCTION INTEGER(PIXEL-X * 0.7) * 12.9898
               + FUNCTION INTEGER(PIXEL-Y * 0.7) * 78.233) * 43758.5)).

       LAY-INKS.
           COMPUTE GREY = 1 - 0.05 * GRAIN * DICE
           COMPUTE R = PAPER-R * GREY
           COMPUTE G = PAPER-G * GREY
           COMPUTE B = PAPER-B * GREY

           COMPUTE PUSH-X = MISPRINT * (1 + KICK) * SCREEN-H / 1000
           COMPUTE PUSH-Y = 0 - PUSH-X * 0.6
           PERFORM FIND-PLATE
           MOVE PLATE-1 (ROW-NO, COL-NO) TO DENSITY
           MOVE 0.26 TO ANGLE
           PERFORM SCREEN-INK
           COMPUTE R = R * (1 - COVER * (1 - INK-1-R))
           COMPUTE G = G * (1 - COVER * (1 - INK-1-G))
           COMPUTE B = B * (1 - COVER * (1 - INK-1-B))

           COMPUTE PUSH-X = 0 - PUSH-X
           COMPUTE PUSH-Y = PUSH-X * 0.3
           PERFORM FIND-PLATE
           MOVE PLATE-2 (ROW-NO, COL-NO) TO DENSITY
           MOVE 1.31 TO ANGLE
           PERFORM SCREEN-INK
           COMPUTE R = R * (1 - COVER * (1 - INK-2-R))
           COMPUTE G = G * (1 - COVER * (1 - INK-2-G))
           COMPUTE B = B * (1 - COVER * (1 - INK-2-B))

           MOVE 0 TO PUSH-X
           MOVE 0 TO PUSH-Y
           PERFORM FIND-PLATE
           MOVE PLATE-K (ROW-NO, COL-NO) TO DENSITY
           MOVE 0.785 TO ANGLE
           PERFORM SCREEN-INK
           COMPUTE R = R * (1 - COVER) + INK-K-R * COVER
           COMPUTE G = G * (1 - COVER) + INK-K-G * COVER
           COMPUTE B = B * (1 - COVER) + INK-K-B * COVER.

       FIND-PLATE.
           COMPUTE COL-NO = 1 + FUNCTION INTEGER(FUNCTION MAX(0,
                   FUNCTION MIN(SCREEN-W - 1, AT-X + PUSH-X)))
           COMPUTE ROW-NO = 1 + FUNCTION INTEGER(FUNCTION MAX(0,
                   FUNCTION MIN(SCREEN-H - 1, AT-Y + PUSH-Y))).

       SCREEN-INK.
      *    DENSITY decides how big the dots are, ANGLE how they line up.
           COMPUTE SX = (PIXEL-X * FUNCTION COS(ANGLE)
                       + PIXEL-Y * FUNCTION SIN(ANGLE))
                      / SCREEN-H * DOTS * 3.14159265
           COMPUTE SY = (PIXEL-Y * FUNCTION COS(ANGLE)
                       - PIXEL-X * FUNCTION SIN(ANGLE))
                      / SCREEN-H * DOTS * 3.14159265
           COMPUTE COVER = 0.5 + SHARP * (DENSITY * 1.1 - 0.05
               - 0.5 - 0.25 * (FUNCTION COS(SX) + FUNCTION COS(SY)))
           IF DENSITY > 0.97
               MOVE 1 TO COVER
           END-IF
           IF DENSITY < 0.03
               MOVE 0 TO COVER
           END-IF
           COMPUTE COVER = FUNCTION MAX(0, FUNCTION MIN(1, COVER))
                         * (1 - GRAIN * 0.35 * DICE * DICE).

       PASTE-WORDS.
      *    Two strips of label tape: the call, and the answer.
           COMPUTE WIDE = FUNCTION MIN(LETTER-SIZE,
                   2 * SCREEN-W / SCREEN-H / 33)
           IF TOP-SIZE > 0
               COMPUTE POP = FUNCTION EXP(0 - SUNG-AGE * 26)
               COMPUTE TILT = 0.012 + 0.05 * POP
               COMPUTE LX = (U + V * TILT) / WIDE + TOP-SIZE / 2
               COMPUTE LY = (V + 0.60 - U * TILT + 0.30 * POP) / WIDE
               COMPUTE D = FUNCTION MAX(
                   FUNCTION ABS(LX - TOP-SIZE / 2) - TOP-SIZE / 2 - 0.5
                   FUNCTION ABS(LY) - 0.80)
               IF D < 0
                   PERFORM TOP-STRIP
               END-IF
           END-IF
           IF BOTTOM-SIZE > 0
               COMPUTE POP = FUNCTION EXP(0 -
                       FUNCTION MAX(0, SUNG-AGE - 0.06) * 26)
               COMPUTE TILT = -0.010 - 0.05 * POP
               COMPUTE LX = (U + V * TILT) / WIDE + BOTTOM-SIZE / 2
               COMPUTE LY = (V + 0.79 - U * TILT + 0.40 * POP) / WIDE
               COMPUTE D = FUNCTION MAX(
                   FUNCTION ABS(LX - BOTTOM-SIZE / 2)
                       - BOTTOM-SIZE / 2 - 0.5
                   FUNCTION ABS(LY) - 0.80)
               IF D < 0
                   PERFORM BOTTOM-STRIP
               END-IF
           END-IF.

       TOP-STRIP.
           MOVE PAPER-R TO R
           MOVE PAPER-G TO G
           MOVE PAPER-B TO B
           IF D > -0.10
               PERFORM KEY-SOLID
           END-IF
           MOVE LX TO SPOT-X
           COMPUTE SPOT-Y = LY + 0.5
           MOVE 0 TO BULB
           IF SPOT-X > 0 AND < 30 AND SPOT-Y > 0 AND < 1
               CALL "DRAW-TEXT" USING SUNG-TOP SPOT BULB
           END-IF
           IF BULB > 0.5
               PERFORM KEY-SOLID
           END-IF.

       BOTTOM-STRIP.
           PERFORM KEY-SOLID
           IF D > -0.14
               MOVE PAPER-R TO R
               MOVE PAPER-G TO G
               MOVE PAPER-B TO B
           END-IF
           MOVE LX TO SPOT-X
           COMPUTE SPOT-Y = LY + 0.5
           MOVE 0 TO BULB
           IF SPOT-X > 0 AND < 30 AND SPOT-Y > 0 AND < 1
               CALL "DRAW-TEXT" USING SUNG-BOTTOM SPOT BULB
           END-IF
           IF BULB > 0.5
               MOVE PAPER-R TO R
               MOVE PAPER-G TO G
               MOVE PAPER-B TO B
           END-IF.

       KEY-SOLID.
           MOVE INK-K-R TO R
           MOVE INK-K-G TO G
           MOVE INK-K-B TO B.

       CLOSE-SHUTTER.
      *    STOP RUN: the tube closes to a line, and the line to a dot.
           IF SHUTTER > 0
               COMPUTE HOLE = FUNCTION MAX(0.006, 1 - SHUTTER * 2.2)
               COMPUTE D = FUNCTION ABS(V) - HOLE
               COMPUTE HOLE = 1.8 * FUNCTION MAX(0, FUNCTION MIN(1,
                       (0.92 - SHUTTER) * 2.6)) + 0.006
               IF D > 0 OR FUNCTION ABS(U) > HOLE OR SHUTTER > 0.98
                   PERFORM KEY-SOLID
               ELSE
                   IF SHUTTER > 0.40
                       MOVE PAPER-R TO R
                       MOVE PAPER-G TO G
                       MOVE PAPER-B TO B
                   END-IF
               END-IF
           END-IF.

       TURN-INKS.
      *    Turn every colour around the greys.
           COMPUTE GREY = (R + G + B) / 3
           COMPUTE TC = FUNCTION COS(INK-TURN * 6.2831853)
           COMPUTE TS = FUNCTION SIN(INK-TURN * 6.2831853) * 0.57735
           COMPUTE OUT-R = GREY + (R - GREY) * TC + (B - G) * TS
           COMPUTE OUT-G = GREY + (G - GREY) * TC + (R - B) * TS
           COMPUTE OUT-B = GREY + (B - GREY) * TC + (G - R) * TS.

       KEEP-GHOST.
      *    LAST-FRAME is the sheet before this one.
           COMPUTE COL-NO = 1 + FUNCTION INTEGER(PIXEL-X)
           COMPUTE ROW-NO = 1 + FUNCTION INTEGER(PIXEL-Y)
           COMPUTE OUT-R = OUT-R + GHOST
                         * (LAST-R (ROW-NO, COL-NO) - OUT-R)
           COMPUTE OUT-G = OUT-G + GHOST
                         * (LAST-G (ROW-NO, COL-NO) - OUT-G)
           COMPUTE OUT-B = OUT-B + GHOST
                         * (LAST-B (ROW-NO, COL-NO) - OUT-B).
