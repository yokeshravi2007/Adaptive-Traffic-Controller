`timescale 1ns / 1ps

module pedestrian_arbiter (
    input wire clk,
    input wire rst_n,

    // Pedestrian requests
    input wire request_a,
    input wire request_b,

    // Junction status
    input wire a_all_red,
    input wire b_all_red,

    // Emergency control
    input wire emergency,

    // Grants to junctions
    output reg grant_a,
    output reg grant_b
);

    // 0 = Junction A has priority
    // 1 = Junction B has priority
    reg priority;

    // Remember pending requests
    reg pending_a;
    reg pending_b;

    // Track the currently served junction
    reg serving;
    reg serving_valid;

    always @(posedge clk) begin

        if (!rst_n) begin
            priority <= 0;
            pending_a <= 0;
            pending_b <= 0;
            grant_a <= 0;
            grant_b <= 0;
            serving <= 0;
            serving_valid <= 0;
        end

        else if (emergency) begin
            grant_a <= 0;
            grant_b <= 0;
            serving_valid <= 0;
        end

        else begin

            // Save incoming requests
            if (request_a)
                pending_a <= 1;

            if (request_b)
                pending_b <= 1;

            // Default grant outputs
            grant_a <= 0;
            grant_b <= 0;

            // Finish current service when its request is cleared
            if (serving_valid) begin

                if (serving == 0 && !request_a) begin
                    serving_valid <= 0;
                    priority <= 1;
                end

                else if (serving == 1 && !request_b) begin
                    serving_valid <= 0;
                    priority <= 0;
                end

            end

            // Select a waiting request
            else begin

                if (priority == 0) begin

                    if (pending_a && a_all_red) begin
                        grant_a <= 1;
                        pending_a <= 0;
                        serving <= 0;
                        serving_valid <= 1;
                    end

                    else if (pending_b && b_all_red) begin
                        grant_b <= 1;
                        pending_b <= 0;
                        serving <= 1;
                        serving_valid <= 1;
                    end

                end

                else begin

                    if (pending_b && b_all_red) begin
                        grant_b <= 1;
                        pending_b <= 0;
                        serving <= 1;
                        serving_valid <= 1;
                    end

                    else if (pending_a && a_all_red) begin
                        grant_a <= 1;
                        pending_a <= 0;
                        serving <= 0;
                        serving_valid <= 1;
                    end

                end

            end
        end
    end

endmodule
