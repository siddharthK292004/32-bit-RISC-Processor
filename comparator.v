// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps
module comparator (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire        slt,
    output wire        sgt,
    output wire        eq
);
    wire [31:0] diff;
    wire cout;
    subtractor sub (.a(a), .b(b), .diff(diff), .cout(cout));
    
    assign eq  = (diff == 32'b0);
    assign slt = ($signed(a) < $signed(b));
    assign sgt = ($signed(a) > $signed(b));
endmodule
