`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:26:18 AM
// Design Name: 
// Module Name: apb_slave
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

module apb_slave_ram #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32,
    parameter DEPTH = 256,
    parameter WAIT_CYCLES = 2
)(
    input  wire                    PCLK,
    input  wire                    PRESETn,

    input  wire [ADDR_WIDTH-1:0]   PADDR,
    input  wire                    PSEL,
    input  wire                    PENABLE,
    input  wire                    PWRITE,
    input  wire [DATA_WIDTH-1:0]   PWDATA,
    output wire [DATA_WIDTH-1:0]   PRDATA,
    output reg                     PREADY,
    output wire                    PSLVERR
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    wire access;
    assign access = PSEL && PENABLE;

    wire [$clog2(DEPTH)-1:0] addr_index;
    assign addr_index = PADDR[$clog2(DEPTH)+1:2];

    // Wait state counter
    reg [3:0] wait_count;

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            wait_count <= 0;
            PREADY <= 1;
        end else begin
            if (access) begin
                if (wait_count < WAIT_CYCLES) begin
                    wait_count <= wait_count + 1;
                    PREADY <= 0;
                end else begin
                    PREADY <= 1;
                    wait_count <= 0;
                end
            end else begin
                wait_count <= 0;
                PREADY <= 1;
            end
        end
    end

    // Write
    always_ff @(posedge PCLK) begin
        if (access && PWRITE && PREADY)
            mem[addr_index] <= PWDATA;
    end

    // Read (combinational)
    assign PRDATA = mem[addr_index];

    assign PSLVERR = 1'b0;

endmodule

`default_nettype wire