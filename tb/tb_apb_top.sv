`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:28:34 AM
// Design Name: 
// Module Name: tb_apb_top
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

module tb_apb_top;

    parameter ADDR_WIDTH = 16;
    parameter DATA_WIDTH = 32;

    reg PCLK;
    reg PRESETn;

    // Driver interface
    wire start;
    wire write;
    wire [ADDR_WIDTH-1:0] addr;
    wire [DATA_WIDTH-1:0] wdata;
    wire [DATA_WIDTH-1:0] rdata;
    wire done;

    // Clock
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // Reset
    initial begin
        PRESETn = 0;
        #20;
        PRESETn = 1;
    end

    // DUT
    apb_top dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .start(start),
        .write(write),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .done(done)
    );

    // Driver
    apb_master_driver driver (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .start(start),
        .write(write),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .done(done)
    );

    // Monitor
    apb_monitor monitor (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(dut.PADDR),
        .PSEL(dut.PSEL),
        .PENABLE(dut.PENABLE),
        .PWRITE(dut.PWRITE),
        .PWDATA(dut.PWDATA),
        .PRDATA(dut.PRDATA),
        .PREADY(dut.PREADY)
    );

    // Scoreboard
    apb_scoreboard scoreboard (
        .PCLK(PCLK),
        .PRESETn(PRESETn)
    );

    // Test sequence
    initial begin
        wait(PRESETn);

        // RAM region (0x0000)
        driver.apb_write(16'h0000, 32'hAAAA1111);
        scoreboard.write_check(16'h0000, 32'hAAAA1111);

        driver.apb_write(16'h0004, 32'hBBBB2222);
        scoreboard.write_check(16'h0004, 32'hBBBB2222);

        // GPIO region (0x1000)
        driver.apb_write(16'h1000, 32'hCCCC3333);
        scoreboard.write_check(16'h1000, 32'hCCCC3333);

        // Reads
        driver.apb_read(16'h0000);
        scoreboard.read_check(16'h0000, rdata);

        driver.apb_read(16'h0004);
        scoreboard.read_check(16'h0004, rdata);

        driver.apb_read(16'h1000);
        scoreboard.read_check(16'h1000, rdata);

        #100;
        $finish;
    end

endmodule

`default_nettype wire
