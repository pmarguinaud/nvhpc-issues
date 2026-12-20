#!/bin/bash

set -x

# Fails: NVFORTRAN-S-0155 Could not find allocated-variable index for symbol - yd
nvfortran -acc=gpu -gpu=cc70 -Minfo=accel -o main.x main.F90

# Workaround: PRESENT() evaluated outside the compute construct
nvfortran -acc=gpu -gpu=cc70 -Minfo=accel -DNO_FAIL -o main.x main.F90 && ./main.x
