#!/bin/bash

set -x

# Fails: S-0155 in SUB_FAIL
nvfortran -acc=gpu -gpu=cc70 -O1 -Mdetail -o main.x main.F90

# Works: SUB_OK only; prints "RECV2 100"
nvfortran -acc=gpu -gpu=cc70 -O1 -DNO_FAIL -o main.x main.F90 && ./main.x
