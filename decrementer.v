// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps
module decrementer (
    input  wire [31:0] a,
    output wire [31:0] out,
    output wire        cout
);
    subtractor sub1 (.a(a), .b(32'b1), .diff(out), .cout(cout));
endmodule

