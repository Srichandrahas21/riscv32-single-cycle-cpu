`timescale 1ns / 1ps

module tb_cpu_top();

    // 1. Declare signals to connect to the CPU
    reg clk;
    reg reset;

    // 2. Instantiate the CPU Top Module (Unit Under Test)
    cpu_top uut (
        .clk(clk),
        .reset(reset)
    );

    // 3. Generate a 100MHz Clock (flips every 5ns)
    always #5 clk = ~clk;

    // 4. Test Sequence
    initial begin
        // Initialize clock and reset
        clk = 0;
        reset = 1;

        // --- PRELOAD DATA MEMORY (RAM) ---
        // We will load the decimal numbers 10 and 15 into the first two RAM slots.
        // uut = cpu_top -> MEM_RAM = data_memory instance -> ram = the array
        uut.MEM_RAM.ram[0] = 32'd10; 
        uut.MEM_RAM.ram[1] = 32'd15; 
        uut.MEM_RAM.ram[2] = 32'd0;  // This is where we will store the result

        // --- PRELOAD INSTRUCTION MEMORY (ROM) ---
        // We are directly injecting the compiled 32-bit hex codes for our assembly program.
        uut.IF_MEM.memory_array[0] = 32'h00002083; // lw x1, 0(x0)
        uut.IF_MEM.memory_array[1] = 32'h00402103; // lw x2, 4(x0)
        uut.IF_MEM.memory_array[2] = 32'h002081B3; // add x3, x1, x2
        uut.IF_MEM.memory_array[3] = 32'h00302423; // sw x3, 8(x0)
        uut.IF_MEM.memory_array[4] = 32'h00000000; // NOP (Do nothing)

        // Hold reset for 20ns, then release it to let the CPU run
        #20;
        reset = 0;

        // Let the CPU run for 6 clock cycles to process all instructions
        #60;

        // --- VERIFY RESULTS ---
        $display("========================================");
        $display("RISC-V CPU SIMULATION COMPLETE");
        $display("========================================");
        $display("Register x1 (Loaded from RAM[0]): %0d", uut.ID_REGS.registers[1]);
        $display("Register x2 (Loaded from RAM[4]): %0d", uut.ID_REGS.registers[2]);
        $display("Register x3 (ALU Result of x1+x2): %0d", uut.ID_REGS.registers[3]);
        $display("RAM[8] (Result Stored back to RAM): %0d", uut.MEM_RAM.ram[2]);
        
        if (uut.MEM_RAM.ram[2] == 32'd25) begin
            $display("SUCCESS: CPU accurately processed Load, Add, and Store!");
        end else begin
            $display("FAIL: Something is wrong with the datapath routing.");
        end
        $display("========================================");

        // End the simulation
        $finish;
    end

endmodule