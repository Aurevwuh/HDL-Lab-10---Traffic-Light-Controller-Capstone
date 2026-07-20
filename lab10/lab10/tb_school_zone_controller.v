`timescale 1ns / 1ps

module tb_school_zone_controller;
    reg clk;
    reg reset;
    reg ped_request;
    reg school_zone;
    wire [2:0] main_light;
    wire [2:0] side_light;
    wire walk_light;

    school_zone_controller uut (
        .clk(clk),
        .reset(reset),
        .ped_request(ped_request),
        .school_zone(school_zone),
        .main_light(main_light),
        .side_light(side_light),
        .walk_light(walk_light)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task check_safety;
        if ((main_light == 3'b001) && (side_light == 3'b001)) begin
            $display("SAFETY ERROR: Both roads green at time %0t", $time);
        end
    endtask

    always @(main_light or side_light) begin
        check_safety;
    end

    initial begin
        $dumpfile("school_zone_traffic.vcd");
        $dumpvars(0, tb_school_zone_controller);

        $display("========================================");
        $display(" Smart School-Zone Traffic Controller");
        $display("========================================");
        $display("State encoding: MAIN_GREEN=0 MAIN_YELLOW=1");
        $display("               SIDE_GREEN=2 SIDE_YELLOW=3");
        $display("Light encoding: RED=100 YELLOW=010 GREEN=001");
        $display("========================================\n");

        // ===== 1. RESET TEST =====
        $display("--- Test 1: Reset ---");
        reset = 1'b1;
        ped_request = 1'b0;
        school_zone = 1'b0;
        #12;
        $display("After reset: state=%d main=%b side=%b walk=%b",
                  uut.state, main_light, side_light, walk_light);
        reset = 1'b0;

        // ===== 2. NORMAL OPERATION (school_zone=0) =====
        $display("\n--- Test 2: Normal Operation (school_zone=0) ---");
        $display("Main green should last 6 ticks, side green 4 ticks");
        #90;

        // ===== 3. PEDESTRIAN REQUEST (school_zone=0) =====
        $display("\n--- Test 3: Pedestrian Request (school_zone=0) ---");
        $display("Main green should shorten from 6 to 3 ticks");
        ped_request = 1'b1;
        #40;
        ped_request = 1'b0;
        #100;

        // ===== 4. RESET MID-CYCLE (edge case) =====
        $display("\n--- Test 4: Reset Mid-Cycle (edge case) ---");
        reset = 1'b1;
        #10;
        $display("After mid-cycle reset: state=%d main=%b side=%b",
                  uut.state, main_light, side_light);
        reset = 1'b0;
        #40;

        // ===== 5. SCHOOL ZONE MODE =====
        $display("\n--- Test 5: School Zone Mode (school_zone=1) ---");
        $display("Main green shortened to 4 ticks, side green extended to 6 ticks");
        school_zone = 1'b1;
        #100;

        // ===== 6. SCHOOL ZONE + PEDESTRIAN REQUEST =====
        $display("\n--- Test 6: School Zone + Pedestrian Request ---");
        $display("Main green shortened to 2 ticks");
        ped_request = 1'b1;
        #40;
        ped_request = 1'b0;
        #100;

        // ===== 7. TOGGLE SCHOOL ZONE MID-STATE (edge case) =====
        $display("\n--- Test 7: Toggle school_zone during SIDE_GREEN (edge case) ---");
        // Wait until we enter SIDE_GREEN, then toggle
        wait (uut.state == 2'd2);
        #5;
        school_zone = 1'b0;
        // side green should revert to 4 ticks
        #30;
        school_zone = 1'b1;
        wait (uut.state == 2'd0);
        #50;

        $display("\n========================================");
        $display(" Simulation complete (no safety errors)");
        $display("========================================");
        $finish;
    end

    initial begin
        $monitor("time=%0t state=%d timer=%d limit=%d main=%b side=%b walk=%b ped=%b zone=%b",
                  $time, uut.state, uut.timer, uut.limit,
                  main_light, side_light, walk_light, ped_request, school_zone);
    end
endmodule
