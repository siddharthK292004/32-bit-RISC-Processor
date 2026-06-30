// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps
module incrementer (
    input  wire [31:0] a,
    output wire [31:0] out,
    output wire        cout
);
    adder add1 (.a(a), .b(32'b1), .sum(out), .cout(cout));
endmodule
