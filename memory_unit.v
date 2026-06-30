// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052
`timescale 1ns / 1ps

module memory_unit (
    input wire         clk,
    input wire         mem_wr,
    input wire  [31:0] address,
    input wire  [31:0] data_in,
    output wire [31:0] data_out
);
    wire [7:0] word_addr;
    assign word_addr = address[9:2];

    blk_mem_gen_0 bram_core_inst (
        .clka(clk),
        .ena(1'b1),
        .wea({mem_wr}),
        .addra(word_addr),
        .dina(data_in),
        .douta(data_out)
    );
endmodule