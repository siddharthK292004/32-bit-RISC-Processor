// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052

`timescale 1ns / 1ps

module reg_bank(
    input wire clk, 
    input wire rst, 
    input wire reg_wr,
    input wire [4:0] RS,
    input wire [4:0] RT,
    input wire [4:0] RD,
    output wire [31:0] RS_out, 
    output wire [31:0] RT_out,
    input wire [31:0] in
    );

    reg [31:0] R [15:0];
    integer i; 

    assign RS_out = R[RS];
    assign RT_out = R[RT];

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1) begin
                R[i] <= 32'd0;
            end
        end else begin
            if (reg_wr && RD != 4'd0) begin
                R[RD] <= in;
            end
        end
    end
endmodule