  // Chip erase time 	: 100 ms
 // Block erase time 	: 25  ms
 // Sector erase time 	: 25  ms
 // Word program time 	: 20  µs

`timescale 1ns / 1ps

module 	SST2Mbit	(
					// Inputs
					GLBL_Clk_i,
					GLBL_Reset_b_i,
					I3_Flash_Op_i,
					I3_Flash_Data_i,
					I3_Flash_Addrs_i,
					I3_Trigger_i,
					
					// Inouts
					TM_Dq_io,
		
					// Outputs
					TM_Addr_o,
					TM_We_b_o,
					TM_Ce_b_o,
					TM_Oe_b_o,
					I8_Flash_Suc_o,
					I8_Flash_Fail_o,
					I3_Ph_o,
					I3_At_o,
					I3_Data_Valid_o,
//////////////////////////////////////////////////////////////////////////////////
					
					I4_50dbm_thr,
					Attn_Readcal,

					
//////////////////////////////////////////////////////////////////////////////////
					sig_o
//////////////////////////////////////////////////////////////////////////////////
					);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input						GLBL_Clk_i;												// Global clock
input						GLBL_Reset_b_i;											// Global reset (active low)
input			[2:0]		I3_Flash_Op_i;											// Flash Write/read/erase/id
input                I3_Trigger_i;											// Flash operations trigger signal
input			[15:0]	I3_Flash_Data_i;										// Flash databus (At+Ph)
input			[16:0]	I3_Flash_Addrs_i;										// Flash address bus

//--------------------------------------------------------------------------------				
// INOUTS
//--------------------------------------------------------------------------------				
inout		  	[15:0]	TM_Dq_io;												// Flash databus

//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output 	reg 	[16:0]	TM_Addr_o;												// Flash address bus
output 	reg				TM_We_b_o; 												// Write enable(active low)
output 	reg        		TM_Ce_b_o;												// Chip enable(active low)
output 	reg        		TM_Oe_b_o;												// Output enable(active low)
output 	reg  	[7:0] 	I3_Ph_o;												// 
output 	reg  	[7:0] 	I3_At_o;												// Flash data read
output 	reg        		I8_Flash_Suc_o;											// Flash operation done successfully
output 	reg        		I8_Flash_Fail_o;										// If 1, flash operation failed and vice versa
output 	reg        		I3_Data_Valid_o;										// Flash read data valid
//////////////////////////////////////////////////////////////////////////////////
output 	reg	[7:0]		I4_50dbm_thr;
output 	reg	[47:0]	Attn_Readcal;


//////////////////////////////////////////////////////////////////////////////////					
output	reg				sig_o;
//////////////////////////////////////////////////////////////////////////////////

//--------------------------------------------------------------------------------				
// INTERCONNECTIONS
//--------------------------------------------------------------------------------				
wire		  	[15:0] 	dq_rd;													// Data bus read mode buffer

//--------------------------------------------------------------------------------				
// SIGNALS
//--------------------------------------------------------------------------------				
reg							tri_en;													// Tri-state enable
reg		  		[15:0]	dq_wr;													// Data bus write mode buffer
reg				[3:0] 	state;													// FSM states
reg        	 	[2:0] 	cmd;                                            		// Flash command
reg        		[22:0] 	cnt_wait;												// Wait time counter
reg         	[2:0] 	itr;                                            		// Iteration
reg         	[5:0] 	cnt_pol;												// Output valid during polling
reg               		flag;
//////////////////////////////////////////////////////////////////////////////////
reg				[15:0]	dq_cdc;
reg				[3:0] 	PAcal_state;
reg				[6:0]		cnt_wait_pa;
reg				[1:0]		cnt_cmd_Attn_Readcal;
reg							power_on_flag;
//reg				[47:0]	Attn_Readcal;
//////////////////////////////////////////////////////////////////////////////////

//--------------------------------------------------------------------------------				
// PARAMETERS
//--------------------------------------------------------------------------------				
parameter		[2:0]	tRC   	= 4;											// Read cycle time				(> 70ns)			
parameter   	[2:0]	tCE   	= 4;											// Chip enable access time		(< 70ns)
parameter   	[1:0]	tAA   	= 3;  											// Adress access time			(< 70ns)
parameter   			tOE   	= 1;  											// Output enable access time	(< 35ns)
parameter   	[1:0] 	tCP 	= 3;    										// CE pulse width				(> 40ns)
parameter   	[9:0]	tBP 	= 1000;											// Word program time			(< 20us)
parameter   	[1:0] 	tWP 	= 3;  											// WE pulse width				(> 40ns)
parameter   	[1:0] 	tWPH    = 2;                                   			// WE high width				(> 30ns)
parameter  		[20:0]	tSE 	= 1250000;  									// Sector erase					(< 25ms)
parameter  		[20:0]	tBE 	= 1250000;										// Block erase					(< 25ms)
parameter  		[22:0]	tSCE	= 5050000;										// Chip erase					(< 100ms)
parameter   	[5:0] 	tPOL    = 50;											// Polling time             	(1us)

parameter		[3:0]	idle	= 0;											// Idle state
parameter		[3:0]	nop	= 1;											// No operation state
parameter		[3:0]	write = 2;											// Write state
parameter		[3:0]	read 	= 3;											// Read state
parameter		[3:0]	erase   = 4;											// Erase state
parameter   	[3:0] polling = 5;											// Data polling algorithm state
parameter		[3:0]	sectorerase	= 6;
parameter		[3:0]	blockerase	= 7;	
parameter		[3:0]	sf_ID_exit	= 8;	
parameter		[3:0]	PAcalibration	= 9;	
parameter		[3:0]	Attn_Read	= 10;	
				
parameter   	[2:0] cmd_wr  	= 3'b000;										// Write command
parameter   	[2:0] cmd_rd  	= 3'b001;										// Read command
parameter   	[2:0] cmd_er  	= 3'b010;										// Erase command
parameter   	[2:0] cmd_scer = 3'b011;										// sector Erase command
parameter   	[2:0] cmd_bker	= 3'b100;										// Block Erase command
parameter   	[2:0] cmd_PAcal	= 3'b101;									// PA cal command
parameter   	[2:0] cmd_Attn_Readcal	= 3'b110;							// Attn_Read command
parameter   	[2:0] cmd_sf_ID_exit	= 3'b111;								// Block Erase command
//--------------------------------------------------------------------------------				
// BI-DIRECTIONAL BUS
//--------------------------------------------------------------------------------				
assign TM_Dq_io = (!tri_en)? dq_wr : 16'bz;										// Data bus in write mode
assign dq_rd = (!tri_en)? 16'bz : TM_Dq_io;										// Data bus in read mode

//--------------------------------------------------------------------------------				
// ASSIGNMENT STATEMENTS
//--------------------------------------------------------------------------------				
//assign poll_bit = dq_rd[7];														// Polling bit			

//////////////////////////////////////////////////////////////////////////////////
//--------------------------------------------------------------------------------------------------------------					
// FOR CHIPSCOPE -> TO BE REMOVED LATER
//--------------------------------------------------------------------------------------------------------------
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)		
    dq_cdc <= 0;
	else
	dq_cdc <= TM_Dq_io;
end

always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)		
	sig_o <= 0;
	else 
	sig_o <= &dq_cdc;
end
//////////////////////////////////////////////////////////////////////////////////

//--------------------------------------------------------------------------------				
// STATE MACHINE
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)															// Initialization
	begin
	    state      		<= sf_ID_exit;
	    TM_Addr_o     	<= 0;
	    TM_We_b_o     	<= 1;
	    TM_Ce_b_o     	<= 1;
	    TM_Oe_b_o     	<= 0;
	    dq_wr      		<= 0;
		itr        		<= 0;
		cmd        		<= cmd_sf_ID_exit;
		cnt_wait   		<= 0;
		tri_en     		<= 1;
		cnt_pol    		<= 0;
		I8_Flash_Fail_o <= 0;
		I8_Flash_Suc_o  <= 0;
		flag       		<= 0;
		I3_Data_Valid_o <= 0;
		I3_Ph_o	 		<= 0;
		I3_At_o	 		<= 0;
		PAcal_state		<=3'b0;
		cnt_wait_pa<= 0; 
		I4_50dbm_thr	<=8'b0;
		cnt_cmd_Attn_Readcal<=0;
		power_on_flag<=1'b0;
		Attn_Readcal<=48'b0;
		
	 end
	 
	else
	begin
	
	//cnt_cmd_Attn_Readcal <= cnt_cmd_Attn_Readcal+1;
	  
		case(state)
			idle
				:	begin
							TM_We_b_o     	<= 1;
							TM_Ce_b_o     	<= 1;
							TM_Oe_b_o     	<= 0;
							tri_en          <= 1;								// Data bus in read mode(Hi-Z)
							I3_Data_Valid_o <= 0;
							itr        		<= 0;
							cmd        		<= 0;
							cnt_wait  		<= 0;
							flag       		<= 0;

							 
							if(I3_Trigger_i)
							begin
								case(I3_Flash_Op_i)
							 
									3'b001 : 	begin							// Write interrupt
													state <= write;
													cmd   <= cmd_wr;
													end
									
									3'b010 : 	begin							// Read interrupt
													state <= read;
												 	cmd   <= cmd_rd;
													end	
									
									3'b100 : 	begin							// Erase interrupt
													state <= erase;
													cmd   <= cmd_er;
													end
									3'b110 : 	begin							// sector Erase interrupt
													state <= sectorerase;
													cmd   <= cmd_scer;
													end
									3'b111 : 	begin							// Block Erase interrupt
													state <= blockerase;
													cmd   <= cmd_bker;
													end					
									3'b011 : 	begin							// ID read interrupt
									            state <= sf_ID_exit;
													cmd   <= cmd_sf_ID_exit;
									          	end
									3'b101 : 	begin							// ID read interrupt
													state <= PAcalibration;
													cmd   <= cmd_PAcal;
													end
												
									default : 	begin
													state <= idle;
													cmd   <= cmd;
													end
												 
								endcase
								
								I8_Flash_Fail_o <= 0;
								I8_Flash_Suc_o  <= 0;
							end
							
							else
							begin
								TM_We_b_o     	<= 1;
								TM_Ce_b_o     	<= 1;
								TM_Oe_b_o     	<= 0;
								tri_en     		<= 1;							// Data bus in read mode(Hi-Z)
								I3_Data_Valid_o <= 0;
								itr       		<= 0;
								cmd        		<= 0;
								cnt_wait   		<= 0;
								flag       		<= 0;

							end
						end 
								
			nop		:	begin
					        if(I8_Flash_Fail_o || I8_Flash_Suc_o)
							begin

								TM_Addr_o   <= 0;
								tri_en    	<= 1;
								TM_We_b_o   <= 1;					
								TM_Ce_b_o   <= 1;					
								TM_Oe_b_o   <= 1;
								cnt_wait  	<= 0;
								cnt_pol  	<= 0;
								state 	  	<= idle;
							end
							
							else 
							begin
								case(cmd)
									 
									cmd_wr 	: 	begin
											        tri_en <= 0;      									// Data bus in Write mode
													state  <= nop;
									
													case(itr)
													
														0 	: 	dq_wr <= 16'h00AA;						// Command 1
														
														1 	: 	dq_wr <= 16'h0055;						// Command 2
														
														2 	: 	dq_wr <= 16'h00A0;						// Command 3
														
														3 	: 	dq_wr <= I3_Flash_Data_i;				// Data to be written
											
															default	:	dq_wr <= dq_wr;
													endcase
													
													if(cnt_wait < tWP)									// WE# low time
													begin
													    TM_We_b_o   <= 0;								// WE# asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait  	<= cnt_wait + 23'b1;
														state     	<= nop;
													end
													
													else if(cnt_wait < (tWP + tWPH))					// WE# high time
													begin
													    TM_We_b_o <= 1;									// WE# de-asserted
														TM_Ce_b_o <= 0;									// CE# asserted
														TM_Oe_b_o <= 1;
														cnt_wait  <= cnt_wait + 23'b1;
														state     <= nop;
													end
													  
													else
													begin
													    itr      <= itr + 2'b1;							// Stages of bus writes
													    cnt_wait <= 0;
															
														if(itr == 3)									// Polling algorithm check
														begin
														    TM_We_b_o <= 1;						
														    TM_Ce_b_o <= 1;						
														    TM_Oe_b_o <= 1;
															itr 	  <= 0;
														    state     <= polling;																	
														end
														
														else
														begin
														    TM_We_b_o <= TM_We_b_o;
														    TM_Ce_b_o <= TM_Ce_b_o;
														    TM_Oe_b_o <= TM_Oe_b_o;
														    state     <= write;
													   end
													end
											    end
												 
												 
												 
										cmd_PAcal 	: 		
														begin
											         TM_We_b_o <= 1;
														TM_Ce_b_o <= 0;									
														TM_Oe_b_o <= 0;										// OE# enabled
														tri_en 	  <= 1;

												   if(cnt_wait < tRC)
													begin
														cnt_wait   		<= cnt_wait + 23'b1;
														I3_Data_Valid_o <= 0;
													    state      		<= nop;
													end
													
													else
													begin
													   cnt_wait   		<= 0;
														I3_Data_Valid_o <= 1;           				// Changed from 0
														I4_50dbm_thr  <= dq_rd[7:0];					// phase
														if (power_on_flag==1'b1)
															state      		<= idle;						// changed from read;
														else
															cmd     		<= cmd_Attn_Readcal;
															
															//state      		<= idle;
															
													end
												end
												
												
										cmd_Attn_Readcal 	: 		
														begin
											         TM_We_b_o <= 1;
														TM_Ce_b_o <= 0;									
														TM_Oe_b_o <= 0;										// OE# enabled
														tri_en 	  <= 1;

															case(cnt_cmd_Attn_Readcal)
															2'b00 :
															begin
																TM_Addr_o <= 17'h08001;	
															end
															2'b01 :
															begin
																TM_Addr_o <= 17'h08002;	
															end
															2'b10 :
															begin
																TM_Addr_o <= 17'h08003;
															end
															default	:  	begin
																TM_Addr_o <= TM_Addr_o;
															end
															endcase	

														if(cnt_wait < tRC)
														begin
															cnt_wait   		<= cnt_wait + 23'b1;
															I3_Data_Valid_o <= 0;
															state      		<= nop;
														end
														
														else
														begin
															cnt_wait   		<= 0;
															I3_Data_Valid_o <= 1;           				// Changed from 0		

															//cnt_cmd_Attn_Readcal <= cnt_cmd_Attn_Readcal+1;

															case(cnt_cmd_Attn_Readcal)
															2'b00 :
															begin
																Attn_Readcal[15:0]  <= dq_rd[15:0];	
																cnt_cmd_Attn_Readcal <= cnt_cmd_Attn_Readcal+2'b01;
															end
															2'b01 :
															begin
																Attn_Readcal[31:16]  <= dq_rd[15:0];
																cnt_cmd_Attn_Readcal <= cnt_cmd_Attn_Readcal+2'b01;																
															end
															2'b10 :
															begin
																Attn_Readcal[47:32]  <= dq_rd[15:0];
																cnt_cmd_Attn_Readcal <= 2'b00;	
																power_on_flag	<= 1'b1;
																state      		<= idle;						// changed from read;
															end
															default	:  	begin
																cnt_cmd_Attn_Readcal <= cnt_cmd_Attn_Readcal+2'b01;
																//Attn_Readcal[47:0]  <= 2'b00;
																//state      		<= idle;	
															end
															endcase															
														
															
														end

													
												end

												
									cmd_rd 	: 	begin
											        TM_We_b_o <= 1;
													TM_Ce_b_o <= 0;									
													TM_Oe_b_o <= 0;										// OE# enabled
													tri_en 	  <= 1;

												    if(cnt_wait < tRC)
													begin
														cnt_wait   		<= cnt_wait + 23'b1;
														I3_Data_Valid_o <= 0;
													    state      		<= nop;
													end
													
													else
													begin
													    cnt_wait   		<= 0;
														I3_Data_Valid_o <= 1;           				// Changed from 0
														I3_Ph_o    		<= dq_rd[7:0];					// phase
														I3_At_o    		<= dq_rd[15:8];					// attenuation
														state      		<= idle;						// changed from read;
													end
												end
											
									cmd_er 	: 	begin
											        tri_en <= 0;      									// Data bus in Write mode
													state  <= nop;
															  
													case(itr)
													
														0 	: 	dq_wr <= 16'h00AA;						// Command 1
														
														1 	: 	dq_wr <= 16'h0055;						// Command 2
														
														2 	: 	dq_wr <= 16'h0080;						// Command 3
															
														3 	: 	dq_wr <= 16'h00AA;						// Command 4
															
														4 	: 	dq_wr <= 16'h0055;						// Command 5
															
														5 	: 	dq_wr <= 16'h0010;						// Command 6
														
														default : dq_wr <= dq_wr;
													endcase
													
													if(cnt_wait < tWP)									// WE# low time
													begin
														TM_We_b_o   <= 0;								// WE# asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait 	<= cnt_wait + 23'b1;
														state    	<= nop;
													end
															  
													else if(cnt_wait < (tWP + tWPH))					// WE# high time
													begin
													    TM_We_b_o   <= 1;								// WE# de-asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait 	<= cnt_wait + 23'b1;
														state    	<= nop;
													end
													
													else
													begin
													    itr <= itr + 2'b1;								// Stages of bus writes
														cnt_wait <= 0;
														
														if(itr == 5)									// Polling algorithm check
														begin
														    TM_We_b_o <= 1;						
														    TM_Ce_b_o <= 1;						
														    TM_Oe_b_o <= 1;
														    state  <= polling;																	
														end
														
														else
														begin

														    state  <= erase;
														end
													end
											    end
									cmd_scer	: 	begin
											        tri_en <= 0;      									// Data bus in Write mode
													state  <= nop;
															  
													case(itr)
													
														0 	: 	dq_wr <= 16'h00AA;						// Command 1
														
														1 	: 	dq_wr <= 16'h0055;						// Command 2
														
														2 	: 	dq_wr <= 16'h0080;						// Command 3
															
														3 	: 	dq_wr <= 16'h00AA;						// Command 4
															
														4 	: 	dq_wr <= 16'h0055;						// Command 5
															
														5 	: 	dq_wr <= 16'h0030;						// Command 6
														
														default : dq_wr <= dq_wr;
													endcase
													
													if(cnt_wait < tWP)									// WE# low time
													begin
														TM_We_b_o   <= 0;								// WE# asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait 	<= cnt_wait + 23'b1;
														state    	<= nop;
													end
															  
													else if(cnt_wait < (tWP + tWPH))					// WE# high time
													begin
													    TM_We_b_o   <= 1;								// WE# de-asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait 	<= cnt_wait + 23'b1;
														state    	<= nop;
													end
													
													else
													begin
													    itr <= itr + 2'b1;								// Stages of bus writes
														cnt_wait <= 0;
														
														if(itr == 5)									// Polling algorithm check
														begin
														    TM_We_b_o <= 1;						
														    TM_Ce_b_o <= 1;						
														    TM_Oe_b_o <= 1;
														    state  <= polling;																	
														end
														
														else
														begin

														    state  <= sectorerase;
														end
													end
											    end	
												
									cmd_bker	: 	begin
																  tri_en <= 0;      									// Data bus in Write mode
																state  <= nop;
																		  
																case(itr)
																
																	0 	: 	dq_wr <= 16'h00AA;						// Command 1
																	
																	1 	: 	dq_wr <= 16'h0055;						// Command 2
																	
																	2 	: 	dq_wr <= 16'h0080;						// Command 3
																		
																	3 	: 	dq_wr <= 16'h00AA;						// Command 4
																		
																	4 	: 	dq_wr <= 16'h0055;						// Command 5
																		
																	5 	: 	dq_wr <= 16'h0050;						// Command 6
																	
																	default : dq_wr <= dq_wr;
																endcase
																
																if(cnt_wait < tWP)									// WE# low time
																begin
																	TM_We_b_o   <= 0;								// WE# asserted
																	TM_Ce_b_o   <= 0;								// CE# asserted
																	TM_Oe_b_o   <= 1;
																	cnt_wait 	<= cnt_wait + 23'b1;
																	state    	<= nop;
																end
																		  
																else if(cnt_wait < (tWP + tWPH))					// WE# high time
																begin
																	 TM_We_b_o   <= 1;								// WE# de-asserted
																	TM_Ce_b_o   <= 0;								// CE# asserted
																	TM_Oe_b_o   <= 1;
																	cnt_wait 	<= cnt_wait + 23'b1;
																	state    	<= nop;
																end
																
																else
																begin
																	 itr <= itr + 2'b1;								// Stages of bus writes
																	cnt_wait <= 0;
																	
																	if(itr == 5)									// Polling algorithm check
																	begin
																		 TM_We_b_o <= 1;						
																		 TM_Ce_b_o <= 1;						
																		 TM_Oe_b_o <= 1;
																		 state  <= polling;																	
																	end
																	
																	else
																	begin

																		 state  <= blockerase;
																	end
																end
															 end	
									cmd_sf_ID_exit 	: 
																begin
											        tri_en <= 0;      									// Data bus in Write mode
													//state  <= nop;
									
													case(itr)
													
														0 	: 	dq_wr <= 16'h00AA;						// Command 1
														
														1 	: 	dq_wr <= 16'h0055;						// Command 2
														
														2 	: 	dq_wr <= 16'h00F0;						// Command 3
														
														
											
															default	:	dq_wr <= 16'h0000;
													endcase
													
													if(cnt_wait < tWP)									// WE# low time
													begin
													    TM_We_b_o   <= 0;								// WE# asserted
														TM_Ce_b_o   <= 0;								// CE# asserted
														TM_Oe_b_o   <= 1;
														cnt_wait  	<= cnt_wait + 23'b1;
														state     	<= nop;
													end
													
													else if(cnt_wait < (tWP + tWPH))					// WE# high time
													begin
													    TM_We_b_o <= 1;									// WE# de-asserted
														TM_Ce_b_o <= 0;									// CE# asserted
														TM_Oe_b_o <= 1;
														cnt_wait  <= cnt_wait + 23'b1;
														state     <= nop;
													end
													  
													else
													begin
													
													   itr<= itr + 2'b1;							// Stages of bus writes
														cnt_wait <= 0;
															
														if(itr == 2)									// Polling algorithm check
														begin
														    TM_We_b_o <= 1;						
														    TM_Ce_b_o <= 1;						
														    TM_Oe_b_o <= 0;
															itr 	  <= 0;
														    state     <= PAcalibration;	
															cmd   <= cmd_PAcal;															 
														end
														
														else
														begin

															  
														    state     <= sf_ID_exit;
															 
													   end
													end
											    end
									default : 	begin

													tri_en     <= 1;     
													TM_We_b_o     <= 1;						
													TM_Ce_b_o     <= 1;						
													TM_Oe_b_o     <= 1;
													cnt_wait   <= 0;
													itr        <= 0;
													I3_Ph_o    <= 0;
													I3_At_o    <= 0;
													state      <= idle;
											    end
								endcase
							end
						end
								
			write	:	begin
				         TM_We_b_o   <= 1;
							TM_Ce_b_o   <= 0;															// CE# asserted, WE# controlled 
							TM_Oe_b_o   <= 1;
				          cnt_wait 	<= 0;
							tri_en   	<= 1;								
							state    	<= nop;

							case(itr)
								 
								0 	: 	TM_Addr_o <= 17'h5555;
										
								1 	: 	TM_Addr_o <= 17'h2AAA;
										
								2 	: 	TM_Addr_o <= 17'h5555;
						
								3 	: 	TM_Addr_o <= I3_Flash_Addrs_i;
	
								default : TM_Addr_o <= TM_Addr_o;
							endcase
						end
								
			read	:	begin
                     state      <= nop;
							I3_Data_Valid_o <= 0;
							tri_en     <= 1;															// Dq in read mode							
						   TM_We_b_o <= 1;
							TM_Ce_b_o <= 0;																// CE# asserted
						   TM_Oe_b_o <= 1; 
							TM_Addr_o <= I3_Flash_Addrs_i;
						end
						
			PAcalibration	:	begin
			
								 if(cnt_wait < 10)
								begin	
								cnt_wait<=cnt_wait+23'b1;
								end
								else
								begin
									cnt_wait<=23'b0;
									state    	<= nop;
									I3_Data_Valid_o <= 0;
									tri_en     <= 1;														// Dq in read mode								
									TM_We_b_o <= 1;
									TM_Ce_b_o <= 0;																// CE# asserted
									TM_Oe_b_o <= 1; 
									TM_Addr_o <= 17'h00280;										
								end
													
						end
			erase	:  	begin
							TM_We_b_o   <= 1;
							TM_Ce_b_o   <= 0;															// CE# asserted, WE# controlled 
							TM_Oe_b_o   <= 1;
				            cnt_wait <= 0;
							tri_en   <= 1;								
							state    <= nop;

                       case(itr)
									 
								0 	: 	TM_Addr_o <= 17'h5555;
											
								1 	: 	TM_Addr_o <= 17'h2AAA;
								
								2 	: 	TM_Addr_o <= 17'h5555;
								
								3 	: 	TM_Addr_o <= 17'h5555;
								
								4 	: 	TM_Addr_o <= 17'h2AAA;
								
								5 	: 	TM_Addr_o <= 17'h5555;
								
									default : TM_Addr_o <= TM_Addr_o;
							endcase
						end
			sectorerase	:  	begin
												TM_We_b_o   <= 1;
												TM_Ce_b_o   <= 0;															// CE# asserted, WE# controlled 
												TM_Oe_b_o   <= 1;
													cnt_wait <= 0;
												tri_en   <= 1;								
												state    <= nop;

											 case(itr)
													 
												0 	: 	TM_Addr_o <= 17'h5555;
															
												1 	: 	TM_Addr_o <= 17'h2AAA;
												
												2 	: 	TM_Addr_o <= 17'h5555;
												
												3 	: 	TM_Addr_o <= 17'h5555;
												
												4 	: 	TM_Addr_o <= 17'h2AAA;
												
												5 	: 	TM_Addr_o <= I3_Flash_Addrs_i;
												
													default : TM_Addr_o <= TM_Addr_o;
											endcase
									end		

				blockerase	:  	begin
										TM_We_b_o   <= 1;
										TM_Ce_b_o   <= 0;															// CE# asserted, WE# controlled 
										TM_Oe_b_o   <= 1;
											cnt_wait <= 0;
										tri_en   <= 1;								
										state    <= nop;

											 case(itr)
													 
												0 	: 	TM_Addr_o <= 17'h5555;
															
												1 	: 	TM_Addr_o <= 17'h2AAA;
												
												2 	: 	TM_Addr_o <= 17'h5555;
												
												3 	: 	TM_Addr_o <= 17'h5555;
												
												4 	: 	TM_Addr_o <= 17'h2AAA;
												
												5 	: 	TM_Addr_o <= I3_Flash_Addrs_i;
												
													default : TM_Addr_o <= TM_Addr_o;
											endcase
								end	
						
			sf_ID_exit  	: begin
									
										TM_We_b_o   <= 1;
										TM_Ce_b_o   <= 0;															// CE# asserted, WE# controlled 
										TM_Oe_b_o   <= 1;
											cnt_wait <= 0;
										tri_en   <= 1;								
										state    <= nop;

										 case(itr)
												 
											0 	: 	TM_Addr_o <= 17'h5555;
														
											1 	: 	TM_Addr_o <= 17'h2AAA;
											
											2 	: 	TM_Addr_o <= 17'h5555;	
											
										default : TM_Addr_o <= TM_Addr_o;
										
										endcase
									end	

											  
								
			polling :   begin
				            TM_Addr_o <= TM_Addr_o;
								tri_en <= 1;
				
												case(cmd)
												 
												cmd_wr 	: if(cnt_wait < tBP)											// Timed for 20us write cycle completion
															begin
																cnt_wait <= cnt_wait + 23'b1;
																TM_We_b_o   <= 1;
																TM_Ce_b_o   <= 1;									
																TM_Oe_b_o   <= 1;
																state    <= polling;
															end
															
															else if(cnt_pol < tPOL) 									// 1us timer
															begin
																cnt_pol  <= cnt_pol + 6'b1; 
																TM_We_b_o   <= 1;
																TM_Ce_b_o   <= 1;									
																TM_Oe_b_o   <= 1; 
																cnt_wait <= cnt_wait;
																state    <= polling;
															end
															
															else if(cnt_pol < (tCE + tPOL+tPOL))
															begin														// Read command for status initiated
																TM_We_b_o   <= 1;		
																TM_Ce_b_o   <= 0;									
																TM_Oe_b_o   <= 0; 
																tri_en   <= 1;											// Dq in read mode
																cnt_wait <= cnt_wait;
																cnt_pol  <= cnt_pol + 2'b1;
																state    <= polling;
															end
																	
															else														// Polling algorithm
															begin
																
																
																if(dq_rd == dq_wr)   
																begin
																	if(!flag)
																	begin
																		flag     <= !flag;
																		cnt_wait <= cnt_wait;
																		state    <= polling;
																		
																		TM_We_b_o  <= 1;		
																		TM_Ce_b_o  <= 1;									
																		TM_Oe_b_o  <= 1; 
																		cnt_pol <= 0;
																	end
																 
																	else												// Double check the status
																	begin
																		flag      <= 0;
																		I8_Flash_Suc_o  <= 1;							// Flash operation successful
																		I8_Flash_Fail_o <= 0;			
																		cnt_wait  <= 0;
																		
																		state     <= idle;
																	end
																end

																else
																begin
																	I8_Flash_Fail_o <= 1;
																	I8_Flash_Suc_o  <= 0;
																	cnt_wait  <= 0;
																	state     <= nop;
																end
															end
														
												cmd_er 	:  	if(cnt_wait < tSCE)											// Timed for 100ms erase cycle completion
																		begin
																			cnt_wait <= cnt_wait + 23'b1;
																			TM_We_b_o   <= 1;
																			TM_Ce_b_o   <= 1;									
																			TM_Oe_b_o   <= 1;
																			state    <= polling;
																		end
																		
																		else if (cnt_wait == tSCE  || cnt_wait < tSCE+4  )	
																			begin	
																			TM_We_b_o   <= 1;		
																			TM_Ce_b_o   <= 0;									
																			TM_Oe_b_o   <= 0; 
																			tri_en   <= 1;	
																			cnt_wait <= cnt_wait + 23'b1;
																			end
																		else if (cnt_wait == tSCE+4)	
																				if(dq_rd  == 16'hFFFF)
																				begin
																					 I8_Flash_Fail_o <= 0;
																					I8_Flash_Suc_o  <= 1;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end
																				
																				else
																				begin
																					 I8_Flash_Fail_o <= 1;
																					I8_Flash_Suc_o  <= 0;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end
																		
											cmd_scer 	:  	if(cnt_wait < tSE)											// Timed for 100ms erase cycle completion
																		begin
																			cnt_wait <= cnt_wait + 23'b1;
																			TM_We_b_o   <= 1;
																			TM_Ce_b_o   <= 1;									
																			TM_Oe_b_o   <= 1;
																			state    <= polling;
																		end
																		
																				else if (cnt_wait == tSCE  || cnt_wait < tSCE+4  )	
																			begin	
																			TM_We_b_o   <= 1;		
																			TM_Ce_b_o   <= 0;									
																			TM_Oe_b_o   <= 0; 
																			tri_en   <= 1;	
																			cnt_wait <= cnt_wait + 23'b1;
																			end
																		else if (cnt_wait == tSCE+4)	
																				if(dq_rd  == 16'hFFFF)
																				begin
																					 I8_Flash_Fail_o <= 0;
																					I8_Flash_Suc_o  <= 1;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end
																				
																				else
																				begin
																					 I8_Flash_Fail_o <= 1;
																					I8_Flash_Suc_o  <= 0;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end	

											cmd_bker 	:  	if(cnt_wait < tBE)											// Timed for 100ms erase cycle completion
																	begin
																		cnt_wait <= cnt_wait + 23'b1;
																		TM_We_b_o   <= 1;
																		TM_Ce_b_o   <= 1;									
																		TM_Oe_b_o   <= 1;
																		state    <= polling;
																	end
																	
																		else if (cnt_wait == tSCE  || cnt_wait < tSCE+4  )	
																			begin	
																			TM_We_b_o   <= 1;		
																			TM_Ce_b_o   <= 0;									
																			TM_Oe_b_o   <= 0; 
																			tri_en   <= 1;	
																			cnt_wait <= cnt_wait + 23'b1;
																			end
																		else if (cnt_wait == tSCE+4)	
																				if(dq_rd  == 16'hFFFF)
																				begin
																					 I8_Flash_Fail_o <= 0;
																					I8_Flash_Suc_o  <= 1;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end
																				
																				else
																				begin
																					 I8_Flash_Fail_o <= 1;
																					I8_Flash_Suc_o  <= 0;
																					cnt_wait  <= 0;
																					 state     <= idle;
																				end
												default :   begin
																	I8_Flash_Fail_o <= 0;
																I8_Flash_Suc_o  <= 0;
																cnt_wait  <= 0;
																cnt_pol   <= 0;
																TM_We_b_o    <= 1;
																TM_Ce_b_o    <= 1;									
																TM_Oe_b_o    <= 1;
																cnt_wait  <= 0;
																	state     <= idle;
															  end
												 
												endcase 
									end
									
				default	:  	begin
									state     <= idle;
									TM_Addr_o    <= 0;
									TM_We_b_o    <= 1;
									TM_Ce_b_o    <= 1;
									TM_Oe_b_o    <= 0;
									dq_wr     <= dq_wr;
									itr       <= 0;
									cmd       <= 0;
									cnt_wait  <= 0;
									tri_en    <= 1;
									cnt_pol   <= 0;
									I8_Flash_Fail_o <= 0;
									I8_Flash_Suc_o  <= 0;
									flag      <= 0;
								end
		endcase
	
end
end
endmodule
