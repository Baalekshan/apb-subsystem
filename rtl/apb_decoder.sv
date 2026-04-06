`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 12:35:59 PM
// Design Name: 
// Module Name: apb_decoder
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


`timescale 1ns / 1ps
`default_nettype none

module apb_decoder (
    input  wire [15:0] PADDR,
    input  wire        PSEL,
    output wire        PSEL_RAM,
    output wire        PSEL_GPIO,
    output wire        PSEL_TIMER
);

    assign PSEL_RAM   = PSEL && (PADDR[15:12] == 4'h0);
    assign PSEL_GPIO  = PSEL && (PADDR[15:12] == 4'h1);
    assign PSEL_TIMER = PSEL && (PADDR[15:12] == 4'h2);

endmodule

`default_nettype wire
