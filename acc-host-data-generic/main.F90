! nvfortran -acc: a generic call whose actual argument is named in
! !$ACC HOST_DATA USE_DEVICE fails to resolve (S-0155 "Could not resolve
! generic procedure") unless an !$ACC DATA construct naming the same
! variable lexically encloses the HOST_DATA construct in the same routine.
!
! Expected: SUB_FAIL compiles and the call resolves to RECV2 (rank 2; there
! is no DEVICE specific).
! Observed (23.11, 24.7, 26.5, 26.9, 26.11): S-0155 in SUB_FAIL; -Mdetail says
! that double precision(:,:) is not compatible with double precision(:,:).
! SUB_OK (same call inside !$ACC DATA PRESENT) compiles; calling the
! specific RECV2 directly also compiles; -cuda does not change the result.
!
! Same problem as ../pgi1 (2023).

MODULE M

INTERFACE RECV
  MODULE PROCEDURE RECV1, RECV2
END INTERFACE

CONTAINS

SUBROUTINE RECV1 (P, KREQ)
REAL(KIND=8) :: P(:)
INTEGER, OPTIONAL, INTENT(OUT) :: KREQ
PRINT *, "RECV1", SIZE (P)
END SUBROUTINE

SUBROUTINE RECV2 (P, KREQ)
REAL(KIND=8) :: P(:,:)
INTEGER, OPTIONAL, INTENT(OUT) :: KREQ
PRINT *, "RECV2", SIZE (P)
END SUBROUTINE

#ifndef NO_FAIL
SUBROUTINE SUB_FAIL (P, LD)
REAL(KIND=8) :: P(:,:)
LOGICAL :: LD
INTEGER :: IREQ

!$ACC HOST_DATA USE_DEVICE (P) IF (LD)
CALL RECV (P, KREQ=IREQ)
!$ACC END HOST_DATA

END SUBROUTINE
#endif

SUBROUTINE SUB_OK (P, LD)
REAL(KIND=8) :: P(:,:)
LOGICAL :: LD
INTEGER :: IREQ

!$ACC DATA PRESENT (P) IF (LD)
!$ACC HOST_DATA USE_DEVICE (P) IF (LD)
CALL RECV (P, KREQ=IREQ)
!$ACC END HOST_DATA
!$ACC END DATA

END SUBROUTINE

END MODULE

PROGRAM MAIN
USE M
REAL(KIND=8) :: P(10,10)
CALL SUB_OK (P, .FALSE.)
END PROGRAM
