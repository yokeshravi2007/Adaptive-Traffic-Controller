`timescale 1ns / 1ps

module green_wave_coordinator (
    input wire clk,
    input wire rst_n,

    // Junction A status
    input wire a_ns_green,

    // Emergency control
    input wire emergency,

    // Signal to Junction B
    output reg b_ns_start
);

    parameter GREEN_WAVE_DELAY = 5;

    reg [15:0] delay_count;
    reg a_previous;
    reg waiting;

    always @(posedge clk) begin

        if (!rst_n) begin
            delay_count <= 0;
            a_previous <= 0;
            waiting <= 0;
            b_ns_start <= 0;
        end

        else if (emergency) begin
            delay_count <= 0;
            a_previous <= 0;
            waiting <= 0;
            b_ns_start <= 0;
        end

        else begin

            // Default: make start signal a one-clock pulse
            b_ns_start <= 0;

            // Detect the beginning of Junction A NS green
            if (a_ns_green && !a_previous) begin
                delay_count <= 0;
                waiting <= 1;
            end

            // Count the configured delay
            else if (waiting) begin

                if (delay_count >= GREEN_WAVE_DELAY - 1) begin
                    b_ns_start <= 1;
                    waiting <= 0;
                    delay_count <= 0;
                end

                else begin
                    delay_count <= delay_count + 1;
                end

            end

            // Remember previous Junction A signal
            a_previous <= a_ns_green;

        end
    end

endmodule
