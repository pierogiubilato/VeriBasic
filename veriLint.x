echo Launching Verilator for linting with timing
verilator --lint-only -j 0  -Wno-fatal -Wno-VARHIDDEN --timing -I./src/sim/ -I./src/syn/ ./src/sim/top.sv