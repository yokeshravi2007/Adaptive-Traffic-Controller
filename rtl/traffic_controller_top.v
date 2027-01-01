`timescale 1ns / 1ps

module traffic_controller_top (

    input wire clk,
    input wire rst_n,

    // Emergency input
    input wire emergency_in,

    // Pedestrian requests
    input wire request_a,
    input wire request_b,

    // Junction A traffic outputs
    output wire a_ns_green,
    output wire a_ns_yellow,
    output wire a_ew_green,
    output wire a_ew_yellow,
    output wire a_all_red,
    output wire a_pedestrian_active,

    // Junction B traffic outputs
    output wire b_ns_green,
    output wire b_ns_yellow,
    output wire b_ew_green,
    output wire b_ew_yellow,
    output wire b_all_red,
    output wire b_pedestrian_active

);

    // Internal control signals
    wire emergency_active;
    wire b_ns_start;

    wire pedestrian_grant_a;
    wire pedestrian_grant_b;

    // ---------------------------------
    // 1. Emergency Controller
    // ---------------------------------

    emergency_controller EC (

        .clk(clk),
        .rst_n(rst_n),
        .emergency_in(emergency_in),
        .emergency_active(emergency_active)

    );

    // ---------------------------------
    // 2. Green Wave Coordinator
    // ---------------------------------

    green_wave_coordinator GWC (

        .clk(clk),
        .rst_n(rst_n),
        .a_ns_green(a_ns_green),
        .emergency(emergency_active),
        .b_ns_start(b_ns_start)

    );

    // ---------------------------------
    // 3. Pedestrian Arbiter
    // ---------------------------------

    pedestrian_arbiter PA (

        .clk(clk),
        .rst_n(rst_n),

        .request_a(request_a),
        .request_b(request_b),

        .a_all_red(a_all_red),
        .b_all_red(b_all_red),

        .emergency(emergency_active),

        .grant_a(pedestrian_grant_a),
        .grant_b(pedestrian_grant_b)

    );

    // ---------------------------------
    // 4. Junction A Controller
    // ---------------------------------

    junction_a JA (

        .clk(clk),
        .rst_n(rst_n),

        .pedestrian_grant(pedestrian_grant_a),
        .emergency(emergency_active),

        .ns_green(a_ns_green),
        .ns_yellow(a_ns_yellow),
        .ew_green(a_ew_green),
        .ew_yellow(a_ew_yellow),
        .all_red(a_all_red),

        .pedestrian_active(a_pedestrian_active)

    );

    // ---------------------------------
    // 5. Junction B Controller
    // ---------------------------------

    junction_b JB (

        .clk(clk),
        .rst_n(rst_n),

        .b_ns_start(b_ns_start),

        .pedestrian_grant(pedestrian_grant_b),
        .emergency(emergency_active),

        .ns_green(b_ns_green),
        .ns_yellow(b_ns_yellow),
        .ew_green(b_ew_green),
        .ew_yellow(b_ew_yellow),
        .all_red(b_all_red),

        .pedestrian_active(b_pedestrian_active)

    );

endmodule

