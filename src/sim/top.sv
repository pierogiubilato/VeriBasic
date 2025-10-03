// *********************************************************************************************************************
// **                                                                                                                 **
// **                           VeriBasic - Top simulation wrapper - (C) Padova University 2025                       **
// **                                                                                                                 **
// *********************************************************************************************************************
//
//
// FILE NAME:   "top.sv"
// TARGET:      Simulation
// LANGUAGE:    System Verilog
// CREATED:     Piero Giubilato, 01/10/2025
// MODIFIED:    Piero Giubilato, 03/10/2025
// VERSION:     1.0


// Simulation timescale
`timescale 1ns / 1ps

// Interfaces.
//`include <interfaces_sim>;

 // =================================================================================================================
 // ==                                              Simulation wrapper                                             ==
 // =================================================================================================================
   

module top #(
    
    // Testbench parameters.
    parameter C_CLK_PERIOD = 10,        // Clock period [ns].
    parameter C_CLK_JITTER = 1.000,     // Clock stat jitter [ns].
    parameter C_RST_DURATION = 43,      // Simulation duration [ns].
    parameter C_SET_INTERVAL = 10.0,    // Set signal average interval [ns].
    parameter C_SET_SIGMA = 1.0,        // Set signal interval random variation [ns].
    parameter C_SIM_DURATION = 500,     // Simulation duration [ns].
    

    // DUT parameters.
    parameter C_WIDTH = 4               // Counter width.
) ();
  
    // =================================================================================================================
    // ==                                           Verification Interfaces                                           ==
    // =================================================================================================================
    
    // Interface.
    //intfHit intfHit ();
    
    
    // =================================================================================================================
    // ==                                                   Signals                                                   ==
    // =================================================================================================================
    
    // Clock and Reset.
    reg rRst = '1;                          // Reset.
    reg rClk;                               // Master clock.
    
    // Asynchronous data.
    reg rSet = 0;                           // Asynchronous input.
             
    // Device outputs.
    wire [C_WIDTH - 1 : 0] wSync;           // Synchronous output.
    wire [C_WIDTH - 1 : 0] wComb;           // Combinatorial output.


    // =================================================================================================================
    // ==                                                   DUTs                                                      ==
    // =================================================================================================================
        
    // Instantiate a sector.
    dut # (
        .C_WIDTH(C_WIDTH)                   // Counter width.
    ) DUT (
        
        // Simulation/verification only interfaces.
        // synthesys translate_off
        //.intfHash(intfHash),                        // Data to the check and verification module.
        // synthesys translate_on                       
        
        // Clock and reset.
        .RST(rRst),                         // <- Master reset.
        .CLK(rClk),                         // <- Master clock.
    
        // Inputs.
        .A(rSet),                           // Asynchronous input.

        // Outputs.
        .D_SYNC(wSync),                     // => Synchronous output.
        .D_COMB(wComb)                      // => Combinatorial output.
    );
  
    
    // =================================================================================================================
    // ==                                  Simulation and Verification only Modules                                   ==
    // =================================================================================================================

    // ==========================================================================
    // ==                              Seeding                                 ==
    // ==========================================================================
        
    // Seeding for (repeatable) random number generation. What we need generally need in simulations are random 
    // sequences that, GIVEN THE SAME SEED, are identical. That allows REPETEABILITY, and error analysis in case the
    // simulation highlights any problem. '$urandom' is implementation dependent, but is OK for generating the 
    // starting seed.
    static int seed = $urandom + 0;



    // =================================================================================================================
    // ==                                               Processes                                                     ==
    // =================================================================================================================
    
    // Startup Reset.
    initial begin
        
        $display("\n===============================================================================");
        $display("========== \033[91;1mSIMULATION START\033[0m ===================================================");
        $display("===============================================================================\n");
    
        // Set general display time format across the modules.
        $timeformat(-9, 2, "ns", 8);
        
        // Monitor outputs all testbench signals.
        //$monitor ("[%t] RST: %b CLK: %b |  ASet %0b  |  D_SYNC: %3d D_COMB: %3d", $time, rRst, rClk, rSet, wSync, wComb);
        $monitor ("[%t] Set %0b", $realtime, rSet);

        // Info display.
        //if (C_VERB <= 1) $display("%t [  \033[90mTOP\033[0m   ] - Top starts. Main reset HIGH", $realtime);
        //if (C_VERB <= 1) $display("%t [  \033[90mTOP\033[0m   ] - Top starts. Main reset HIGH", $realtime);
        //#1;
        //if (C_VERB <= 1) $display("%t [  \033[90mTOP\033[0m   ] - Top starts. Main reset HIGH", $realtime);

        // Issue reset.
        rClk = 1'b0;
        rRst = 1'b1;
        # C_RST_DURATION;
        rRst = 1'b0;

        // Info display.
        //if (C_VERB <= 1) $display("%t [  \033[90mTOP\033[0m   ] - Main reset released, now LOW", $realtime);
    end
    
    // Clock generation.
    always begin
        
        // Wait half clock cycle. If 'C_CLK_JITTER' is different from 0, this will add a gaussin-distributed 
        // variation of 'C_CLK_JITTER' sigma. Note that the '$dist_' family of functions accepts INTEGERS arguments,
        // so we need to scale the values to make them working properly.
        //#( 0.001 * $dist_normal(seed, 1000.0 * C_CLK_PERIOD / 2, 1000.0 * C_CLK_JITTER) );
        
        // Alternates the clock.
        #(C_CLK_PERIOD / 2);    // Wait half clock cycle.
        
        // Alternates the clock.
        rClk = ! rClk;

        // CHeck for simulation time.
        if ($time >= C_SIM_DURATION) $finish(2);
    end  
      
    // Arbitrary asynch signal.
    always begin 
        #( $dist_normal(seed, C_SET_INTERVAL * 100.0, C_SET_SIGMA * 100.0) / 100.0 );
        //#( 2.5 );
        rSet = ! rSet; //$dist_uniform(seed, 0, 1);;
    end
    
    
    
    
    // ==========================================================================
    // ==                          Support functions                           ==
    // ==========================================================================
    
    // Generates a random number in the [min, max[ interval (min incl. max excl.).
    function rnd; 
        input min, max;
        integer min, max;
        begin
            rnd = min + ($unsigned($random) % (max - min));
        end    
    endfunction
    
    
    
    
    
    
    
    // Update the interface on write to buffer event.
    /*
    always @ (rWRPoint) begin
        VI_SLICE.t[rWRPoint] = $realtime;
    end        
    */
    // synthesis translate_on  
endmodule
