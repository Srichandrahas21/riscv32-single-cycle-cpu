`timescale 1ns / 1ps

module register_file (
    input wire clk,
    input wire [4:0] read_reg_1,   
    input wire [4:0] read_reg_2,   
    input wire [4:0] write_reg,    
    input wire [31:0] write_data,  
    input wire write_enable,       
    output wire [31:0] read_data_1, 
    output wire [31:0] read_data_2  
);

    reg [31:0] registers [0:31];

    // --- NEW: Initialize all registers to 0 for a clean simulation ---
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] = 32'b0;
        end
    end

    // --- UPDATED: Hardwire x0 to Output 0 ---
    assign read_data_1 = (read_reg_1 == 5'b00000) ? 32'b0 : registers[read_reg_1];
    assign read_data_2 = (read_reg_2 == 5'b00000) ? 32'b0 : registers[read_reg_2];

    always @(posedge clk) begin
        if (write_enable == 1'b1 && write_reg != 5'b00000) begin
            registers[write_reg] <= write_data;
        end
    end

endmodule