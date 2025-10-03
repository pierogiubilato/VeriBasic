// *********************************************************************************************************************
// **                                                                                                                 **
// **                          VeriBasic - DUT (Device Under Test) - (C) Padova University 2025                       **
// **                                                                                                                 **
// *********************************************************************************************************************
//
//
// FILE NAME:   "dut.sv"
// TARGET:      Synthesys
// LANGUAGE:    System Verilog (Verilog compliant in synthesys)
// CREATED:     Piero Giubilato, 01/10/2025
// MODIFIED:    Piero Giubilato, 03/10/2025
// VERSION:     1.0

// Timescale.
    `timescale 1ns / 1ps


// Module definition.
module dut 
#(
    // Counter width.
    parameter C_WIDTH = 8           // Counter bits.
    
) (
    
    // @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
    // *** Simulation and verification only interfaces. ***
    // synthesis translate_off
    //intfHash.src intfHash [0 : C_SEC_PGRS - 1],   // Hash encoding to the check and verification 
    // synthesis translate_on
    // @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@        
       
    
    // Reset.
    input RST,                      // Master reset, async, active HIGH.
    input CLK,                      // Master clock (selectors), POSEDGE active.
   
    // Data Inputs
    input A,                        // Arbitrary combinatorial input.

    // Data outputs.
    output [C_WIDTH - 1 : 0] D_SYNC,     // Counter synchronous output.
    output [C_WIDTH - 1 : 0] D_COMB      // Combinatorial test output.
);
    
    
    // =================================================================================================================
    // ==                            INTERNAL WIRING, REGISTERS and STATIC ASSIGNMENTS                                ==
    // =================================================================================================================

    // Timing.
    wire wRst;                      // Reset.
    wire wClk;                      // Main clock.
    
    // Timestamping.
    reg [C_WIDTH - 1 : 0] rCount;   // Counter.
    reg [C_WIDTH - 1 : 0] rSet;     // Triggered register.

    // =================================================================================================================
    // ==                                                 PROCESSES                                                   ==
    // =================================================================================================================
    
    // Synchronous logic.
    always @(CLK or RST) begin
       if (RST) rCount <= 0;
       else rCount <= rCount + 1;  
    end

    // Combinatorial logic. 
    always @(rCount[1 : 0], A) begin
        
        // Case selector.        
        case (rCount[1 : 0])      
            
            // Case 1.
            2'b00 : rSet <= 0;
            
            // Case 2.
            2'b01 : rSet[0] <= A;
            
            // Case 3.
            2'b10 : rSet[C_WIDTH - 1] <= A;
            
            // CAse 4.
            2'b11 :  rSet <= 1;
        endcase
    end
    
    // Asynchronous assignments.
    assign D_SYNC = rCount;
    assign #1 D_COMB = rSet & rCount;


    
    // @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
    // @@                                           VERIFICATION and DEBUG                                            @@
    // @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

    // synthesis translate_off
    /*    
    // Startup info (simulation only).
    initial begin
        
        // Short Pixel Group info.
        if (C_VERB <= 2) begin

            // General info.
            $display("");
            $display("================================================================================");
            $display("========== \033[33mOVERALL SECTOR CONFIGURATION\033[0m ========================================");
            $display("================================================================================");
            
            $display("\nTiming");
            $display("Main clock period:                %0.2f [ns]", C_CLK_PERIOD);
            $display("Main clock frequency:             %0.2f [MHz]", 1000 / C_CLK_PERIOD);
            
            $display("\nDelays");
            $display("Wiring delay:                     %0.2f [ns/cm]", C_BUS_DELAY);
            $display("Logic gate delay:                 %0.2f [ns/gate]", C_GATE_DELAY);
            $display("Bus wiring delay:                 %0.2f [ns/cm]", C_BUS_DELAY);
            
            $display("\nSector topology");
            $display("Columns in sector:                %0d ", C_SEC_COLS);
            $display("Pixel Groups (rows) in column:    %0d ", C_COL_ROWS);
            $display("Pixel cell columns in PGR:        %0d ", C_PGR_COLS);
            $display("Pixel cell rows in PGR:           %0d ", C_PGR_ROWS);
            $display("Pixel cell columns in sector:     %0d ", C_SEC_PCL_COLS);
            $display("Pixel cell rows in sector:        %0d ", C_SEC_PCL_ROWS);
            

            $display("\nPixel cell physical");
            $display("Pixel cell width:                 %0.2f [um]", C_PCL_PH_WIDTH);
            $display("Pixel cell height:                %0.2f [um]", C_PCL_PH_HEIGHT);
            
            $display("\nAddress front end timing");
            $display("FE rise time:                     %0.2f [ns]", C_PCL_FE_RISE_TIME);
            $display("FE fall time:                     %0.2f [ns]", C_PCL_FE_FALL_TIME);
            $display("FE self reset delay:              %0.2f [ns]", C_PCL_SELF_RST_DELAY);
            $display("");                
    
        end
    end    
    */
    // synthesis translate_on
    
    
endmodule
