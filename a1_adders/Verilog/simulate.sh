#!/bin/sh

# Check if argument is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <top_level_module_name>"
    echo "Example: $0 and_gate"
    echo "This will synthesize using iverilog and simulate the design using gtkwave"
    exit 1
fi

# Check if the source file exists
if [ ! -f "$1" ]; then
    echo "Source file $1 not found!"
    exit 1
fi

design=$1
testbench=$2

echo "Testing:" ${design}
iverilog -o ${design}_tb ${design} ${testbench}

if [ $? -eq 0 ]; then
    echo "Simulation successful. Launching gtkwave..."
    vvp ${design}_tb
    if [ "$3" == "1" ]; then
        gtkwave dumps/${design%.*}_tb.vcd &
    fi
    rm ${design}_tb
else
    echo "Simulation failed!"
    exit 1
fi
