`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:39:44 AM
// Design Name: 
// Module Name: tb_apb_slave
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

module tb_apb_slave;

    parameter ADDR_WIDTH = 16;
    parameter DATA_WIDTH = 32;
    parameter DEPTH = 256;

    reg PCLK;
    reg PRESETn;

    reg [ADDR_WIDTH-1:0] PADDR;
    reg PSEL;
    reg PENABLE;
    reg PWRITE;
    reg [DATA_WIDTH-1:0] PWDATA;
    wire [DATA_WIDTH-1:0] PRDATA;
    wire PREADY;
    wire PSLVERR;

    // Instantiate slave
    apb_slave_ram #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    // Clock
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // Reset
    initial begin
        PRESETn = 0;
        PSEL = 0;
        PENABLE = 0;
        PWRITE = 0;
        PADDR = 0;
        PWDATA = 0;
        #20;
        PRESETn = 1;
    end

    // APB Write Task
    task apb_write(input [ADDR_WIDTH-1:0] addr,
                   input [DATA_WIDTH-1:0] data);
    begin
        @(posedge PCLK);
        PADDR  <= addr;
        PWDATA <= data;
        PWRITE <= 1;
        PSEL   <= 1;
        PENABLE <= 0;     // SETUP phase

        @(posedge PCLK);
        PENABLE <= 1;     // ENABLE phase

        @(posedge PCLK);
        PSEL   <= 0;
        PENABLE <= 0;
        PWRITE <= 0;

        $display("WRITE Addr=%h Data=%h", addr, data);
    end
    endtask

    // APB Read Task
    task apb_read(input [ADDR_WIDTH-1:0] addr);
    begin
        @(posedge PCLK);
        PADDR  <= addr;
        PWRITE <= 0;
        PSEL   <= 1;
        PENABLE <= 0;     // SETUP

        @(posedge PCLK);
        PENABLE <= 1;     // ENABLE

        @(posedge PCLK);
//        @(posedge PCLK);
        $display("READ  Addr=%h Data=%h", addr, PRDATA);

        PSEL   <= 0;
        PENABLE <= 0;
    end
    endtask

    // Test sequence
    initial begin
        wait(PRESETn);

        apb_write(16'h0000, 32'hAAAA1111);
        apb_write(16'h0004, 32'hBBBB2222);
        apb_write(16'h0008, 32'hCCCC3333);

        apb_read(16'h0000);
        apb_read(16'h0004);
        apb_read(16'h0008);

        #50;
        $finish;
    end

endmodule

`default_nettype wire
