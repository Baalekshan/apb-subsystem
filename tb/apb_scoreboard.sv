`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:32:15 AM
// Design Name: 
// Module Name: apb_scoreboard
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

module apb_scoreboard #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32,
    parameter DEPTH = 4096
)(
    input wire PCLK,
    input wire PRESETn
);

    reg [DATA_WIDTH-1:0] ref_mem [0:DEPTH-1];

    integer i;

    always @(negedge PRESETn) begin
        for (i = 0; i < DEPTH; i = i + 1)
            ref_mem[i] = 0;
    end

    task write_check(
        input [ADDR_WIDTH-1:0] addr,
        input [DATA_WIDTH-1:0] data
    );
        integer index;
        begin
            index = addr >> 2;
            ref_mem[index] = data;
            $display("[SCOREBOARD] WRITE Addr=%h Data=%h", addr, data);
        end
    endtask


    task read_check(
        input [ADDR_WIDTH-1:0] addr,
        input [DATA_WIDTH-1:0] data
    );
        integer index;
        begin
            index = addr >> 2;

            if (ref_mem[index] == data)
                $display("[SCOREBOARD] READ PASS Addr=%h Data=%h", addr, data);
            else
                $display("[SCOREBOARD] READ FAIL Addr=%h Expected=%h Got=%h",
                          addr, ref_mem[index], data);
        end
    endtask

endmodule

`default_nettype wire
