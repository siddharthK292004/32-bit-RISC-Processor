// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052

`timescale 1ns / 1ps
module SRL (
    input  wire [31:0] data_in,
    input  wire [4:0]  shamt,
    output wire [31:0] data_out
);
    assign data_out = data_in >> shamt;
endmodule
