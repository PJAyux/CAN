`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/21/2025 07:14:38 PM
// Design Name: 
// Module Name: can_bus_io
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


module can_bus_io(
    input bus_rx,
    input can_tx,
    input tx_bit,
    output bus_tx,
    output can_rx
    );
    
    assign bus_tx=(tx_bit==1'b0)?can_tx:1'bz;
    assign can_rx=bus_rx;       
endmodule
