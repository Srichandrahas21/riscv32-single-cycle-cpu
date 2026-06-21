`timescale 1ns / 1ps

module cpu_top (
    input wire clk,
    input wire reset
);

    // ==========================================
    // 1. INTERNAL WIRES (The Copper Traces)
    // ==========================================
    
    // PC & Instruction Wires
    wire [31:0] pc_current;
    wire [31:0] pc_next;
    wire [31:0] instruction;
    
    // Register File Wires
    wire [31:0] read_data_1;
    wire [31:0] read_data_2;
    wire [31:0] writeback_data;
    
    // Control Unit Wires
    wire branch, mem_read, mem_to_reg, mem_write, alu_src, reg_write;
    wire [1:0] alu_op;
    
    // ALU Wires
    wire [31:0] alu_operand_b;
    wire [31:0] alu_result;
    wire zero_flag;
    reg  [3:0] alu_ctrl_signal;
    
    // Data Memory Wires
    wire [31:0] mem_read_data;
    
    // Immediate Generation Wire
    reg [31:0] imm_val;


    // ==========================================
    // 2. COMBINATIONAL LOGIC & MULTIPLEXERS
    // ==========================================

    // Extracting standard RISC-V instruction fields
    wire [6:0] opcode = instruction[6:0];
    wire [2:0] funct3 = instruction[14:12];
    wire funct7_bit   = instruction[30];

    // Immediate Generation (Sign-extending based on opcode)
    always @(*) begin
        case(opcode)
            7'b0000011: imm_val = {{20{instruction[31]}}, instruction[31:20]}; // I-Type (lw)
            7'b0100011: imm_val = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]}; // S-Type (sw)
            7'b1100011: imm_val = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0}; // B-Type (beq)
            default:    imm_val = 32'b0;
        endcase
    end

    // ALU Control Logic (Deciding exact math operation)
    always @(*) begin
        case(alu_op)
            2'b00: alu_ctrl_signal = 4'b0000; // lw/sw always ADD to find memory address
            2'b01: alu_ctrl_signal = 4'b0001; // beq always SUB to check if difference is 0
            2'b10: begin // R-type math
                case(funct3)
                    3'b000: alu_ctrl_signal = (funct7_bit) ? 4'b0001 : 4'b0000; // SUB or ADD
                    3'b111: alu_ctrl_signal = 4'b0010; // AND
                    3'b110: alu_ctrl_signal = 4'b0011; // OR
                    default: alu_ctrl_signal = 4'b0000;
                endcase
            end
            default: alu_ctrl_signal = 4'b0000;
        endcase
    end

    // MUX: PC Next (Branching logic)
    // If the branch control flag is high AND the ALU zero flag is high, jump to target. Else, PC + 4.
    assign pc_next = (branch & zero_flag) ? (pc_current + imm_val) : (pc_current + 4);

    // MUX: ALU Source B
    // If alu_src is 1, use the immediate value. If 0, use Register 2 data.
    assign alu_operand_b = (alu_src) ? imm_val : read_data_2;

    // MUX: Writeback Data
    // If mem_to_reg is 1, save the RAM data. If 0, save the ALU math result.
    assign writeback_data = (mem_to_reg) ? mem_read_data : alu_result;


    // ==========================================
    // 3. HARDWARE INSTANTIATIONS
    // ==========================================

    // The PC Register needs to receive the pc_next wire we calculated above, 
    // but our previous pc_register.v module was hardcoded to just PC + 4.
    // For a fully wired CPU, we control the PC register directly in the top block:
    reg [31:0] PC;
    assign pc_current = PC;
    always @(posedge clk) begin
        if (reset) PC <= 0;
        else       PC <= pc_next;
    end

    instruction_memory IF_MEM (
        .pc_address(pc_current),
        .instruction(instruction)
    );

    control_unit CTRL (
        .opcode(opcode),
        .branch(branch),
        .mem_read(mem_read),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .reg_write(reg_write)
    );

    register_file ID_REGS (
        .clk(clk),
        .read_reg_1(instruction[19:15]),
        .read_reg_2(instruction[24:20]),
        .write_reg(instruction[11:7]),
        .write_data(writeback_data),
        .write_enable(reg_write),
        .read_data_1(read_data_1),
        .read_data_2(read_data_2)
    );

    alu EX_ALU (
        .operand_a(read_data_1),
        .operand_b(alu_operand_b),
        .alu_control(alu_ctrl_signal),
        .alu_result(alu_result),
        .zero_flag(zero_flag)
    );

    data_memory MEM_RAM (
        .clk(clk),
        .mem_address(alu_result),
        .write_data(read_data_2),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .read_data(mem_read_data)
    );

endmodule