`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 10:25:12 AM
// Design Name: 
// Module Name: apb_master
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

module apb_master #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32
)(
    input  wire                    PCLK,
    input  wire                    PRESETn,

    input  wire                    start,
    input  wire                    write,
    input  wire [ADDR_WIDTH-1:0]   addr,
    input  wire [DATA_WIDTH-1:0]   wdata,
    output reg  [DATA_WIDTH-1:0]   rdata,
    output reg                     done,

    output reg  [ADDR_WIDTH-1:0]   PADDR,
    output reg                     PSEL,
    output reg                     PENABLE,
    output reg                     PWRITE,
    output reg  [DATA_WIDTH-1:0]   PWDATA,
    input  wire [DATA_WIDTH-1:0]   PRDATA,
    input  wire                    PREADY,
    input  wire                    PSLVERR
);

    typedef enum logic [1:0] {
        IDLE,
        SETUP,
        ENABLE
    } state_t;

    state_t state, next_state;

    // State register
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next state logic
    always_comb begin
        next_state = state;

        case (state)
            IDLE:
                if (start)
                    next_state = SETUP;

            SETUP:
                next_state = ENABLE;

            ENABLE:
                if (PREADY)
                    next_state = IDLE;
        endcase
    end

    // Output + datapath
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PSEL    <= 0;
            PENABLE <= 0;
            PWRITE  <= 0;
            PADDR   <= 0;
            PWDATA  <= 0;
            rdata   <= 0;
            done    <= 0;
        end else begin
            done <= 0;

            case (state)
                IDLE: begin
                    PSEL    <= 0;
                    PENABLE <= 0;

                    if (start) begin
                        PADDR  <= addr;
                        PWRITE <= write;
                        PWDATA <= wdata;
                        PSEL   <= 1;
                    end
                end

                SETUP: begin
                    PENABLE <= 1;
                end

                ENABLE: begin
                    if (PREADY) begin
                        if (!PWRITE)
                            rdata <= PRDATA;

                        done    <= 1;
                        PSEL    <= 0;
                        PENABLE <= 0;
                    end
                end
            endcase
        end
    end

endmodule

`default_nettype wire