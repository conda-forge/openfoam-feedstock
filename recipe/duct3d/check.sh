#!/bin/bash
# Laminar flow in a square duct (a = U = nu = 1), once serial and once on two processes.
# The exact pressure gradient is 28.454 (Shah and London), a correct build is within 1 %.
# The 2412 builds print a ratio near 1.23, see issue #8.
set -e
cd "$(dirname "$0")"

check() {
    awk '/pressure gradient = / { g = $NF }
         END { r = g/28.454; printf "%s: pressure gradient / exact = %.4f\n", name, r; exit !(r > 0.97 && r < 1.03) }' name="$1" "$2"
}

blockMesh > log.blockMesh
simpleFoam > log.serial
check serial log.serial

decomposePar > log.decomposePar
mpirun -np 2 simpleFoam -parallel > log.parallel
check parallel log.parallel
