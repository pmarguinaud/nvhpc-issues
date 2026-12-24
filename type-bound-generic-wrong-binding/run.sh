#!/bin/bash

set -x

# Fails: prints A%S instead of B%Q
nvfortran -o main.x main.F90 && ./main.x

# Workaround: Q declared before the GENERIC
nvfortran -DNO_FAIL -o main.x main.F90 && ./main.x
