# LED Matrix with Ambient Light Sensor - Project Specifications

## Overview
This FPGA project implements an LED matrix display controller with dynamic brightness adjustment based on ambient light sensor readings.

## System Architecture

```
Ambient Light Sensor (ADC)
         |
         v
[Sensor Filter] --> [Brightness Mapper] --> [PWM Generator]
                                                    |
                                                    v
                                           [LED Matrix Controller]
                                                    |
                                                    v
                                              LED Matrix Output
```

## Specifications

### LED Matrix
- **Resolution**: 8x8 (configurable)
- **Scan Frequency**: 1000 Hz
- **Output Type**: Row-select + Column-data (common row/column patterns)
- **Refresh Rate**: ~125 Hz per row

### Ambient Light Sensor Interface
- **Input Resolution**: 10-bit (0-1023)
- **Sampling**: Valid signal driven
- **Filtering**: 8-tap moving average filter
- **Response**: Real-time adaptive

### PWM Control
- **Resolution**: 8-bit (0-255 duty cycle)
- **Frequency**: Adjustable based on system clock
- **Mapping**: Linear mapping from sensor reading to PWM duty cycle

### Clock Requirements
- **System Clock**: 50 MHz (configurable)
- **CLK_FREQ Parameter**: Set to actual clock frequency for timing calculations

## Module Descriptions

### top.v
- **Role**: System integrator
- **Ports**:
  - `clk`: System clock
  - `rst_n`: Active-low reset
  - `sensor_data`: 10-bit sensor ADC input
  - `sensor_valid`: Sensor data valid strobe
  - `row_select`: Row selection output (one-hot)
  - `col_data`: Column data output
  - `pwm_enable`: PWM control signal

### ambient_light_sensor.v
- **Role**: Sensor interface and data filtering
- **Features**:
  - Moving average filter (configurable depth)
  - Removes sensor noise
  - Outputs: Filtered 10-bit data

### brightness_controller.v
- **Role**: Maps sensor readings to PWM levels
- **Algorithm**: Linear mapping from 10-bit sensor to 8-bit PWM
- **Output**: PWM duty cycle control signal

### led_matrix_controller.v
- **Role**: LED matrix scanning and display control
- **Features**:
  - Row multiplexing
  - Column data output
  - Fixed pattern display (demo)
  - PWM-integrated brightness control

## Configuration Parameters

| Parameter | Default | Range | Description |
|-----------|---------|-------|-------------|
| MATRIX_ROWS | 8 | 1-32 | Number of rows in matrix |
| MATRIX_COLS | 8 | 1-32 | Number of columns in matrix |
| PWM_BITS | 8 | 4-16 | PWM resolution (bits) |
| SENSOR_BITS | 10 | 8-12 | Sensor resolution (bits) |
| CLK_FREQ | 50M | 1M-200M | System clock frequency (Hz) |
| FILTER_DEPTH | 8 | 2-32 | Sensor filter tap count |
| SCAN_FREQ | 1000 | 100-10000 | Matrix scan frequency (Hz) |

## Operating Ranges

### Sensor Input
- **Range**: 0-1023 (10-bit)
- **Typical Mapping**:
  - 0-100: Very dim
  - 100-400: Low light
  - 400-700: Medium light
  - 700-1023: Bright light

### PWM Output (Brightness Levels)
- **Range**: 0-255 (8-bit)
- **Mapping**: Proportional to sensor reading
- **Example**:
  - Sensor 0 → PWM 0 (off)
  - Sensor 512 → PWM 128 (50% brightness)
  - Sensor 1023 → PWM 255 (full brightness)

## Implementation Notes

1. **Timing**: All modules are synchronous to CLK_FREQ
2. **Reset**: Active-low asynchronous reset
3. **Display Pattern**: Currently hardcoded square pattern (easily modifiable)
4. **Power**: Low power design suitable for embedded systems
5. **Scalability**: Parameters allow easy adaptation to different matrix sizes

## Simulation

Run testbench with:
```bash
vsim -do tb/run_sim.do
```

Expected results:
- System initializes and stabilizes
- Sensor input changes cause brightness adjustments
- PWM output varies proportionally
- Matrix displays with adjusted brightness levels

## Synthesis

For Xilinx devices:
```bash
vivado -mode tcl -source build.tcl
```

For Intel/Altera devices:
```bash
quartus_sh -t build.tcl
```

Apply timing constraints from `constraints/constraints.xdc` to target device pins.

## Future Enhancements

1. Programmable display patterns (RAM-based)
2. Multiple color support (RGB)
3. Communication interface (SPI/I2C) for pattern updates
4. Hysteresis in brightness control to reduce flickering
5. Configurable refresh rates
6. Power management modes
