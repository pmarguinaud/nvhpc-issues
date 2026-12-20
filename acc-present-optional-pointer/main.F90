! nvfortran: "Could not find allocated-variable index for symbol" when
! PRESENT() is applied, inside an OpenACC compute construct, to an OPTIONAL
! dummy argument of derived type that has the POINTER or ALLOCATABLE
! attribute (TYPE or CLASS alike).
!
! PRESENT() only queries whether the argument was passed; YD itself is never
! referenced on the device. Expected: compiles and prints
!   WITH    YD SUM =    100.0000
!   WITHOUT YD SUM =    0.000000
! Observed (nvfortran 23.11, 24.7, 26.11, -acc=gpu):
!   NVFORTRAN-S-0155-Compiler failed to translate accelerator region
!   (see -Minfo messages): Could not find allocated-variable index for
!   symbol - yd (main.F90: ...)
!
! Compiles fine when YD is:
!   - an OPTIONAL dummy of derived type without POINTER/ALLOCATABLE;
!   - an OPTIONAL POINTER/ALLOCATABLE dummy of intrinsic type (REAL, INTEGER);
!   - a non-OPTIONAL derived-type POINTER tested with ASSOCIATED().
! Workaround (-DNO_FAIL): evaluate PRESENT(YD) into a LOGICAL before the
! compute construct.

MODULE M

IMPLICIT NONE

TYPE :: FIELD
  REAL, POINTER :: PTR (:,:) => NULL ()
END TYPE

CONTAINS

SUBROUTINE SUB (N, NBLK, P, YD)

INTEGER :: N, NBLK
REAL, POINTER :: P (:,:)
TYPE (FIELD), POINTER, OPTIONAL :: YD   ! same with CLASS (FIELD), or ALLOCATABLE

INTEGER :: JLON, JBLK
#ifdef NO_FAIL
LOGICAL :: LLPRESENT

LLPRESENT = PRESENT (YD)
#endif

!$ACC PARALLEL LOOP GANG VECTOR COLLAPSE (2) PRESENT (P)
DO JBLK = 1, NBLK
  DO JLON = 1, N
#ifdef NO_FAIL
    IF (LLPRESENT) THEN
#else
    IF (PRESENT (YD)) THEN
#endif
      P (JLON, JBLK) = 1.
    ELSE
      P (JLON, JBLK) = 0.
    ENDIF
  ENDDO
ENDDO

END SUBROUTINE

END MODULE

PROGRAM MAIN

USE M

IMPLICIT NONE

INTEGER, PARAMETER :: N = 10, NBLK = 10
REAL, POINTER :: P (:,:)
TYPE (FIELD), POINTER :: YL

ALLOCATE (P (N, NBLK), YL)

!$ACC ENTER DATA CREATE (P)

CALL SUB (N, NBLK, P, YL)
!$ACC UPDATE HOST (P)
PRINT *, 'WITH    YD SUM = ', SUM (P)

CALL SUB (N, NBLK, P)
!$ACC UPDATE HOST (P)
PRINT *, 'WITHOUT YD SUM = ', SUM (P)

!$ACC EXIT DATA DELETE (P)

END PROGRAM
