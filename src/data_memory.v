`timescale 1ns / 1ps

module data_memory (
    input wire clk,
    input wire [31:0] mem_address, // Calculated by the ALU
    input wire [31:0] write_data,  // Data coming from the Register File (for Store Word)
    input wire mem_write,          // Control signal to allow writing
    input wire mem_read,           // Control signal to allow reading
    output reg [31:0] read_data    // Data sent back to the CPU (for Load Word)
);

    // Creating a RAM block with 256 slots (each 32 bits wide)
    reg [31:0] ram [0:255];

    // Combinational logic for reading (instant retrieval)
    always @(*) begin
        if (mem_read == 1'b1) begin
            // Fetch the word, dividing the address by 4 to hit the correct slot
            read_data = ram[mem_address[31:2]]; 
        end else begin
            // Default to 0 if we aren't actively reading
            read_data = 32'b0; 
        end
    end

    // Sequential logic for writing (happens on the clock tick)
    always @(posedge clk) begin
        if (mem_write == 1'b1) begin
            // Save the data, dividing the address by 4 to hit the correct slot
            ram[mem_address[31:2]] <= write_data;
        end
    end

endmodule