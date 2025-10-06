`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/22/2025 07:26:00 PM
// Design Name: 
// Module Name: rx_shift_serializer
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module can_rx_serializer (
    input  wire clk,
    input  wire rst,
    input  wire sample_tick,
    input  wire rx,
    output reg  frame_done,
    output reg  stuff_error,
    output reg  [127:0] raw_frame
);

	// always@(sys_clk)begin
	// 	if(sys_clk==4'd10)clk=~clk;
	// 	else sys_clk=sys_clk+1;
	// end

    reg [3:0] state;
    localparam IDLE    = 0,
               SOF     = 1,
               RECEIVE = 2,
               EOF     = 3;

    reg [6:0] bit_cnt;
    reg [2:0] stuff_cnt;
    reg last_bit;
    reg skip_next;

    reg sampled_rx_bit;
    reg sample_tick_flag; // flag to store if sample_tick happened

    // Latch incoming sample_tick and rx bit for unphased clk
    always @ (*) begin
        if (rst) begin
            sample_tick_flag <= 0;
            sampled_rx_bit   <= 1'b1; // default idle recessive
        end else begin
            // Set flag if sample_tick observed
            if (sample_tick) begin
                sample_tick_flag <= 1;
                sampled_rx_bit <= rx;
            end else if (sample_tick_flag) begin
                // Hold flag until state machine consumes it and clears
                sampled_rx_bit <= sampled_rx_bit; // hold value
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state       <= IDLE;
            frame_done  <= 0;
            raw_frame   <= 0;
            bit_cnt     <= 0;
            stuff_cnt   <= 0;
            last_bit    <= 1'b1;
            skip_next   <= 0;
            stuff_error <= 0;
            sample_tick_flag <= 0; // clear flag on reset
        end else begin
            if (sample_tick_flag) begin
                case(state)
                    IDLE: begin
                        frame_done <= 0;
                        if (sampled_rx_bit == 0) begin
                            state      <= SOF;
                            raw_frame  <= 0;
                            bit_cnt    <= 0;
                            stuff_cnt  <= 1;
                            last_bit   <= 0;
                            skip_next  <= 0;
                            stuff_error<= 0;
                        end
                    end

                    SOF: begin
                        state <= RECEIVE;
                    end

                    RECEIVE: begin
                        if (skip_next) begin
                            skip_next <= 0;
                        end else begin
                            raw_frame <= {raw_frame[126:0], sampled_rx_bit};
                            bit_cnt   <= bit_cnt + 1;

                            if (sampled_rx_bit == last_bit) begin
                                stuff_cnt <= stuff_cnt + 1;
                                if (stuff_cnt == 5) begin
                                    skip_next <= 1;
                                    stuff_cnt <= 0;
                                end
                            end else begin
                                stuff_cnt <= 1;
                            end
                            last_bit <= sampled_rx_bit;
                        end
                        if (last_bit == 1 && stuff_cnt >= 7) begin
                            state      <= EOF;
                            frame_done <= 1;
                        end
                    end

                    EOF: begin
                        // Hold EOF until reset
                    end
                endcase

                // Clear sample_tick_flag once processed
                sample_tick_flag <= 0;
            end
        end
    end

    always @(*) begin
        stuff_error = 0;
        if (state == RECEIVE && stuff_cnt > 5) begin
            stuff_error = 1;
        end
    end

endmodule

