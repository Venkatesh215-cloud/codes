`timescale 1ns / 1ps

module 	CLOCKING(
				// Inputs
				TM_Clk_Ext_p_i,	
				GLBL_Reset_b_i,
				TM_Clk_Xtal_i,
				
				// Outputs
				GLBL_Clk_o,
				I1_Lock_o,
				I1_Clk_sel_o
				
				);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input			TM_Clk_Ext_p_i;													// External 50MHz clock +
input       GLBL_Reset_b_i;													// External 50MHz clock -
input       TM_Clk_Xtal_i;													// Xtal 50MHz

//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output		GLBL_Clk_o;														// Global clock
output		I1_Lock_o;														// DCM lock
output		I1_Clk_sel_o;

//--------------------------------------------------------------------------------				
// INTERCONNECTIONS
//--------------------------------------------------------------------------------				


wire			Clk_Ext;
wire			GLBL_Clk;
wire			I2_Lock;



//--------------------------------------------------------------------------------				
// DCM AS CLOCK SYNTHESIZER
//--------------------------------------------------------------------------------
	
 
clk_ext U0
(// Clock in ports
 .clk_in1(TM_Clk_Ext_p_i),      // IN
 // Clock out ports
 .clk_out1(Clk_Ext),     // OUT
 // Status and control signals
 .reset(1'b0),// IN
 .locked(I2_Lock));      // OUT



assign I1_Lock_o=1'b1;
assign I1_Clk_sel_o = I2_Lock;





BUFGMUX #(
	.CLK_SEL_TYPE("SYNC")  // Glitchles ("SYNC") or fast ("ASYNC") clock switch-over
)
BUFGMUX_inst (
	.O(GLBL_Clk_o),   // 1-bit output: Clock buffer output
	.I0(TM_Clk_Xtal_i), // 1-bit input: Clock buffer input (S=0)
	.I1(Clk_Ext), // 1-bit input: Clock buffer input (S=1)
	.S(I2_Lock)    // 1-bit input: Clock buffer select
);
	
	


endmodule
