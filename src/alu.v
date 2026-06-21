`timescale 1ns / 1ps

module alu (
    input wire [31:0] operand_a,
    input wire [31:0] operand_b,
    input wire [3:0] alu_control,  // Control signal to pick the operation
    output reg [31:0] alu_result,  // The mathematical answer
    output wire zero_flag          // High if the result is 0 (used for branching)
);

    // The zero flag is an instant combinational check
    assign zero_flag = (alu_result == 32'b0) ? 1'b1 : 1'b0;

    // Combinational logic block for math operations
    always @(*) begin
        case (alu_control)
            4'b0000: alu_result = operand_a + operand_b;       // ADD
            4'b0001: alu_result = operand_a - operand_b;       // SUB
            4'b0010: alu_result = operand_a & operand_b;       // Bitwise AND
            4'b0011: alu_result = operand_a | operand_b;       // Bitwise OR
            4'b0100: alu_result = operand_a ^ operand_b;       // Bitwise XOR
            4'b0101: alu_result = operand_a << operand_b[4:0]; // Shift Left Logical
            4'b0110: alu_result = operand_a >> operand_b[4:0]; // Shift Right Logical
            // Set Less Than (SLT) - signed comparison
            4'b0111: alu_result = ($signed(operand_a) < $signed(operand_b)) ? 32'd1 : 32'd0;
            
            // Default catch-all to prevent inferred latches
            default: alu_result = 32'b0; 
        endcase
    end

endmodule