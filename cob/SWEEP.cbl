       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWEEP.
      *----------------------------------------------------------------
      * The bridge. A dump of WS-RECORD, and INITIALIZE wiping it:
      * letters go to SPACES, numbers to ZEROS, FILLER is skipped.
      * Then REPLACING NUMERIC DATA BY 7, and at last TO VALUE.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 CELL-SIZE            COMP-1 VALUE 0.142.
          88 CELL-SIZE-RANGE   VALUE 0.06 THRU 0.40.
       01 CHURN                COMP-1 VALUE 2.
          88 CHURN-RANGE       VALUE 0 THRU 16.
       01 JUNK PIC X(38) VALUE
             "QZ#K&W@XJ%7B?RVN$D*MG!UL+PHTCE=YAFOIS3".
       01 VALUES-TEXT PIC X(28) VALUE
             "STORAGE 00042###SECTION00092".
       LOCAL-STORAGE SECTION.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 X                    COMP-1.
       01 Y                    COMP-1.
       01 COL-NO               COMP-1.
       01 ROW-NO               COMP-1.
       01 AT-COL               PIC S9(9) COMP-5.
       01 PICK                 PIC S9(9) COMP-5.
       01 DICE                 COMP-1.
       01 PHASE                COMP-1.
       01 FRONT                COMP-1.
       01 GAP                  COMP-1.
       01 STAGE-NO             COMP-1.
       01 BULB                 COMP-1.
       01 KIND                 PIC S9(9) COMP-5.
          88 IS-LETTERS        VALUE 1.
          88 IS-NUMBERS        VALUE 2.
          88 IS-FILLER         VALUE 3.
       01 GLYPH                PIC X(1).
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
           PERFORM FIND-CELL
           PERFORM FIND-FRONT
           PERFORM CHOOSE-GLYPH
           PERFORM PRINT-GLYPH
           PERFORM DRAW-SQUEEGEE
           GOBACK.

       FIND-CELL.
      *    The dump leans back a little.
           COMPUTE Y = V / (1 - 0.10 * V)
           COMPUTE X = U / (1 - 0.10 * V)
           COMPUTE COL-NO = FUNCTION INTEGER(X / CELL-SIZE + 14)
           COMPUTE ROW-NO = FUNCTION INTEGER(Y / CELL-SIZE + 40)
           COMPUTE SPOT-X = X / CELL-SIZE + 14 - COL-NO
           COMPUTE SPOT-Y = Y / CELL-SIZE + 40 - ROW-NO
           COMPUTE AT-COL = FUNCTION MOD(COL-NO, 28) + 1
           EVALUATE TRUE
               WHEN AT-COL < 9    SET IS-LETTERS TO TRUE
               WHEN AT-COL < 14   SET IS-NUMBERS TO TRUE
               WHEN AT-COL < 17   SET IS-FILLER TO TRUE
               WHEN AT-COL < 24   SET IS-LETTERS TO TRUE
               WHEN OTHER         SET IS-NUMBERS TO TRUE
           END-EVALUATE.

       FIND-FRONT.
      *    One wipe every bar and a half: halftime, so no hurry.
           COMPUTE STAGE-NO = FUNCTION INTEGER(SCENE-AGE / 1.5)
           COMPUTE PHASE = SCENE-AGE / 1.5 - STAGE-NO
           COMPUTE PHASE = PHASE * PHASE * (3 - 2 * PHASE)
           COMPUTE FRONT = -2.4 + 4.8 * PHASE
           COMPUTE GAP = X + 0.22 * Y - FRONT
           IF GAP > 0
               SUBTRACT 1 FROM STAGE-NO
           END-IF.

       CHOOSE-GLYPH.
           COMPUTE DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
               FUNCTION SIN(COL-NO * 12.9898 + ROW-NO * 78.233
               + FUNCTION INTEGER(BEAT-AT * CHURN / 2
               + COL-NO * 0.37) * 5.17) * 43758.5))
           COMPUTE PICK = 1 + FUNCTION INTEGER(DICE * 37.9)
           MOVE JUNK (PICK:1) TO GLYPH
           IF NOT IS-FILLER
               EVALUATE TRUE
                   WHEN STAGE-NO < 0
                       CONTINUE
                   WHEN STAGE-NO > 2.5
                       MOVE VALUES-TEXT (AT-COL:1) TO GLYPH
                   WHEN IS-LETTERS
                       MOVE SPACE TO GLYPH
                   WHEN STAGE-NO > 0.5 AND < 1.5
                       MOVE "7" TO GLYPH
                   WHEN OTHER
                       MOVE "0" TO GLYPH
               END-EVALUATE
           END-IF.

       PRINT-GLYPH.
           MOVE 0 TO BULB
           CALL "DRAW-TEXT" USING GLYPH SPOT BULB
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
      *    Listing paper: every other pair of rows is tinted.
           IF FUNCTION MOD(ROW-NO, 4) < 1.5
               MOVE 0.16 TO INK-1
           END-IF
           EVALUATE TRUE
               WHEN IS-FILLER
                   MOVE 0.72 TO INK-1
                   IF BULB > 0.5
                       MOVE 0 TO INK-1
                   END-IF
               WHEN BULB > 0.5 AND IS-NUMBERS
                   MOVE 0 TO INK-1
                   MOVE 1 TO INK-2
                   IF STAGE-NO < 0
                       MOVE 0.5 TO INK-1
                       MOVE 0.4 TO INK-2
                   END-IF
               WHEN BULB > 0.5
                   MOVE 1 TO INK-K
               WHEN IS-LETTERS AND STAGE-NO > -0.5 AND < 2.5
      *            A space is a byte too: X"20", drawn as a dot.
                   IF (SPOT-X - 0.5) ** 2 + (SPOT-Y - 0.5) ** 2 < 0.008
                       MOVE 0.7 TO INK-1
                   END-IF
           END-EVALUATE.

       DRAW-SQUEEGEE.
           IF GAP > 0 AND GAP < 0.34
               MOVE 0 TO INK-1
               MOVE 0 TO INK-K
               MOVE 1 TO INK-2
               IF GAP < 0.07
                   MOVE 1 TO INK-K
               END-IF
               IF GAP > 0.30
                   MOVE 0.8 TO INK-K
               END-IF
           END-IF
           IF GAP > -0.5 AND GAP < 0 AND BULB < 0.5
               COMPUTE INK-2 = FUNCTION MAX(INK-2,
                       0.5 * (1 + GAP * 2))
           END-IF.
