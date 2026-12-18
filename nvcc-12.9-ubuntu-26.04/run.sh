#!/bin/bash

# HPC SDK 26.11 lists Ubuntu 26.04 as a supported platform, but the bundled
# CUDA 12.9U1 nvcc cannot compile a trivial .cu file there:
#
# - Ubuntu 26.04 LTS, glibc 2.43, default gcc 15.2.0 (g++-14 from the
#   Ubuntu packages)
# - HPC SDK 26.11, CUDA 12.9 (nvcc V12.9.86)
#
# Expected: all compilations succeed.
# Observed:
# 1. nvcc rejects gcc 15 ("gcc versions later than 14 are not supported").
# 2. With -allow-unsupported-compiler, the gcc 15 libstdc++ headers do not
#    parse (e.g. identifier "__is_pointer" is undefined).
# 3. With g++-14 as host compiler, crt/math_functions.h conflicts with the
#    glibc >= 2.41 C23 declarations of sinpi, sinpif, cospi, cospif, rsqrt,
#    rsqrtf: "exception specification is incompatible with that of previous
#    function" (glibc declares them noexcept). CUDA 13.0 / 13.2.1 fixed this
#    in math_functions.h, but CUDA 13 cannot target Volta (cc70).
# nvc++ -cuda compiles the same file.

set -x

nvcc -c main.cu
nvcc -allow-unsupported-compiler -c main.cu
nvcc -ccbin g++-14 -c main.cu
nvc++ -cuda -c main.cu
