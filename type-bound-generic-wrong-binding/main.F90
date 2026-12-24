! nvfortran: a type-bound call runs the wrong procedure, from another type of
! another module, without any message.
!
!   nvfortran -o main.x main.F90 && ./main.x
!
! Expected (gfortran):
!   B%Q
! Observed (nvfortran 26.9 and 26.11; -O0 to -O3 with 26.11):
!   A%S
! Correct with 21.7, 22.7, 22.11, 23.11, 24.7, 26.3 and 26.5: this is a regression.
!
! X is of type B:TB, so X%Q () should call Q of module B. It calls S of module
! A, which is bound to A:TA. The binding table of TB is wrong: its entry for Q
! points to a_s_.
!
! All of these are required; removing any of them gives the expected output:
!   - module B uses TA from module A (no variable of this type is needed)
!   - TA and TB both have a binding named S
!   - TB has a GENERIC which includes S (none is needed in TA)
!   - Q is declared after this GENERIC in TB
!   - Q has the same position in TB as S in TA (here, the second)
! The names of the types, and that of the GENERIC, do not matter.
!
! Workaround (-DNO_FAIL): declare Q before the GENERIC.
!
! We found this in ecRad, the radiation scheme of IFS/ARPEGE
! (https://github.com/ecmwf-ifs/ecrad, version 1.8.0). In module
! easy_netcdf_read_mpi, the call to get_global_attribute runs get_char_matrix of
! module easy_netcdf, with the wrong arguments: segmentation fault.

MODULE A

IMPLICIT NONE

TYPE TA
CONTAINS
  PROCEDURE :: P
  PROCEDURE :: S
END TYPE TA

CONTAINS

SUBROUTINE P (SELF)
CLASS (TA) :: SELF
PRINT *, 'A%P'
END SUBROUTINE P

SUBROUTINE S (SELF)
CLASS (TA) :: SELF
PRINT *, 'A%S'
END SUBROUTINE S

END MODULE A

MODULE B

USE A, ONLY : TA

IMPLICIT NONE

TYPE TB
CONTAINS
  PROCEDURE :: S
#ifdef NO_FAIL
  PROCEDURE :: Q
#endif
  GENERIC :: G => S
#ifndef NO_FAIL
  PROCEDURE :: Q
#endif
END TYPE TB

CONTAINS

SUBROUTINE S (SELF)
CLASS (TB) :: SELF
PRINT *, 'B%S'
END SUBROUTINE S

SUBROUTINE Q (SELF)
CLASS (TB) :: SELF
PRINT *, 'B%Q'
END SUBROUTINE Q

END MODULE B

PROGRAM MAIN

USE B

IMPLICIT NONE

TYPE (TB) :: X

CALL X%Q ()

END PROGRAM MAIN
