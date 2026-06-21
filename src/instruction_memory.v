`timescale 1ns / 1ps

module instruction_memory (
    input wire [31:0] pc_address,
    output reg [31:0] instruction
);

    // A memory array of 64 slots, each 32 bits wide, to hold our software
    reg [31:0] memory_array [0:63];

    always @(*) begin
        // Fetch the instruction by dividing the byte-address by 4
        instruction = memory_array[pc_address[31:2]];
    end

endmodule
