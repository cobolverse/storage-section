       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRACKS.
      *----------------------------------------------------------------
      * Verse 3. A slab named SHARED-AREA lies across every track:
      * that is EXTERNAL. Then it goes, and each thread keeps to its
      * own track: that is THREAD-LOCAL. A ray leaves the eye for this
      * pixel and walks until SURVEY says something is close.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 TRAIN-SPEED          COMP-1 VALUE 3.4.
          88 TRAIN-SPEED-RANGE VALUE -12 THRU 12.
       01 TRAIN-LENGTH         COMP-1 VALUE 4.0.
          88 TRAIN-LENGTH-RANGE VALUE 1 THRU 6.
       01 TRACK-GAP            COMP-1 VALUE 2.2.
          88 TRACK-GAP-RANGE   VALUE 1.7 THRU 4.
       01 EYE-HEIGHT           COMP-1 VALUE 5.4.
          88 EYE-RANGE         VALUE 3.5 THRU 12.
       LOCAL-STORAGE SECTION.
       01 STEP-NO              PIC S9(9) COMP-5.
       01 U                    COMP-1.
       01 V                    COMP-1.
       01 DX                   COMP-1.
       01 DY                   COMP-1.
       01 DZ                   COMP-1.
       01 LEN                  COMP-1.
       01 SPIN                 COMP-1.
       01 PX                   COMP-1.
       01 PY                   COMP-1.
       01 PZ                   COMP-1.
       01 WALKED               COMP-1.
       01 NEAREST              COMP-1.
       01 LANE                 COMP-1.
       01 LANE-DICE            COMP-1.
       01 SPEED                COMP-1.
       01 AX                   COMP-1.
       01 AZ                   COMP-1.
       01 QX                   COMP-1.
       01 QY                   COMP-1.
       01 QZ                   COMP-1.
       01 TRAIN                COMP-1.
       01 SLAB                 COMP-1.
       01 DARK                 COMP-1.
       01 BULB                 COMP-1.
       01 TONE                 COMP-1.
       01 SPOT.
          05 SPOT-X            COMP-1.
          05 SPOT-Y            COMP-1.
       LINKAGE SECTION.
       COPY SHOT.
       PROCEDURE DIVISION USING SHOT PIXEL PLATE-OUT.
       MAIN-LINE.
           PERFORM AIM
           MOVE 0 TO WALKED
           PERFORM VARYING STEP-NO FROM 1 BY 1 UNTIL STEP-NO > 100
               PERFORM STAND-THERE
               PERFORM SURVEY
               ADD NEAREST TO WALKED
               IF NEAREST < 0.004 OR WALKED > 60
                   EXIT PERFORM
               END-IF
           END-PERFORM
           PERFORM STAND-THERE
           PERFORM SURVEY
           PERFORM PAINT
           GOBACK.

       AIM.
           COMPUTE U = (2 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE V = (2 * PIXEL-Y - SCREEN-H) / SCREEN-H
      *    Look down by 0.62, then turn slowly.
           COMPUTE DY = V * 0.814 - 1.9 * 0.581
           COMPUTE LEN = V * 0.581 + 1.9 * 0.814
           COMPUTE SPIN = 0.62 + 0.05 * FUNCTION SIN(BAR-AT * 0.8)
                        - SCENE-AGE * 0.03
           COMPUTE DX = U * FUNCTION COS(SPIN)
                      + LEN * FUNCTION SIN(SPIN)
           COMPUTE DZ = LEN * FUNCTION COS(SPIN)
                      - U * FUNCTION SIN(SPIN)
           COMPUTE LEN = FUNCTION SQRT(DX * DX + DY * DY + DZ * DZ)
           DIVIDE LEN INTO DX
           DIVIDE LEN INTO DY
           DIVIDE LEN INTO DZ.

       STAND-THERE.
           COMPUTE PX = DX * WALKED - 4.6
           COMPUTE PY = DY * WALKED + EYE-HEIGHT
           COMPUTE PZ = DZ * WALKED - 6.2.

       FIND-LANE.
      *    One thread per track, each with a speed of its own.
           COMPUTE LANE = FUNCTION INTEGER(PX / TRACK-GAP)
           COMPUTE AX = PX - (LANE + 0.5) * TRACK-GAP
           COMPUTE LANE-DICE = FUNCTION FRACTION-PART(FUNCTION ABS(
                   FUNCTION SIN(LANE * 41.3 + 2.1) * 917.3))
           COMPUTE SPEED = TRAIN-SPEED * (0.6 + LANE-DICE)
           IF FUNCTION MOD(LANE, 2) > 0.5
               COMPUTE SPEED = 0 - SPEED
           END-IF
           COMPUTE AZ = FUNCTION MOD(PZ + SPEED * CLOCK
                      + LANE-DICE * 40, 14) - 7.

       SURVEY.
           PERFORM FIND-LANE
           COMPUTE QX = FUNCTION MAX(0, FUNCTION ABS(AX) - 0.62)
           COMPUTE QY = FUNCTION MAX(0,
                        FUNCTION ABS(PY - 0.78 - 0.05 * KICK) - 0.52)
           COMPUTE QZ = FUNCTION MAX(0,
                        FUNCTION ABS(AZ) - TRAIN-LENGTH)
           COMPUTE TRAIN = FUNCTION SQRT(QX * QX + QY * QY + QZ * QZ)
                         - 0.10
           COMPUTE SLAB = FUNCTION MAX(
                   FUNCTION ABS(PY - 2.5 - 0.10 * KICK) - 0.16
                   FUNCTION ABS(PZ - 1.6) - 1.5 * SHARED)
           IF SHARED < 0.02
               MOVE 99 TO SLAB
           END-IF
           COMPUTE NEAREST = FUNCTION MIN(PY, TRAIN)
      *    Don't walk past the edge of a track into the next one.
           COMPUTE NEAREST = FUNCTION MIN(NEAREST,
                   TRACK-GAP / 2 - FUNCTION ABS(AX) + 0.22)
           COMPUTE NEAREST = FUNCTION MIN(NEAREST, SLAB).

       PAINT.
           MOVE 0 TO INK-1
           MOVE 0 TO INK-2
           MOVE 0 TO INK-K
           EVALUATE TRUE
               WHEN WALKED > 60
                   MOVE 0.2 TO INK-1
               WHEN SLAB < 0.02
                   PERFORM PAINT-SLAB
               WHEN TRAIN < 0.03
                   PERFORM PAINT-TRAIN
               WHEN OTHER
                   PERFORM PAINT-GROUND
           END-EVALUATE
      *    Distance is paper.
           COMPUTE TONE = FUNCTION EXP(0 - (WALKED / 34) ** 2)
           MULTIPLY TONE BY INK-1
           MULTIPLY TONE BY INK-K.

       PAINT-SLAB.
           MOVE 1 TO INK-2
           IF PY < 2.60 + 0.10 * KICK
               MOVE 0.75 TO INK-K
           ELSE
               IF FUNCTION ABS(PZ - 1.6) > 1.26
                   IF FUNCTION MOD(PX + PZ, 0.8) < 0.4
                       MOVE 1 TO INK-K
                   END-IF
               ELSE
                   COMPUTE SPOT-X = FUNCTION MOD(PX + CLOCK * 0.8, 12)
                   COMPUTE SPOT-Y = (PZ - 0.95) / 1.3
                   MOVE 0 TO BULB
                   IF SPOT-Y > 0 AND < 1
                       CALL "DRAW-TEXT" USING "SHARED-AREA " SPOT BULB
                   END-IF
                   MOVE BULB TO INK-K
               END-IF
           END-IF.

       PAINT-TRAIN.
           EVALUATE TRUE
               WHEN PY > 1.33 + 0.05 * KICK
      *            The roof, with its vents.
                   MOVE 0.10 TO INK-1
                   IF FUNCTION ABS(AX) < 0.26
                       AND FUNCTION MOD(AZ, 1.6) < 0.9
                       MOVE 0.62 TO INK-1
                       IF FUNCTION MOD(AZ, 0.2) < 0.08
                           MOVE 1 TO INK-K
                       END-IF
                   END-IF
               WHEN FUNCTION ABS(AX) > 0.66
      *            The side: a stripe, and windows with a counter each.
                   MOVE 1 TO INK-1
                   MOVE 0.30 TO INK-K
                   IF PY > 0.36 AND < 0.52
                       MOVE 0 TO INK-1
                       MOVE 0 TO INK-K
                       MOVE 1 TO INK-2
                   END-IF
                   IF PY > 0.74 AND < 1.16
                       MOVE 1 TO INK-K
                       IF FUNCTION MOD(AZ, 0.8) > 0.18
                           MOVE 0 TO INK-K
                           MOVE 0 TO INK-1
                           IF FUNCTION MOD(FUNCTION INTEGER(AZ / 0.8)
                               + FUNCTION INTEGER(BEAT-AT * 2
                               * (0.5 + LANE-DICE)), 4) < 0.5
                               MOVE 1 TO INK-2
                           END-IF
                       END-IF
                   END-IF
               WHEN OTHER
      *            The front.
                   MOVE 0.75 TO INK-2
                   IF PY > 0.74 AND < 1.18 AND FUNCTION ABS(AX) < 0.48
                       MOVE 1 TO INK-K
                   END-IF
                   IF PY > 0.36 AND < 0.52 AND FUNCTION ABS(AX) > 0.34
                       MOVE 0 TO INK-2
                   END-IF
           END-EVALUATE
           PERFORM SHADE-UNDER-SLAB.

       PAINT-GROUND.
      *    Ballast, sleepers and two rails.
           COMPUTE INK-1 = 0.42 + 0.16 * FUNCTION SIN(PX * 31)
                         * FUNCTION SIN(PZ * 37)
           IF FUNCTION ABS(AX) < 0.72 AND FUNCTION MOD(PZ, 0.62) < 0.24
               MOVE 0.72 TO INK-1
               MOVE 0.38 TO INK-K
           END-IF
           IF FUNCTION ABS(FUNCTION ABS(AX) - 0.46) < 0.05
               MOVE 0 TO INK-1
               MOVE 0 TO INK-K
               IF AX > 0.46 OR (AX < 0 AND AX > -0.46)
                   MOVE 1 TO INK-K
               END-IF
           END-IF
      *    Step towards the lamp to see whether a train is in the way.
           COMPUTE DARK = 0
           ADD 0.55 TO PX
           ADD 0.62 TO PY
           PERFORM SURVEY
           IF TRAIN < 0.06
               MOVE 0.62 TO DARK
           END-IF
           SUBTRACT 0.55 FROM PX
           SUBTRACT 0.62 FROM PY
           COMPUTE INK-K = FUNCTION MAX(INK-K, DARK)
           PERFORM SHADE-UNDER-SLAB.

       SHADE-UNDER-SLAB.
           IF SHARED > 0.02 AND FUNCTION ABS(PZ - 1.6) < 1.5 * SHARED
               COMPUTE INK-K = FUNCTION MAX(INK-K, 0.55)
           END-IF.
