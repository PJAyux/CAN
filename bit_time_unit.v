`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/21/2025 07:23:40 PM
// Design Name: 
// Module Name: bit_time_unit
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


module bit_time_unit(
    input sys_clk,
    input rst,
    input wire rxd,
    output reg sample_tick,
    output reg sample_bit
    );
    reg prev_rxd;
    reg[3:0] bit_counter;
    
    parameter sync_seg=1,prop_seg=2,phase_seg1=7,phase_seg2=6,sjw=2;
    reg[1:0] seg_cnt;
    localparam bit_tq=sync_seg+prop_seg+phase_seg1+phase_seg2;
    
    always@(posedge sys_clk or posedge rst)begin
        if(rst)begin
        bit_counter<=4'b0;
        sample_bit<=1'bz;
        sample_tick<=1'b0;
        seg_cnt<=1'b0;
        prev_rxd=1'b1;
        end
        else begin
        bit_counter<=bit_counter+1;
        if(bit_counter==4'd1)seg_cnt=2'd1;
        else if (bit_counter==4'd3)seg_cnt=2'd2;
        else if (bit_counter==4'd10)seg_cnt=2'd3;
        else seg_cnt=2'd0;
        
        //sampling only at ph1-2
        if(bit_counter==4'd10)sample_tick=1'd1;
        else sample_tick=1'd0;
        
        if(rxd!=prev_rxd)begin
        //edge detected in between bit time frame
            if(bit_counter <(sync_seg+prop_seg+phase_seg1))begin
            //early edge deteced should be positioned at sync bit but only can jump sjw
                if(bit_counter>sjw)bit_counter<=bit_counter-sjw;
                else bit_counter<=0;
            end
            else begin
            //late edge detection should be sampled at next bit time frame
            if(bit_counter+sjw<bit_tq)bit_counter<=bit_counter+sjw;
            else bit_counter=bit_tq-1;
            end
            prev_rxd=rxd;
        end
        
        
        
        end
    end
endmodule
