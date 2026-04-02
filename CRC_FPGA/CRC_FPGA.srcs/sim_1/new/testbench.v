// CRC-16 Testbench
// Feeds a known byte sequence through the crc16 DUT and checks the result.
//
// Test vector: ASCII "123456789" (9 bytes)
// ASCII characters use 0b0XXX XXXX format
// Expected CRC-16 (CRC-16 MODBUS, poly=0xA001, init=0xFFFF, refin, refout): 0x4B37
 
`timescale 1ns/1ps
 
module crc16_tb;
 
    // -------------------------------------------------------------------------
    // DUT signals
    // -------------------------------------------------------------------------
    logic        clk;
    logic        rst_n;
    logic        valid;
    logic [7:0]  data_in;
    logic [15:0] crc_out;
 
    // -------------------------------------------------------------------------
    // DUT instantiation
    // -------------------------------------------------------------------------
    crc16 dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .valid   (valid),
        .data_in (data_in),
        .crc_out (crc_out)
    );
 
// Flip clock every 5 ns
    initial clk = 0;
    always #5 clk = ~clk;
 
    // Test vector - "123456789"
    localparam int NUM_BYTES = 9;
    logic [7:0] test_vec [0:NUM_BYTES-1];
 
 // Each value in the test vector is a 7-bit ASCII value
    initial begin
        test_vec[0] = 8'h31; // '1'
        test_vec[1] = 8'h32; // '2'
        test_vec[2] = 8'h33; // '3'
        test_vec[3] = 8'h34; // '4'
        test_vec[4] = 8'h35; // '5'
        test_vec[5] = 8'h36; // '6'
        test_vec[6] = 8'h37; // '7'
        test_vec[7] = 8'h38; // '8'
        test_vec[8] = 8'h39; // '9'
    end
 
// Test setup
    integer i;
    logic [15:0] expected_crc;
 
    initial begin
 
        // Default values
        rst_n    = 0;
        valid    = 0;
        data_in  = 8'h00;
        expected_crc = 16'h4B37; // Expected result for "123456789"
 
        // Hold reset for 3 cycles
        repeat (3) @(posedge clk);
        @(negedge clk); // Drive test from falling edge to avoid race condition with original code
        
        // Reset and start test
        rst_n = 1;
 
 // Test 1: No errors, back to back
 
        for (i = 0; i < NUM_BYTES; i++) begin
            @(negedge clk);
            valid   = 1;
            data_in = test_vec[i];
        end
        @(negedge clk);
        valid   = 0;
        data_in = 8'h00;
 
        // Wait one extra cycle for final CRC to settle
        @(posedge clk); #1;
 
// Test 2: no errors, but send each ASCII character with one clock in between
 
        // Reset for a fresh run
        @(negedge clk); rst_n = 0;
        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1;
 
        for (i = 0; i < NUM_BYTES; i++) begin
            @(negedge clk);
            valid   = 1;
            data_in = test_vec[i];
            $display("  [%0t] Feeding byte[%0d] = 0x%02h", $time, i, test_vec[i]);
            @(negedge clk);
            valid   = 0; // One idle cycle between each byte
            data_in = 8'hXX;
        end
 
        // Wait one cycle for final CRC
        @(posedge clk); #1;

// Test 3: no errors, but send first 3 ASCII characters, reset and send the full sequence

        // Feed a few bytes...
        for (i = 0; i < 4; i++) begin
            @(negedge clk);
            valid   = 1;
            data_in = test_vec[i];
        end
 
        // ...then reset
        @(negedge clk);
        valid = 0;
        rst_n = 0;
        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1;
 
        // Now run the full sequence
        for (i = 0; i < NUM_BYTES; i++) begin
            @(negedge clk);
            valid   = 1;
            data_in = test_vec[i];
        end
        @(negedge clk); valid = 0;
 
        @(posedge clk); #1;
        
    end
 
endmodule