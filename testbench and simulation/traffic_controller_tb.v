
`timescale 1ns/1ps

module traffic_controller_tb;

    // Testbench inputs
    reg clk;
    reg rst_n;
    reg emergency_in;
    reg request_a;
    reg request_b;

    // Junction A outputs
    wire a_ns_green;
    wire a_ns_yellow;
    wire a_ew_green;
    wire a_ew_yellow;
    wire a_all_red;
    wire a_pedestrian_active;

    // Junction B outputs
    wire b_ns_green;
    wire b_ns_yellow;
    wire b_ew_green;
    wire b_ew_yellow;
    wire b_all_red;
    wire b_pedestrian_active;

    integer test_count;

    // Instantiate top-level design
    traffic_controller_top DUT (
        .clk(clk),
        .rst_n(rst_n),
        .emergency_in(emergency_in),
        .request_a(request_a),
        .request_b(request_b),

        .a_ns_green(a_ns_green),
        .a_ns_yellow(a_ns_yellow),
        .a_ew_green(a_ew_green),
        .a_ew_yellow(a_ew_yellow),
        .a_all_red(a_all_red),
        .a_pedestrian_active(a_pedestrian_active),

        .b_ns_green(b_ns_green),
        .b_ns_yellow(b_ns_yellow),
        .b_ew_green(b_ew_green),
        .b_ew_yellow(b_ew_yellow),
        .b_all_red(b_all_red),
        .b_pedestrian_active(b_pedestrian_active)
    );

    // Generate clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check that conflicting signals are never green together
    task check_safety;
    begin
        if (a_ns_green && a_ew_green) begin
            $display("FAIL: Junction A has conflicting green signals");
            $finish;
        end

        if (b_ns_green && b_ew_green) begin
            $display("FAIL: Junction B has conflicting green signals");
            $finish;
        end
    end
    endtask

    // Test sequence
    initial begin

        test_count = 0;

        rst_n = 0;
        emergency_in = 0;
        request_a = 0;
        request_b = 0;

        $display("--------------------------------");
        $display("TRAFFIC CONTROLLER TEST STARTED");
        $display("--------------------------------");

        // Test 1: Reset
        test_count = test_count + 1;
        repeat (2) @(posedge clk);
        #1;

        if (a_all_red && b_all_red)
            $display("TEST 1 PASS: Both junctions reset to all-red");
        else begin
            $display("TEST 1 FAIL: Reset output incorrect");
            $finish;
        end

        rst_n = 1;

        // Test 2: Normal traffic operation
        test_count = test_count + 1;
        repeat (15) begin
            @(negedge clk);
            #1;
            check_safety;
        end

        $display("TEST 2 PASS: No conflicting green signals observed");

        // Test 3: Junction A pedestrian request
        test_count = test_count + 1;
        request_a = 1;

        repeat (15) @(negedge clk);

        request_a = 0;
        $display("TEST 3: Junction A pedestrian request applied");

        // Test 4: Junction B pedestrian request
        test_count = test_count + 1;
        request_b = 1;

        repeat (15) @(negedge clk);

        request_b = 0;
        $display("TEST 4: Junction B pedestrian request applied");

        // Test 5: Simultaneous pedestrian requests
        test_count = test_count + 1;
        request_a = 1;
        request_b = 1;

        repeat (20) @(negedge clk);

        request_a = 0;
        request_b = 0;

        $display("TEST 5: Simultaneous pedestrian requests applied");

        // Test 6: Emergency during normal operation
        test_count = test_count + 1;
        emergency_in = 1;

        // Allow emergency synchronizer to activate
        repeat (4) @(negedge clk);
        #1;

        if (a_all_red && b_all_red &&
            !a_ns_green && !a_ew_green &&
            !b_ns_green && !b_ew_green)
            $display("TEST 6 PASS: Emergency forced both junctions to all-red");
        else begin
            $display("TEST 6 FAIL: Emergency override failed");
            $finish;
        end

        // Test 7: Emergency remains active
        test_count = test_count + 1;
        repeat (5) @(negedge clk);
        #1;

        if (a_all_red && b_all_red)
            $display("TEST 7 PASS: Both junctions remain all-red");
        else begin
            $display("TEST 7 FAIL: Emergency state not maintained");
            $finish;
        end

        // Test 8: Emergency release
        test_count = test_count + 1;
        emergency_in = 0;

        repeat (5) @(negedge clk);

        $display("TEST 8: Emergency input released");

        // Test 9: Safety after emergency
        test_count = test_count + 1;
        repeat (15) begin
            @(negedge clk);
            #1;
            check_safety;
        end

        $display("TEST 9 PASS: No conflicting green signals after emergency");

        // Test 10: Reset during operation
        test_count = test_count + 1;
        rst_n = 0;

        repeat (2) @(posedge clk);
        #1;

        if (a_all_red && b_all_red)
            $display("TEST 10 PASS: Reset restores both junctions to all-red");
        else begin
            $display("TEST 10 FAIL: Reset failed");
            $finish;
        end

        $display("--------------------------------");
        $display("TEST SEQUENCE COMPLETED");
        $display("Tests executed: %0d", test_count);
        $display("--------------------------------");

        $finish;

    end

    // Display traffic signal status
    initial begin
        $monitor(
            "Time=%0t | A: NS=%b EW=%b RED=%b | B: NS=%b EW=%b RED=%b",
            $time,
            a_ns_green,
            a_ew_green,
            a_all_red,
            b_ns_green,
            b_ew_green,
            b_all_red
        );
    end

endmodule
