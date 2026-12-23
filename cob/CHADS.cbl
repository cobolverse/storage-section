       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHADS.
      *----------------------------------------------------------------
      * What falls out of a card punch. CALLed once per chad, not per
      * pixel: it says where the chad is, and CHAD draws it.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 FALL-SPEED           COMP-1 VALUE 0.45.
          88 FALL-SPEED-RANGE  VALUE -2 THRU 3.
       01 CHAD-SIZE            COMP-1 VALUE 0.040.
          88 CHAD-SIZE-RANGE   VALUE 0.01 THRU 0.20.
       LOCAL-STORAGE SECTION.
       01 D1                   COMP-1.
       01 D2                   COMP-1.
       01 D3                   COMP-1.
       01 X                    COMP-1.
       01 Y                    COMP-1.
       LINKAGE SECTION.
       01 WIND.
          05 SCREEN-W          COMP-1.
          05 SCREEN-H          COMP-1.
          05 CLOCK             COMP-1.
          05 KICK              COMP-1.
          05 CONFETTI          COMP-1.
       01 VERTEX.
          05 VERTEX-NO         PIC S9(9) COMP-5.
       01 PLACE.
          05 PLACE-X           COMP-1.
          05 PLACE-Y           COMP-1.
          05 PLACE-Z           COMP-1.
          05 PLACE-W           COMP-1.
       01 CHAD.
          05 CHAD-TURN         COMP-1.
          05 CHAD-FLIP         COMP-1.
          05 CHAD-KIND         COMP-1.
       01 POINT-SIZE           COMP-1.
       PROCEDURE DIVISION USING WIND VERTEX PLACE CHAD POINT-SIZE.
       MAIN-LINE.
           COMPUTE D1 = FUNCTION FRACTION-PART(FUNCTION ABS(
                   FUNCTION SIN(VERTEX-NO * 12.9898) * 4375.85))
           COMPUTE D2 = FUNCTION FRACTION-PART(FUNCTION ABS(
                   FUNCTION SIN(VERTEX-NO * 78.233) * 4375.85))
           COMPUTE D3 = FUNCTION FRACTION-PART(FUNCTION ABS(
                   FUNCTION SIN(VERTEX-NO * 37.719) * 4375.85))
           COMPUTE X = 2.2 * D1 - 1.1 + 0.06 * FUNCTION SIN(CLOCK
                     * (1 + D2) + D3 * 6)
           COMPUTE Y = 1.2 - FUNCTION MOD(CLOCK * FALL-SPEED
                     * (0.6 + 0.8 * D3) + D2 * 2.4, 2.4) + 0.03 * KICK
           MOVE X TO PLACE-X
           MOVE Y TO PLACE-Y
           MOVE 0 TO PLACE-Z
           MOVE 1 TO PLACE-W
      *    The ones that aren't wanted yet wait outside.
           IF D3 > CONFETTI
               MOVE 9 TO PLACE-X
           END-IF
           COMPUTE CHAD-TURN = CLOCK * (D2 - 0.5) * 6 + D1 * 6.28
           COMPUTE CHAD-FLIP = FUNCTION COS(CLOCK * (2 + 3 * D1)
                             + D3 * 6)
           COMPUTE CHAD-KIND = FUNCTION INTEGER(D2 * 2.99)
           COMPUTE POINT-SIZE = CHAD-SIZE * SCREEN-H * (0.6 + D3)
           GOBACK.
