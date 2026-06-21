`timescale 1ns / 1ps

module control_unit (
    input wire [6:0] opcode,      // The bottom 7 bits of the fetched instruction
    
    // Control signals routing to the rest of the datapath
    output reg branch,            // Tells the PC if it's allowed to jump
    output reg mem_read,          // Turns on Data Memory read
    output reg mem_to_reg,        // Selects if Memory or ALU goes back to Registers
    output reg [1:0] alu_op,      // Tells the ALU Control what kind of math to expect
    output reg mem_write,         // Turns on Data Memory write
    output reg alu_src,           // Selects if ALU uses a Register or an Immediate value
    output reg reg_write          // Allows the Register File to save a result
);

    always @(*) begin
        // 1. Default all signals to 0. 
        // This is a critical Verilog practice to prevent "inferred latches" (accidental memory creation)
        branch     = 1'b0;
        mem_read   = 1'b0;
        mem_to_reg = 1'b0;
        alu_op     = 2'b00;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        reg_write  = 1'b0;

        // 2. Flip the specific switches based on the 7-bit opcode
        case (opcode)
            7'b0110011: begin // R-Type (Math operations like ADD, SUB, AND)
                reg_write = 1'b1;
                alu_op    = 2'b10;
            end
            
            7'b0000011: begin // I-Type Load (lw - Load Word)
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_op     = 2'b00;
            end
            
            7'b0100011: begin // S-Type Store (sw - Store Word)
                alu_src   = 1'b1;
                mem_write = 1'b1;
                alu_op    = 2'b00;
            end
            
            7'b1100011: begin // B-Type Branch (beq - Branch if Equal)
                branch = 1'b1;
                alu_op = 2'b01;
            end
            
            // If the CPU reads an instruction it doesn't know, it does nothing
            default: begin
                // All signals remain 0
            end
        endcase
    end

endmodule