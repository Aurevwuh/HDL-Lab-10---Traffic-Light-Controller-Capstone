`timescale 1ns / 1ps

module school_zone_controller(
    input clk,
    input reset,
    input ped_request,
    input school_zone,
    output reg [2:0] main_light,
    output reg [2:0] side_light,
    output reg walk_light
);
    localparam RED = 3'b100;
    localparam YELLOW = 3'b010;
    localparam GREEN = 3'b001;

    localparam MAIN_GREEN = 2'd0;
    localparam MAIN_YELLOW = 2'd1;
    localparam SIDE_GREEN = 2'd2;
    localparam SIDE_YELLOW = 2'd3;

    localparam MAIN_GREEN_NORMAL_TICKS = 4'd6;
    localparam MAIN_GREEN_ZONE_TICKS  = 4'd4;
    localparam MAIN_GREEN_REQUEST_TICKS   = 4'd3;
    localparam MAIN_GREEN_ZONE_REQ_TICKS  = 4'd2;
    localparam YELLOW_TICKS = 4'd2;
    localparam SIDE_GREEN_NORMAL_TICKS = 4'd4;
    localparam SIDE_GREEN_ZONE_TICKS  = 4'd6;

    reg [1:0] state;
    reg [3:0] timer;
    reg [3:0] limit;

    always @(*) begin
        case (state)
            MAIN_GREEN: begin
                main_light = GREEN;
                side_light = RED;
                walk_light = 1'b0;
                if (ped_request)
                    limit = school_zone ? MAIN_GREEN_ZONE_REQ_TICKS : MAIN_GREEN_REQUEST_TICKS;
                else
                    limit = school_zone ? MAIN_GREEN_ZONE_TICKS : MAIN_GREEN_NORMAL_TICKS;
            end
            MAIN_YELLOW: begin
                main_light = YELLOW;
                side_light = RED;
                walk_light = 1'b0;
                limit = YELLOW_TICKS;
            end
            SIDE_GREEN: begin
                main_light = RED;
                side_light = GREEN;
                walk_light = 1'b1;
                limit = school_zone ? SIDE_GREEN_ZONE_TICKS : SIDE_GREEN_NORMAL_TICKS;
            end
            SIDE_YELLOW: begin
                main_light = RED;
                side_light = YELLOW;
                walk_light = 1'b0;
                limit = YELLOW_TICKS;
            end
            default: begin
                main_light = GREEN;
                side_light = RED;
                walk_light = 1'b0;
                limit = MAIN_GREEN_NORMAL_TICKS;
            end
        endcase
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= MAIN_GREEN;
            timer <= 4'd0;
        end else if (timer >= limit - 4'd1) begin
            timer <= 4'd0;
            case (state)
                MAIN_GREEN:   state <= MAIN_YELLOW;
                MAIN_YELLOW:  state <= SIDE_GREEN;
                SIDE_GREEN:   state <= SIDE_YELLOW;
                SIDE_YELLOW:  state <= MAIN_GREEN;
                default:      state <= MAIN_GREEN;
            endcase
        end else begin
            timer <= timer + 4'd1;
        end
    end
endmodule
