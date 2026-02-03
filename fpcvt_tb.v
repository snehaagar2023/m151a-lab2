`timescale 1ns / 1ps

module fpcvt_tb;

    // Inputs
    reg [11:0] D;
    
    // Outputs
    wire S;
    wire [2:0] E;
    wire [3:0] F;
    
    // Instantiate the Unit Under Test (UUT)
    fpcvt uut (
        .D(D),
        .S(S),
        .E(E),
        .F(F)
    );
    
    // Helper function to compute expected FP value
    integer signed expected_value;
    integer signed actual_value;
    
    initial begin
        $display("Starting FPCVT Testbench");
        $display("Time\tInput(D)\tS\tE\tF\tFP_Value\tInput_Value");
        $display("------------------------------------------------------------");
        
        // Test case 1: Zero
        D = 12'd0;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 2: Positive number 422 (from spec)
        // 422 = 000110100110, has 3 leading zeros, E=5, sig=[1101]
        // Should round to [0 101 1101] = 13 * 2^5 = 416
        D = 12'd422;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 3: Negative number -422
        D = -12'd422;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 4: Examples from spec table
        // [0 010 1011] = 11 * 4 = 44
        D = 12'd44;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 5: [0 011 0111] = 7 * 8 = 56
        D = 12'd56;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 6: Rounding examples from spec
        // 000000101100 should give [0 010 1011] (no rounding)
        D = 12'b000000101100;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%b\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // 000000101110 should give [0 010 1100] (round up)
        D = 12'b000000101110;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%b\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 7: Overflow example from spec
        // 125 = 000001111101 should overflow to [0 100 1000] = 8 * 16 = 128
        D = 12'd125;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 8: Maximum positive value
        D = 12'd2047;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 9: Minimum negative value -2048
        D = -12'd2048;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 10: Small positive numbers
        D = 12'd1;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        D = 12'd15;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 11: Some negative numbers
        D = -12'd1;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        D = -12'd100;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        // Test case 12: Edge cases around powers of 2
        D = 12'd128;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        D = 12'd256;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        D = 12'd512;
        #10;
        actual_value = (S ? -1 : 1) * F * (1 << E);
        $display("%0t\t%d\t\t%b\t%d\t%d\t%d\t\t%d", $time, D, S, E, F, actual_value, $signed(D));
        
        $display("\nTestbench completed");
        $finish;
    end

endmodule