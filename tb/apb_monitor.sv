`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:31:05 AM
// Design Name: 
// Module Name: apb_monitor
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

module apb_monitor #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32
)(
    input wire                    PCLK,
    input wire                    PRESETn,

    input wire [ADDR_WIDTH-1:0]   PADDR,
    input wire                    PSEL,
    input wire                    PENABLE,
    input wire                    PWRITE,
    input wire [DATA_WIDTH-1:0]   PWDATA,
    input wire [DATA_WIDTH-1:0]   PRDATA,
    input wire                    PREADY
);

    always @(posedge PCLK) begin
        if (PRESETn) begin
            if (PSEL && PENABLE && PREADY) begin
                if (PWRITE)
                    $display("[MONITOR] WRITE Addr=%h Data=%h Time=%0t",
                              PADDR, PWDATA, $time);
                else
                    $display("[MONITOR] READ  Addr=%h Data=%h Time=%0t",
                              PADDR, PRDATA, $time);
            end
        end
    end

endmodule

`default_nettype wire