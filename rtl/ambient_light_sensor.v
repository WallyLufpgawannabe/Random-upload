// Ambient Light Sensor Interface with Moving Average Filter
// Filters noisy sensor readings and stabilizes brightness control

module ambient_light_sensor (
    input clk,
    input rst_n,
    input [DATA_WIDTH-1:0] sensor_data,
    input sensor_valid,
    output reg [DATA_WIDTH-1:0] filtered_data
);

    parameter DATA_WIDTH = 10;
    parameter FILTER_DEPTH = 8;
    parameter ACCUM_WIDTH = DATA_WIDTH + 4;  // Extra bits for accumulator

    // Shift register for moving average
    reg [DATA_WIDTH-1:0] shift_reg [0:FILTER_DEPTH-1];
    reg [ACCUM_WIDTH-1:0] accumulator;
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < FILTER_DEPTH; i = i + 1)
                shift_reg[i] <= 0;
            accumulator <= 0;
            filtered_data <= 0;
        end
        else if (sensor_valid) begin
            // Shift new data into the register
            for (i = FILTER_DEPTH - 1; i > 0; i = i - 1)
                shift_reg[i] <= shift_reg[i-1];
            shift_reg[0] <= sensor_data;

            // Recalculate accumulator with all samples
            accumulator <= shift_reg[0] + shift_reg[1] + shift_reg[2] + shift_reg[3] +
                          shift_reg[4] + shift_reg[5] + shift_reg[6] + shift_reg[7];

            // Average = accumulator / FILTER_DEPTH (divide by 8)
            filtered_data <= accumulator >> 3;  // Divide by 8 (2^3)
        end
    end

endmodule
