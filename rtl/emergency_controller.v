`timescale 1ns / 1ps

module emergency_controller (
    input wire clk,
    input wire rst_n,

    // External emergency input
    input wire emergency_in,

    // Emergency override outputs
    output reg emergency_active
);

    // Two-stage synchronizer
    reg emergency_sync1;
    reg emergency_sync2;

    always @(posedge clk) begin

        if (!rst_n) begin
            emergency_sync1 <= 0;
            emergency_sync2 <= 0;
            emergency_active <= 0;
        end

        else begin

            // Synchronize external emergency input
            emergency_sync1 <= emergency_in;
            emergency_sync2 <= emergency_sync1;

            // Activate emergency override
            emergency_active <= emergency_sync2;

        end
    end

endmodule
