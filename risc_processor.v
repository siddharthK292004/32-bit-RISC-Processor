// Mayank Seth 23CS30032
// Siddharth Konnur 23CS30052

`timescale 1ns / 1ps

module risc_processor(
    input  wire        clk,
    input  wire        rst,
    input  wire        sw,
    output reg [15:0] led
);

    parameter IDLE          = 3'b000,
              RUN_FETCH     = 3'b001,
              INST_MEM_WAIT = 3'b010,
              RUN_EXECUTE   = 3'b011,
              MEM_WAIT      = 3'b100,
              WRITEBACK     = 3'b101;
    
    reg [2:0] current_state;
    reg [1:0] mem_wait_count;
    reg [31:0] PC;

    reg [31:0] ins_reg;
    reg [31:0] rs_data_reg, rt_data_reg;
    reg [31:0] alu_res_reg;
    reg [31:0] mem_data_reg;

    wire [31:0] ins;
    wire [31:0] rs_out, rt_out;
    wire [5:0] opcode,func;
    wire [4:0] rs, rt, rd;
    wire [4:0] shamt;
    wire [15:0] imm16;
    wire [25:0] imm26;
    wire [5:0] aluOp;
    wire [31:0] alu_out, final_imm;
    wire [31:0] alu_ina,alu_inb;
    wire [4:0] dest_reg;
    wire reg_wr, reg_out, b_sel, alu_src_a, branch_taken, mem_rd, mem_wr, mem_to_reg,a_imm_sel;
    wire immdt_sel, is_halt;
    wire [31:0] reg_write_data;
    wire [31:0] mem_read_data;  


    always @(posedge clk or posedge rst) begin
        if (rst) begin
            current_state <= RUN_FETCH;
            mem_wait_count <= 2'd0;
            PC <= 32'd0;
        end else begin
            case(current_state)
                IDLE: begin
                    current_state <= IDLE;
                    if(sw)led<=rt_out[31:16];
                    else led<=rt_out[15:0];
                end

                RUN_FETCH: begin
                    mem_wait_count <= 0;
                    current_state <= INST_MEM_WAIT;
                end

                INST_MEM_WAIT: begin
                    if(mem_wait_count == 2'd2) begin
                        ins_reg <= ins;
                        rs_data_reg <= rs_out;
                        rt_data_reg <= rt_out;

                        if(is_halt)
                            current_state <= IDLE;
                        else
                            current_state <= RUN_EXECUTE;
                    end else begin
                        mem_wait_count <= mem_wait_count + 1;
                        current_state <= INST_MEM_WAIT;
                    end
                end

                RUN_EXECUTE: begin
                    alu_res_reg <= alu_out;
                    if(mem_rd || mem_wr) begin
                        mem_wait_count <= 0;
                        current_state <= MEM_WAIT;
                    end else if(branch_taken) begin
                        PC <= alu_out;
                        current_state <= RUN_FETCH;
                    end else begin
                        current_state <= WRITEBACK;
                    end
                end

                MEM_WAIT: begin
                    if(mem_wait_count == 2'd2) begin
                        mem_data_reg <= mem_read_data;
                        current_state <= WRITEBACK;
                    end else begin
                        mem_wait_count <= mem_wait_count + 1;
                        current_state <= MEM_WAIT;
                    end
                end

                WRITEBACK: begin
                    if(~branch_taken) PC <= PC + 4;  
                    current_state <= RUN_FETCH;
                end

            endcase
        end
    end

    instr_rom i_mem (.clka(clk), .ena(1'b1), .addra(PC[9:2]), .douta(ins));

    assign opcode = ins_reg[31:26];
    assign func = ins_reg[5:0];
    assign rs = ins_reg[25:21];
    assign rt = ins_reg[20:16];
    assign rd = ins_reg[15:11];
    assign shamt = ins_reg[10:6];
    assign imm16 = ins_reg[15:0];
    assign imm26 = ins_reg[25:0];

    control_unit cu(
        .opcode(opcode),
        .funct(func),
        .alu_funct(aluOp),
        .alu_src_a(alu_src_a),  
        .reg_wr_en(reg_wr),
        .b_sel(b_sel),
        .immdt_sel(immdt_sel),
        .reg_out(reg_out),
        .mem_rd(mem_rd),
        .mem_wr(mem_wr),
        .mem_to_reg(mem_to_reg),
        .a_imm_sel(a_imm_sel),
        .is_halt(is_halt)
    );

    assign dest_reg = reg_out ? rd : rt;
    wire [4:0] rs_addr = (current_state == INST_MEM_WAIT) ? ins[25:21] : rs;
    wire [4:0] rt_addr = (current_state == IDLE) ? 5'd2 : ((current_state == INST_MEM_WAIT) ? ins[20:16] : rt);

    reg_bank REGFILE(
        .clk(clk),
        .rst(rst),
        .reg_wr(reg_wr && (current_state == WRITEBACK)),
        .RS(rs_addr),
        .RT(rt_addr),
        .RD(dest_reg),
        .in(reg_write_data),
        .RS_out(rs_out),
        .RT_out(rt_out)
    );
    ALU alu(
        .a(alu_ina),
        .b(alu_inb),
        .funct(aluOp),
        .shamt(shamt),
        .result(alu_out)
    );

    wire [31:0] imm16_ext = {{16{imm16[15]}}, imm16};
    wire [31:0] imm26_ext = {{6{imm26[25]}}, imm26};
    assign final_imm = immdt_sel ? imm26_ext : imm16_ext;
    assign alu_inb = b_sel ? rt_data_reg : final_imm;
    assign alu_ina =  a_imm_sel? alu_inb: (alu_src_a ? PC : rs_data_reg);
    
    branch_comparator branch_comp (
        .opcode(opcode),
        .rs_data(rs_data_reg),
        .branch_taken(branch_taken)
    );

    assign reg_write_data = mem_to_reg ? mem_data_reg : alu_res_reg;
    
    memory_unit dmem(
        .clk(clk),
        .address(alu_res_reg),
        .data_in(rt_data_reg),
        .mem_wr(mem_wr && (current_state == MEM_WAIT)),
        .data_out(mem_read_data)
    );

endmodule