`timescale 1ns / 1ps


module 	RESET_GEN 	(
					// Inputs 
					GLBL_Clk_i,
					I0_Dcm_Lock_i,
					I2_Intrpt_Rst_i,
					GLBL_Reset_i,
					
					// Output 
					GLBL_Reset_b_o
					
					);


//--------------------------------------------------------------------------------				
// INPUTS 
//--------------------------------------------------------------------------------				
input					GLBL_Clk_i;												// DCM output
input					I0_Dcm_Lock_i;											// DCM lock
input             I2_Intrpt_Rst_i;										// Reset command from GUI
input					GLBL_Reset_i;

//--------------------------------------------------------------------------------				
// OUTPUTS 
//--------------------------------------------------------------------------------				
output				GLBL_Reset_b_o;											// Active low reset

//--------------------------------------------------------------------------------				
// INTERCONNECTIONS 
//--------------------------------------------------------------------------------				
wire		[4:0]		w_Q;
wire              w_srl16;
wire					Lock;
reg					srl16_ff = 0;

//--------------------------------------------------------------------------------				
// ASSIGNMENT STATEMENTS 
//--------------------------------------------------------------------------------				
assign GLBL_Reset_b_o = ( (w_srl16 & (!w_Q[0])) & (!GLBL_Reset_i));												// Selection between Ext Reset and Reset Command

//--------------------------------------------------------------------------------				
//	DELAYING DCM LOCK FOR RESET ASSERTION AFTER CLOCK STABILIZATION
//--------------------------------------------------------------------------------				
SRL16 #(
		.INIT(16'h0000) 														// Initial Value of Shift Register
		) SRL16_inst (
		.Q		(w_srl16),       												// SRL data output
		.A0		(1'b1),     													// Select[0] input
		.A1		(1'b1),     													// Select[1] input
		.A2		(1'b1),     													// Select[2] input
		.A3		(1'b1),     													// Select[3] input
		.CLK	(GLBL_Clk_i),   												// Clock input
		.D		(I0_Dcm_Lock_i)        											// SRL data input
		);
	
//--------------------------------------------------------------------------------				
//	DCM LOCKED ONE-SHOT GENERATOR
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
srl16_ff <= w_srl16;

assign Lock = !srl16_ff & w_srl16;
	
//--------------------------------------------------------------------------------				
//	PULSE STRETCHER FOR GUI RESET ASSERTION      		
//--------------------------------------------------------------------------------				
FDCE #(																			// For pulse stretching
		.INIT(1'b0) 																
   ) FDCE_inst (
		.Q		(w_Q[0]),      														
		.C		(I2_Intrpt_Rst_i | Lock),      													
		.CE		(1'b1),    															
		.CLR	(w_Q[4]),  	
		.D		(1'b1)       														
   );
	
FD #(.INIT(1'b0)) FDCE_inst40 (.Q(w_Q[1]), .C(GLBL_Clk_i), .D(w_Q[0]));			//
FD #(.INIT(1'b0)) FDCE_inst41 (.Q(w_Q[2]), .C(GLBL_Clk_i), .D(w_Q[1]));			// For metastability reduction and 
FD #(.INIT(1'b0)) FDCE_inst42 (.Q(w_Q[3]), .C(GLBL_Clk_i), .D(w_Q[2]));			// to decide the amount of pulse stretch required.
FD #(.INIT(1'b0)) FDCE_inst43 (.Q(w_Q[4]), .C(GLBL_Clk_i), .D(w_Q[3]));			//


	
endmodule
