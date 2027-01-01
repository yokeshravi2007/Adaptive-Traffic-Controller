`timescale 1ns / 1ps

module junction_b (
    input wire clk,
    input wire rst_n,

    // Green-wave coordination
    input wire b_ns_start,

    // Pedestrian control
    input wire pedestrian_grant,

    // Emergency control
    input wire emergency,

    // Traffic light outputs
    output reg ns_green,
    output reg ns_yellow,
    output reg ew_green,
    output reg ew_yellow,
    output reg all_red,

    // Status output
    output reg pedestrian_active
);

    // State definitions
    localparam ALL_RED_INIT = 3'd0;
    localparam NS_GREEN     = 3'd1;
    localparam NS_YELLOW    = 3'd2;
    localparam ALL_RED_1    = 3'd3;
    localparam EW_GREEN     = 3'd4;
    localparam EW_YELLOW    = 3'd5;
    localparam ALL_RED_2    = 3'd6;
    localparam PED_CROSSING = 3'd7;

    // Timing values in clock cycles
    parameter NS_TIME      = 10;
    parameter EW_TIME      = 10;
    parameter YELLOW_TIME  = 3;
    parameter RED_TIME     = 2;
    parameter PED_TIME     = 5;

    reg [2:0] state;
    reg [15:0] count;

    // Sequential logic
    always @(posedge clk) begin

        if (!rst_n) begin
            state <= ALL_RED_INIT;
            count <= 0;
        end

        else if (emergency) begin
            state <= ALL_RED_INIT;
            count <= 0;
        end

        else begin

            case (state)

                ALL_RED_INIT: begin
                    count <= 0;

                    if (b_ns_start)
                        state <= NS_GREEN;
                end

                NS_GREEN: begin
                    if (count >= NS_TIME - 1) begin
                        state <= NS_YELLOW;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                NS_YELLOW: begin
                    if (count >= YELLOW_TIME - 1) begin
                        state <= ALL_RED_1;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                ALL_RED_1: begin
                    if (pedestrian_grant) begin
                        state <= PED_CROSSING;
                        count <= 0;
                    end
                    else if (count >= RED_TIME - 1) begin
                        state <= EW_GREEN;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                EW_GREEN: begin
                    if (count >= EW_TIME - 1) begin
                        state <= EW_YELLOW;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                EW_YELLOW: begin
                    if (count >= YELLOW_TIME - 1) begin
                        state <= ALL_RED_2;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                ALL_RED_2: begin
                    if (pedestrian_grant) begin
                        state <= PED_CROSSING;
                        count <= 0;
                    end
                    else if (count >= RED_TIME - 1) begin
                        state <= ALL_RED_INIT;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                PED_CROSSING: begin
                    if (count >= PED_TIME - 1) begin
                        state <= ALL_RED_INIT;
                        count <= 0;
                    end
                    else
                        count <= count + 1;
                end

                default: begin
                    state <= ALL_RED_INIT;
                    count <= 0;
                end

            endcase
        end
    end

    // Output logic
    always @( *) begin

        ns_green = 0;
        ns_yellow = 0;
        ew_green = 0;
        ew_yellow = 0;
        all_red = 0;
        pedestrian_active = 0;

        case (state)

            NS_GREEN:
                ns_green = 1;

            NS_YELLOW:
                ns_yellow = 1;

            EW_GREEN:
                ew_green = 1;

            EW_YELLOW:
                ew_yellow = 1;

            PED_CROSSING: begin
                all_red = 1;
                pedestrian_active = 1;
            end

            ALL_RED_INIT,
            ALL_RED_1,
            ALL_RED_2: begin
                all_red = 1;
            end

            default:
                all_red = 1;

        endcase

        // Emergency always forces all-red outputs
        if (emergency) begin
            ns_green = 0;
            ns_yellow = 0;
            ew_green = 0;
            ew_yellow = 0;
            all_red = 1;
            pedestrian_active = 0;
        end

    end

endmodule
