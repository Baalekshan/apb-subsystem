`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 12:36:16 PM
// Design Name: 
// Module Name: apb_gpio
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

module apb_gpio #(
    parameter DATA_WIDTH = 32
)(
    input  wire                  PCLK,
    input  wire                  PRESETn,
    input  wire                  PSEL,
    input  wire                  PENABLE,
    input  wire                  PWRITE,
    input  wire [31:0]           PWDATA,
    output reg  [31:0]           PRDATA,
    output wire                  PREADY,
    output wire                  PSLVERR
);

    reg [31:0] gpio_reg;

    assign PREADY  = 1'b1;
    assign PSLVERR = 1'b0;

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            gpio_reg <= 0;
        else if (PSEL && PENABLE && PWRITE)
            gpio_reg <= PWDATA;
    end

    always_comb begin
        PRDATA = gpio_reg;
    end

endmodule

`default_nettype wire
