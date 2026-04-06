`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:27:41 AM
// Design Name: 
// Module Name: apb_master_top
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

module apb_top (
    input  wire PCLK,
    input  wire PRESETn,
    input  wire start,
    input  wire write,
    input  wire [15:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata,
    output wire done
);

    // APB bus signals
    wire [15:0] PADDR;
    wire PSEL;
    wire PENABLE;
    wire PWRITE;
    wire [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire PREADY;
    wire PSLVERR;

    // Slave signals
    wire [31:0] PRDATA_RAM;
    wire [31:0] PRDATA_GPIO;
    wire PREADY_RAM, PREADY_GPIO;
    wire PSLVERR_RAM, PSLVERR_GPIO;

    wire PSEL_RAM, PSEL_GPIO, PSEL_TIMER;

    //--------------------------------------------------
    // APB Master
    //--------------------------------------------------
    apb_master master (
        .PCLK(PCLK),
        .PRESETn(PRESETn),

        .start(start),
        .write(write),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .done(done),

        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    //--------------------------------------------------
    // Address Decoder
    //--------------------------------------------------
    apb_decoder decoder (
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PSEL_RAM(PSEL_RAM),
        .PSEL_GPIO(PSEL_GPIO),
        .PSEL_TIMER(PSEL_TIMER)
    );

    //--------------------------------------------------
    // RAM Slave
    //--------------------------------------------------
    apb_slave_ram ram (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL_RAM),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA_RAM),
        .PREADY(PREADY_RAM),
        .PSLVERR(PSLVERR_RAM)
    );

    //--------------------------------------------------
    // GPIO Slave
    //--------------------------------------------------
    apb_gpio gpio (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL_GPIO),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA_GPIO),
        .PREADY(PREADY_GPIO),
        .PSLVERR(PSLVERR_GPIO)
    );

    //--------------------------------------------------
    // Read Data Mux
    //--------------------------------------------------
    assign PRDATA =
        PSEL_RAM  ? PRDATA_RAM  :
        PSEL_GPIO ? PRDATA_GPIO :
        32'h0;

    //--------------------------------------------------
    // Ready Mux
    //--------------------------------------------------
    assign PREADY =
        PSEL_RAM  ? PREADY_RAM  :
        PSEL_GPIO ? PREADY_GPIO :
        1'b1;

    //--------------------------------------------------
    // Error Mux
    //--------------------------------------------------
    assign PSLVERR =
        PSEL_RAM  ? PSLVERR_RAM  :
        PSEL_GPIO ? PSLVERR_GPIO :
        1'b0;

endmodule

`default_nettype wire