#!/bin/sh

if [ $# -lt 1 ]; then
    echo "Usage: $0 <testbench_module_name> [wave]"
    echo "Examples:"
    echo "  $0 adder_tb"
    echo "  $0 shifter_top_tb wave"
    exit 1
fi

TB_NAME=$1
WAVE_FLAG=$2

# 1️⃣ Find testbench (nested OR flat)
TB_FILE=$(find . -type f \
    \( -path "*/Verilog/test/${TB_NAME}.v" \
       -o -path "*/Verilog/*/test/${TB_NAME}.v" \))

if [ -z "$TB_FILE" ]; then
    echo "❌ Error: Testbench ${TB_NAME}.v not found"
    exit 1
fi

# 2️⃣ Derive design root
# If path contains /Verilog/<block>/test → design root is .../Verilog/<block>
# Else → design root is .../Verilog
case "$TB_FILE" in
    */Verilog/*/test/*)
        DESIGN_DIR=$(dirname "$(dirname "$TB_FILE")")
        ;;
    */Verilog/test/*)
        DESIGN_DIR=$(dirname "$(dirname "$(dirname "$TB_FILE")")")
        ;;
esac

echo "Testbench file : $TB_FILE"
echo "Design root    : $DESIGN_DIR"

OUT=sim_${TB_NAME}

# 3️⃣ Compile (exclude dumps)
iverilog -g2012 -s "$TB_NAME" -o "$OUT" \
    $(find "$DESIGN_DIR" -type f -name "*.v" ! -path "*/dumps/*")

if [ $? -ne 0 ]; then
    echo "❌ Compilation failed"
    exit 1
fi

echo "✅ Compilation successful"

# 4️⃣ Locate COE file
TB_COE=$(dirname "$TB_FILE")/test_vector.coe

if [ ! -f "$TB_COE" ]; then
    echo "⚠️  COE file not found: $TB_COE"
else
    echo "Using COE file: $TB_COE"
fi

# 5️⃣ Run simulation
vvp "$OUT" +COE="$TB_COE"

# 6️⃣ Optional waveform
if [ "$WAVE_FLAG" = "wave" ]; then
    VCD_FILE=$(find "$DESIGN_DIR" -name "*${TB_NAME}*.vcd" \
               -o -path "*/dumps/*${TB_NAME}*.vcd" 2>/dev/null | head -n 1)

    if [ -n "$VCD_FILE" ]; then
        echo "Opening waveform: $VCD_FILE"
        gtkwave "$VCD_FILE" &
    else
        echo "⚠️  Wave flag passed, but no VCD found"
    fi
fi

rm -f "$OUT"
