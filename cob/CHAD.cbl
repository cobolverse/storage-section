       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHAD-DOT.
      *----------------------------------------------------------------
      * One chad: a small oblong, tumbling. CHADS filled in its record.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X                    COMP-1.
       01 Y                    COMP-1.
       01 SX                   COMP-1.
       01 SY                   COMP-1.
       LINKAGE SECTION.
       01 CHAD.
          05 CHAD-TURN         COMP-1.
          05 CHAD-FLIP         COMP-1.
          05 CHAD-KIND         COMP-1.
       01 POINT-AT.
          05 POINT-X           COMP-1.
          05 POINT-Y           COMP-1.
       01 PLATE-OUT.
          05 INK-1             COMP-1.
          05 INK-2             COMP-1.
          05 INK-K             COMP-1.
          05 COVER             COMP-1.
       PROCEDURE DIVISION USING CHAD POINT-AT PLATE-OUT.
       MAIN-LINE.
           COMPUTE X = 2 * POINT-X - 1
           COMPUTE Y = 2 * POINT-Y - 1
           COMPUTE SX = X * FUNCTION COS(CHAD-TURN)
                      + Y * FUNCTION SIN(CHAD-TURN)
           COMPUTE SY = Y * FUNCTION COS(CHAD-TURN)
                      - X * FUNCTION SIN(CHAD-TURN)
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
           MOVE 0 TO COVER
           IF FUNCTION ABS(SX) < 0.36
               AND FUNCTION ABS(SY) < 0.12 + 0.62
                   * FUNCTION ABS(CHAD-FLIP)
               MOVE 1 TO COVER
               IF CHAD-KIND > 1.5
                   MOVE 1 TO INK-1
               END-IF
               IF CHAD-KIND > 0.5 AND < 1.5
                   MOVE 1 TO INK-K
               END-IF
           END-IF
           GOBACK.
