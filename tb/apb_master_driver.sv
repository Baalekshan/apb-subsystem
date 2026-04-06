`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:30:33 AM
// Design Name: 
// Module Name: apb_master_driver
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

`default_nettype none

module apb_master_driver #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32
)(
    input  wire                    PCLK,
    input  wire                    PRESETn,

    output reg                     start,
    output reg                     write,
    output reg [ADDR_WIDTH-1:0]    addr,
    output reg [DATA_WIDTH-1:0]    wdata,
    input  wire [DATA_WIDTH-1:0]   rdata,
    input  wire                    done
);

    task apb_write(input [ADDR_WIDTH-1:0] a,
                   input [DATA_WIDTH-1:0] d);
    begin
        @(posedge PCLK);
        addr  <= a;
        wdata <= d;
        write <= 1;
        start <= 1;

        @(posedge PCLK);
        start <= 0;

        wait(done);
        @(posedge PCLK);

        $display("[DRIVER] WRITE Addr=%h Data=%h", a, d);
    end
    endtask


    task apb_read(input [ADDR_WIDTH-1:0] a);
    begin
        @(posedge PCLK);
        addr  <= a;
        write <= 0;
        start <= 1;

        @(posedge PCLK);
        start <= 0;

        wait(done);
        @(posedge PCLK);

        $display("[DRIVER] READ Addr=%h Data=%h", a, rdata);
    end
    endtask

endmodule

`default_nettype wire
