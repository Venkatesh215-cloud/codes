/********************************************************************************************************
DATABUS FOR FLASH
|-----|-----------------------------------------|-----|-----------------------------------------|
|  0  |           Attn Characterization	        |  0  |  		  Phase Characterization	    |
|-----|-----------------------------------------|-----|-----------------------------------------|
  15    14    13    12    11    10     9     8     7     6     5     4     3     2     1     0  

ADDRESS BUS FOR FLASH
|-----|-----|-----------------|-----|-----------------------|-----|-----------------------------------|
|  1  | CF1 | Temp Range      |Tx/Rx|     Freq Range  		|At/Ph|	    State(Mem Address)	      |
|-----|-----|-----------------|-----|-----------------------|-----|-----------------------------------|
  16    15    14    13    12    11    10     9     8     7     6     5     4     3     2     1     0  
********************************************************************************************************/

`timescale 1ns / 1ps 

module 	RF_CONTROLS		(
						// Inputs
						GLBL_Clk_i,		
						GLBL_Reset_b_i,	
						TM_Prf_i,						
						I2_Trig_Mode_i,
						I2_Trig_Flash_i,
						I2_Trig_Load_i,	
						I2_Trig_Status_i,
						I2_Mode_Sel_i,
						I2_Temp_Rng_i,
						I2_Freq_Rng_i,
						I2_Fl_attn,
						I2_Fl_PA,
						I2_Fl_Cf1_i,
						I2_Fl_Op_i,
						I2_Fl_At_Ph_i,
						I2_Fl_Tx_Rx_i,
						I2_Fl_AtPh_St_i,
						I2_Fl_offset_add,
						I2_Fl_attn_Tx,
						I2_Fl_attn_Rx,												
						I2_Fl_Cf_Attn_i,
						I2_Fl_Cf_Ph_i,
						I2_Cmd_Tx_Ph_i,
						I2_Cmd_Tx_At_i,
						I2_Cmd_Rx_Ph_i,
						I2_Cmd_Rx_At_i,
						I2_Cmd_Id_i,					
						I4_Ther_Rng_i,
						I4_Excess_Temp_i,
						I5_Data_Valid_i,
						I5_Fl_Ph_i,  
						I5_Fl_At_i, 
						I6_Fifo_Rd_i,
						I6_Fifo_Rst_i,
						
						// Outputs
						TM_Tr_Switch_o,
						TM_Tx_Spdt_o,
						TM_Rx_Spdt_o,
						TM_Prot_Sw_o,
						TM_Etx_o,
						TM_Rx_Gates_o,
						TM_Tx_Sp_En_o,
						TM_Rx_Sp_En_o,
						TM_Ctrl_Vd_o,
						TM_Attn_b_o,		
						TM_Phase_o,			
						I4_Intrpt_Adc_o,
						I5_Intrpt_Flash_o,	
						I5_Flash_Data_o,	
						I5_Flash_Addrs_o,	
						I5_Flash_Op_o,
						I6_Intrpt_Status_o,							
						I6_Mon_Prt_o,		
						I6_Excess_Duty_o,
						I6_Fifo_Full_o,
                  I6_Fifo_Empty_o,
                  I6_Fifo_Valid_o,
						I6_Fifo_Dout_o,
						State_Flash_o,
						I6_CF_TX_AT_O,
						I6_CF_TX_PH_O,
						I6_CF_RX_AT_O,
						I6_CF_RX_PH_O,
						I4_PRF_glich_free
						);                       

//--------------------------------------------------------------------------------				
// INPUTS 
//--------------------------------------------------------------------------------				
input						GLBL_Clk_i;												// Global clock 50MHz
input		            GLBL_Reset_b_i;	                                        // Global reset (active low)
input		            TM_Prf_i;                                               // PRT input										
input		            I2_Trig_Mode_i;                                         // Trigger indicating mode select command is received
input		            I2_Trig_Flash_i;                                        // Trigger for flsh command frames (flash operations)
input		            I2_Trig_Load_i;	                                        // Trigger for RF operations
input		            I2_Trig_Status_i;                                       // Trigger to acquire statuses
input			 [1:0]	I2_Mode_Sel_i;											// Tx/Rx path control (mode select)
input		    [2:0]   I2_Temp_Rng_i;                            				// Temperature range from command
input		    [3:0]   I2_Freq_Rng_i;                            				// Frequency range from mode select command


input		            I2_Fl_attn;	
input			[7:0]		I2_Fl_attn_Tx;
input			[7:0]		I2_Fl_attn_Rx;
input			[1:0]		I2_Fl_offset_add;
											
input		            I2_Fl_PA;												//PA calibration
input		            I2_Fl_Cf1_i;											// Flag indicating CF1 data to be loaded into flash
input		    [2:0]   I2_Fl_Op_i;	                              				// Flash operation (write/read/erase)
input		            I2_Fl_At_Ph_i;                            				// Flash address At/Ph
input		            I2_Fl_Tx_Rx_i;                            				// Flash address Tx/Rx
input		    [5:0]   I2_Fl_AtPh_St_i;                          				// Flash address State
input		    [7:0]   I2_Fl_Cf_Attn_i;                          				// Attenuation data to be loaded to flash
input		    [7:0]   I2_Fl_Cf_Ph_i;                            				// Phase data to be loaded to flash
input		    [6:0]   I2_Cmd_Tx_Ph_i;                           				// Tx phase state
input		    [6:0]   I2_Cmd_Tx_At_i;                           				// Tx attenuation state
input		    [6:0]   I2_Cmd_Rx_Ph_i;											// Rx phase state
input		    [6:0]   I2_Cmd_Rx_At_i;                           				// Rx attenuation state
input		    [3:0]   I2_Cmd_Id_i;                              				// Frame ID
input		    [2:0]   I4_Ther_Rng_i;                            				// Temperature range using thermistor data
input						I4_Excess_Temp_i;										// Excess temperature > 95°C
input						I5_Data_Valid_i;										// Flash read data valid
input		    [7:0]   I5_Fl_Ph_i;                               				// Flash read (phase data)
input		    [7:0]   I5_Fl_At_i;                               				// Flash read (attenuation data)
input						I6_Fifo_Rd_i;											// Fifo read issued while acknowledging back to TRU
input						I6_Fifo_Rst_i;											// Fifo reset after 64 reads to clear the buffer
  
//--------------------------------------------------------------------------------				
// OUTPUTS 
//--------------------------------------------------------------------------------				
output  reg					TM_Tr_Switch_o;											//
output  reg					TM_Tx_Spdt_o;											//
output  reg          	TM_Rx_Spdt_o;											//
output  reg          	TM_Prot_Sw_o;                		            		//
output  reg          	TM_Etx_o;              		            				//
output  reg          	TM_Rx_Gates_o; 											//
output  reg          	TM_Tx_Sp_En_o;											//
output  reg       		TM_Rx_Sp_En_o;											//
output  reg      			TM_Ctrl_Vd_o;											//
output  reg		[5:0]		TM_Attn_b_o;											// 6 bit attenuator 
output  reg		[5:0]		TM_Phase_o;												// 6 bit phase shifter
output  reg					I4_Intrpt_Adc_o;										//
output  reg         		I5_Intrpt_Flash_o;										// Trigger for flash
output  reg		[15:0]	I5_Flash_Data_o;										// Write data for flash
output  reg		[16:0]	I5_Flash_Addrs_o;										// Write/Read address for flash
output  reg		[2:0]		I5_Flash_Op_o;											// Flash operations
output  reg					I6_Intrpt_Status_o;										// Interrupt to trigger acknowledge module										
output  	         		I6_Mon_Prt_o;											// PRT status output 0 - Failure, 1 - Healthy
output  reg					I6_Excess_Duty_o;										// Excess duty on PRF 0 - Healthy, 1 - Failure
output						I6_Fifo_Full_o;											// 
output						I6_Fifo_Empty_o;                                        //
output						I6_Fifo_Valid_o;                                        //
output			[15:0]	I6_Fifo_Dout_o;                                         //
output  reg		[2:0]		State_Flash_o;
output  reg		[5:0]		I6_CF_TX_AT_O;
output  reg		[5:0]		I6_CF_TX_PH_O;
output  reg		[5:0]		I6_CF_RX_AT_O;
output  reg		[5:0]		I6_CF_RX_PH_O;
output  reg					I4_PRF_glich_free;
//--------------------------------------------------------------------------------				
// INTERCONNECTIONS
//--------------------------------------------------------------------------------				



//--------------------------------------------------------------------------------				
// SIGNALS 
//--------------------------------------------------------------------------------				
reg				[1:0]	prf_ff;													// Synchronizer stages of FFs
reg         			pulse;													// Pre triggger
reg      		[3:0] cnt_timing;												// Up-counter
reg				[1:0]	St_duty;
reg				[2:0]	St_flsh;
reg						St_itr;
reg						St_Load;
reg						St_Cf;
reg						Prt_Always_Low;
reg				[6:0]	cnt_state;
reg				[19:0]cnt_pw;
//reg				[21:0]cnt_prt;
reg				[25:0]cnt_prt;						//modified to 26 bits for accommodating Min of 1Hz PRT
reg						Cf1_done;
reg				[15:0]Cf1_Tx;
reg				[15:0]Cf1_Rx;
reg				[15:0]Cf2_Tx_At;
reg				[15:0]Cf2_Rx_At;
reg				[15:0]Cf2_Tx_Ph;
reg				[15:0]Cf2_Rx_Ph;
reg						Fifo_Wr;
reg				[1:0]	itr;
reg						Trig_Done;
reg				[5:0]	Buff_Tx_Ph;
reg				[5:0]	Buff_Tx_At;
reg				[5:0]	Buff_Rx_Ph;
reg				[5:0]	Buff_Rx_At;
reg				[1:0]	Flash_Valid;
wire				[7:0]	addsum;
reg				[7:0]	add_var1;
reg				[7:0]	add_var2;
reg				[5:0]	add_state;
reg						adden;
reg				[4:0]	count_lo;
reg				[4:0]	count_hg;
reg				[2:0]	excess_prt;
reg				[2:0]	min_pw;					//added to incorporate flag for minimum PW check
reg				[23:0]prf_ip;

//--------------------------------------------------------------------------------				
// FIFO TO STORE FLASH READBACK VALUES
//--------------------------------------------------------------------------------				



fifo U0 (
  .clk(GLBL_Clk_i), // input clk
  .rst(~GLBL_Reset_b_i | I6_Fifo_Rst_i), // input rst
  .din({I5_Fl_At_i,I5_Fl_Ph_i}), // input [15 : 0] din
  .wr_en(Fifo_Wr), // input wr_en
  .rd_en(I6_Fifo_Rd_i), // input rd_en
  .dout(I6_Fifo_Dout_o), // output [15 : 0] dout
  .full(I6_Fifo_Full_o), // output full
  .empty(I6_Fifo_Empty_o), // output empty
  .valid(I6_Fifo_Valid_o) // output valid
);
adder_ph_attn_comp U1 (
  .A(add_var1), // input [7 : 0] a
  .B(add_var2), // input [7 : 0] b
  .CLK(GLBL_Clk_i), // input clk
  .CE(adden), // input ce
  .S(addsum) // output [7 : 0] s
);
//--------------------------------------------------------------------------------				
// FLASH OPERATIONS TRIGGER
//--------------------------------------------------------------------------------			
always@(posedge GLBL_Clk_i)
begin
	if(!GLBL_Reset_b_i)															// Synchronous Reset (Active low)
	begin
		cnt_state          <= 0;
		I5_Intrpt_Flash_o  <= 0;
		I5_Flash_Data_o    <= 0;
		I5_Flash_Addrs_o   <= 0;
		St_flsh            <= 0;
		I5_Flash_Op_o      <= 3'b000;
		Cf1_Tx             <= 0;
		Cf1_Rx             <= 0;
		Cf2_Tx_At		   <= 0;
		Cf2_Rx_At          <= 0;
		Cf2_Tx_Ph		   <= 0;
		Cf2_Rx_Ph          <= 0;
		Cf1_done		   <= 0;
		Fifo_Wr            <= 0;
		itr                <= 0;
		I4_Intrpt_Adc_o    <= 0;
		I6_Intrpt_Status_o <= 0;
		Trig_Done          <= 0;
		St_itr             <= 0;
		Flash_Valid        <= 2'b00;
		
	end
	
	else 
	begin
		Flash_Valid[0] <= I5_Data_Valid_i;
		Flash_Valid[1] <= Flash_Valid[0];
		State_Flash_o  <= St_flsh;
		
		case(St_flsh)
			
			0	:	if(I2_Trig_Flash_i)											// Trigger for flash operations
					begin
						I6_Intrpt_Status_o   <= 0;
					   St_flsh           <= 1; 
						I5_Intrpt_Flash_o <= 0;
						I4_Intrpt_Adc_o   <= 0;
						Trig_Done         <= 0;
					end
					
					else if(I2_Trig_Load_i)										// Trigger for loading attenuator/phase shifter
					begin
						I6_Intrpt_Status_o   <= 0;
						I5_Intrpt_Flash_o <= 0;
						I4_Intrpt_Adc_o   <= 0;
						Trig_Done         <= 0;
						
						if(I2_Mode_Sel_i == 2'b11)								// Tx & Rx paths 'ON'
						St_flsh           <= 2;									// Perform Compensation
						else
						St_flsh           <= 0;									// Any other mode, do not perform compensation
					end
					
					else if(I2_Trig_Status_i)
					begin
						I6_Intrpt_Status_o   <= 0;
						St_flsh           <= 4;
						I4_Intrpt_Adc_o   <= 1;
						I5_Intrpt_Flash_o <= 0;
						Cf1_done          <= 0;
						Trig_Done         <= 0;
					end
					
					else if(I2_Trig_Mode_i)
					begin
						I6_Intrpt_Status_o   <= 0;
						Cf1_done          <= 0;
						St_flsh           <= 0;
						I4_Intrpt_Adc_o   <= 0;
						I5_Intrpt_Flash_o <= 0;
						Trig_Done         <= 0;
					end
					
					else
					begin
						I6_Intrpt_Status_o   <= 0;
						St_flsh           <= 0;
						I4_Intrpt_Adc_o   <= 0;
						I5_Intrpt_Flash_o <= 0;
						Trig_Done         <= 0;
					end
					
			1	:	begin
						Cf1_done <= Cf1_done;
						
						case(I2_Fl_Op_i)
						
							3'b001	:	begin													// Flash write
											I5_Intrpt_Flash_o <= 1;
											
											St_flsh           <= 0;								// CF1 -> phase field in flash write command frame
											I5_Flash_Op_o     <= 3'b001;
													
											if (I2_Fl_attn)
											begin
												I5_Flash_Addrs_o  <= {1'b0, 1'b1,  3'b000, 1'b0,4'b0, 1'b0, 4'b0 , I2_Fl_AtPh_St_i[1:0]};
												I5_Flash_Data_o   <= {I2_Fl_attn_Tx,I2_Fl_attn_Rx};
											end
											else if (I2_Fl_PA)
											begin
												I5_Flash_Addrs_o  <= {1'b0, 1'b0,  3'b000, 1'b0,I2_Freq_Rng_i, 1'b0, I2_Fl_AtPh_St_i};
												I5_Flash_Data_o   <= {I2_Fl_Cf_Attn_i, I2_Fl_Cf_Ph_i};
											end
											else
											begin
												if(I2_Fl_Cf1_i)										// Correction factor 1 write
												begin
													I5_Flash_Addrs_o  <= {1'b1, 1'b1, 3'b000, I2_Fl_Tx_Rx_i, I2_Freq_Rng_i, 7'b0};
													I5_Flash_Data_o   <= {I2_Fl_Cf_Attn_i, I2_Fl_Cf_Ph_i};
												end
												else												// Correction factor 2 write
												begin
													I5_Flash_Addrs_o  <= {1'b1, 1'b0,  I2_Temp_Rng_i, I2_Fl_Tx_Rx_i,I2_Freq_Rng_i, I2_Fl_At_Ph_i, I2_Fl_AtPh_St_i};
													I5_Flash_Data_o   <= {I2_Fl_Cf_Attn_i, I2_Fl_Cf_Ph_i};
												end
											end
										end
										
							3'b010	:	begin													// Flash read
											case(St_itr)
											
												0	:	if(cnt_state < 64)									// 64 states' read
														begin
															if (I2_Fl_attn)
															begin
																I5_Flash_Addrs_o  <= {1'b0, 1'b1,  3'b000, 1'b0,4'b0, 1'b0, cnt_state[5:0]};
															end
															else if (I2_Fl_PA)
															begin
																I5_Flash_Addrs_o  <= {1'b0, 1'b0,  3'b000, 1'b0,I2_Freq_Rng_i, 1'b0, cnt_state[5:0]};
															end
															else
															begin
																	if(I2_Fl_Cf1_i)										// Correction factor 1 write
																
																	I5_Flash_Addrs_o  <= {1'b1, 1'b1,  3'b000, I2_Fl_Tx_Rx_i,I2_Freq_Rng_i, 1'b0, cnt_state[5:0]};
																	else												// Correction factor 2 write
																
																	I5_Flash_Addrs_o  <= {1'b1, 1'b0,  I2_Temp_Rng_i, I2_Fl_Tx_Rx_i,I2_Freq_Rng_i, I2_Fl_At_Ph_i, cnt_state[5:0]};
															end 
															St_flsh			  <= 1;
															I5_Intrpt_Flash_o <= 1;
															I5_Flash_Data_o   <= 0;
															I5_Flash_Op_o     <= 3'b010;
															St_itr            <= 1;
															Fifo_Wr           <= 0;
														end
														
														else
														begin
															St_flsh           <= 0;
															cnt_state         <= 0;
															I5_Flash_Addrs_o  <= 0;
															I5_Intrpt_Flash_o <= 0;
															I5_Flash_Data_o   <= 0;
															I5_Flash_Op_o     <= 3'b000;
															Fifo_Wr           <= 0;
															St_itr            <= 0;
														end		
												
												1	:	if(I5_Data_Valid_i)								// Flash Read done
														begin
															cnt_state         <= cnt_state + 7'b1;
															Fifo_Wr           <= 1;
															St_itr            <= 0;
															I5_Intrpt_Flash_o <= 0;
//														
															St_flsh           <= 1;
														end
														
														else
														begin
															cnt_state         <= cnt_state;
															Fifo_Wr           <= 0;
															St_itr            <= 1;
															St_flsh           <= 1;
															I5_Intrpt_Flash_o <= 0;
//														
														end
														
												default	:	begin
																cnt_state         <= cnt_state;
																Fifo_Wr           <= 0;
																St_itr            <= 0;
																St_flsh           <= 1;
																I5_Intrpt_Flash_o <= 0;
//															
															end
											endcase
										end
			
							3'b100	:	begin													// Flash chip erase
											I5_Intrpt_Flash_o <= 1;
											I5_Flash_Data_o   <= 0;
											I5_Flash_Addrs_o  <= 0;
											St_flsh           <= 0;
											I5_Flash_Op_o     <= 3'b100;
										end
							3'b110	:	begin													// Flash sector erase
											I5_Intrpt_Flash_o <= 1;
											I5_Flash_Data_o   <= 0;											
												
											if(I2_Fl_Cf1_i)	
											I5_Flash_Addrs_o  <= {1'b1, 1'b1,  I2_Temp_Rng_i, I2_Fl_Tx_Rx_i,11'b00000000000};
											else	
											I5_Flash_Addrs_o  <= {1'b1, 1'b0,  I2_Temp_Rng_i, I2_Fl_Tx_Rx_i,11'b00000000000};
											
													St_flsh           <= 0;
													I5_Flash_Op_o     <= 3'b110;
										end
							3'b111	:	begin													// Flash block erase
											I5_Intrpt_Flash_o <= 1;
											I5_Flash_Data_o   <= 0;
											
												if (I2_Fl_attn)
												begin
													I5_Flash_Addrs_o  <= {1'b0, 1'b1,  15'b000000000000000};
												end
												else if (I2_Fl_PA)
													I5_Flash_Addrs_o  <= {1'b0, 1'b0,  15'b000000000000000};
												else
												begin
													if(I2_Fl_Cf1_i)	
													I5_Flash_Addrs_o  <= {1'b1, 1'b1 ,15'b000000000000000};
													else	
													I5_Flash_Addrs_o  <= {1'b1, 1'b0 ,15'b000000000000000};
												end	
													St_flsh           <= 0;
													I5_Flash_Op_o     <= 3'b111;
												
										end	
						3'b011	:	begin													// Flash sotware exit 
											I5_Intrpt_Flash_o <= 1;
											I5_Flash_Data_o   <= 0;
											I5_Flash_Addrs_o  <= 0;
											St_flsh           <= 0;
											I5_Flash_Op_o     <= 3'b011;
										end					
							default	:	begin
											I5_Intrpt_Flash_o <= 0;
											I5_Flash_Data_o   <= 0;
											I5_Flash_Addrs_o  <= 0;
											St_flsh           <= 0;
											I5_Flash_Op_o     <= 3'b000;
										end
						endcase
					end
			
			2	:	if(!Cf1_done)																// If no CF1 data is read or a new freq is selected
					begin
						I5_Intrpt_Flash_o <= 1;
						St_flsh			  <= 3;
						I5_Flash_Op_o     <= 3'b010;											// Flash read
						
						case(itr)

							0	:		I5_Flash_Addrs_o  <= {1'b1, 1'b1,  3'b000, 1'b0,I2_Freq_Rng_i, 1'b0, 6'b0};	// CF1 address (Rx state)
							1	:		I5_Flash_Addrs_o  <= {1'b1, 1'b1,  3'b000, 1'b1,I2_Freq_Rng_i, 1'b0, 6'b0};	// CF1 address (Tx state)
							default	:	I5_Flash_Addrs_o <= I5_Flash_Addrs_o;
						endcase
					end
					
					else
					begin
						I5_Intrpt_Flash_o <= 1;
						St_flsh			  <= 3;
						I5_Flash_Op_o     <= 3'b010;
						
						case(I2_Cmd_Id_i)
							 
							4'd7	:	case(itr)	// Attenuation only command

											0	:	I5_Flash_Addrs_o <= {1'b1, 1'b0,  I4_Ther_Rng_i, 1'b0 ,I2_Freq_Rng_i, 1'b0, I2_Cmd_Rx_At_i[6:1]}; // Rx At
											1	:	I5_Flash_Addrs_o <= {1'b1, 1'b0,  I4_Ther_Rng_i, 1'b1 ,I2_Freq_Rng_i, 1'b0, I2_Cmd_Tx_At_i[6:1]}; // Tx At
											
											default	:	I5_Flash_Addrs_o <= I5_Flash_Addrs_o;
										endcase
							
							4'd8	:	case(itr)	// Phase only command

											0	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b0, I2_Freq_Rng_i, 1'b1, I2_Cmd_Rx_Ph_i[6:1]}; // Rx Ph
											1	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b1, I2_Freq_Rng_i, 1'b1, I2_Cmd_Tx_Ph_i[6:1]}; // Tx Ph
											
											default	:	I5_Flash_Addrs_o <= I5_Flash_Addrs_o;
										endcase
							 
							4'd9	:	case(itr)	// Attenuation & phase command

											
											0	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b0,I2_Freq_Rng_i, 1'b0, I2_Cmd_Rx_At_i[6:1]}; // Rx At
											1	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b0,I2_Freq_Rng_i, 1'b1, I2_Cmd_Rx_Ph_i[6:1]}; // Rx Ph
											2	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b1,I2_Freq_Rng_i, 1'b0, I2_Cmd_Tx_At_i[6:1]}; // Tx At
											3	:	I5_Flash_Addrs_o <= {1'b1, 1'b0, I4_Ther_Rng_i, 1'b1, I2_Freq_Rng_i, 1'b1, I2_Cmd_Tx_Ph_i[6:1]}; // Tx Ph
											
											default	:	I5_Flash_Addrs_o  <= I5_Flash_Addrs_o;
														
										endcase
						
							default	:	begin

											I5_Intrpt_Flash_o <= 0;
											St_flsh 		  <= 3;
										end
							
						endcase
					end
					
			3	:	begin
						I5_Intrpt_Flash_o <= 0;
						
						if(Flash_Valid[0] && !Flash_Valid[1])								// CF1 read
						begin
							if(!Cf1_done)
							begin
								case(itr)
									0	:	begin	
												Cf1_Rx   <= {I5_Fl_At_i, I5_Fl_Ph_i}; 			// CF1 Recieve data read from flash
												itr      <= itr + 1'b1;
												Cf1_done <= 0;
												St_flsh  <= 2;
											end
												
									1	:	begin
												Cf1_Tx   <= {I5_Fl_At_i, I5_Fl_Ph_i}; 			// CF1 transmit data read from flash
												itr      <= 0;
												Cf1_done <= 1;
												St_flsh  <= 2;
											end
											
									default	:	begin
													Cf1_Tx   <= Cf1_Tx;
													Cf1_Rx   <= Cf1_Rx;
													itr      <= 0;
													Cf1_done <= Cf1_done;
													St_flsh  <= 2;
												end		
								endcase
							end
										
							else
							begin
								case(I2_Cmd_Id_i)
									
									4'd7	:	case(itr)	// Attenuation only command
													0	:	begin
																Cf2_Rx_At <= {I5_Fl_At_i, I5_Fl_Ph_i}; 
																itr       <= itr + 1'b1;
																Trig_Done <= 0;
																St_flsh   <= 2;
															end
															
													
													1	:	begin
																Cf2_Tx_At <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= 0;
																Trig_Done <= 1;					// Trigger to load the At/Ph with correction factors
																St_flsh   <= 0;
															end
															
													default	:	begin
																	Cf2_Rx_At <= Cf2_Rx_At;   
																	Cf2_Tx_At <= Cf2_Tx_At;
																	St_flsh   <= 0;
																	Trig_Done <= 0;
																	itr       <= 0;
																	end
												endcase
												
									4'd8	:	case(itr)	// Phase only command
													0	:	begin
																Cf2_Rx_Ph <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= itr + 1'b1;
																Trig_Done <= 0;
																St_flsh   <= 2;
															end
													
													1	:	begin
																Cf2_Tx_Ph <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= 0;
																Trig_Done <= 1;					// Trigger to load the At/Ph with correction factors
																St_flsh   <= 0;
															end													
															
													default	:	begin
																	Cf2_Rx_Ph <= Cf2_Rx_Ph;
																	Cf2_Tx_Ph <= Cf2_Tx_Ph;
																	St_flsh   <= 0;
																	Trig_Done <= 0;
																	itr       <= 0;
																end
												endcase
										
									4'd9	:	case(itr)	// Attenuation & phase command
													0	:	begin
																Cf2_Rx_At <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= itr + 1'b1;
																Trig_Done <= 0;
																St_flsh   <= 2;
															end
															
													1	:	begin
																Cf2_Rx_Ph <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= itr + 1'b1;
																Trig_Done <= 0;
																St_flsh   <= 2;
															end
															
													2	:	begin
																Cf2_Tx_At <= {I5_Fl_At_i, I5_Fl_Ph_i};
																itr       <= itr + 1'b1;
																Trig_Done <= 0;
																St_flsh   <= 2;
															end
															
													3	:	begin
																Cf2_Tx_Ph <= {I5_Fl_At_i, I5_Fl_Ph_i};
																St_flsh   <= 0;
																Trig_Done <= 1;					// Trigger to load the At/Ph with correction factors
																itr       <= 0;
															end
															
													default	:	begin

																	St_flsh   <= 0;
																	Trig_Done <= 0;
																	itr       <= 0;
																end
												endcase				
												
									default	:	begin

													St_flsh   <= 0;
													itr       <= 0;
													Trig_Done <= 0;
												end
								endcase
							end
						end
						
						else
						begin
							St_flsh   <= 3;
							Trig_Done <= 0;
						end
					end
					
			4	:	begin
						I4_Intrpt_Adc_o <= 0;
						St_flsh       <= 0;
						I6_Intrpt_Status_o <= 1;
					end
			
			default	:	begin

							Trig_Done <= 0;
						end
			
		endcase
    end
end 

//--------------------------------------------------------------------------------				
// CORRECTION FACTORS' ADDITION
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
	if(!GLBL_Reset_b_i)
	begin
		Buff_Tx_Ph = 0;
		Buff_Tx_At = 6'b111111;
		Buff_Rx_Ph = 0;
		Buff_Rx_At = 6'b111111;
		St_Load    = 0;
		St_Cf      = 0;
		add_var1<= 8'h0;
		add_var2<= 8'h0;
		adden		<=1'b0;
		add_state<=6'h0;
		I6_CF_TX_PH_O =6'h0;
		I6_CF_TX_AT_O =6'h0;
		I6_CF_RX_PH_O =6'h0;
		I6_CF_RX_AT_O =6'h0;
	end

	else 
	begin
		case(St_Load)
		
			0	:	if(I2_Trig_Load_i)													// Load command
					begin
						St_Load    = 1;
					
					end
			
					else
					begin
						St_Load    = 0;
				
					end
					
			1	:	if(I2_Mode_Sel_i == 2'b11) 										// Tx Rx On
					begin
						case(St_Cf)
							0	:	if(Trig_Done)											// CF1 + CF2 + Command = Current buffer
									begin
										St_Cf = 1;
										
										add_state<=6'h0;										
										adden		<=1'b0;
										add_var1<= 8'h0;
										add_var2<= 8'h0;
									end
									else
									St_Cf = 0;
									
							1	:	begin
										
										case(add_state)
										
//==================================================================================
// Computation for Tx path Phase
//==================================================================================										
										6'h0	:begin	
													add_var1<={1'b0, I2_Cmd_Tx_Ph_i};
													add_var2<=Cf1_Tx[7:0];							//add  commanded phase of transmit path feeder to the commanded phase of transmitter.
													adden<=1'b1;
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
										6'h1	:	add_state<=add_state+1'b1;				//increament  Addition state to add computation time.
										6'h2	:	begin	
													add_var1<=addsum;
													add_var2<=Cf2_Tx_At[7:0];						//Add Commanded phase  due to "attenuator at transmit path" to previous sum.
													add_state<=add_state+1'b1;						//increament  Addition state.		
													end
										6'h3	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.	
										6'h4	:begin
													add_var1<=addsum;
													add_var2<=Cf2_Tx_Ph[7:0];						//Add commanded phase due "phase shifter at transmit" path.
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
										6'h5	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										6'h6	:begin
													add_var1<=addsum;
													add_var2<={7'b0,addsum[0]};					//Add half LSB of the final sum
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
										6'h7	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										
										6'h8	:begin
													Buff_Tx_Ph=addsum[6:1];							//Divide final sum by 2 and assign that value to the Transmitter phase buffer.
													add_state<=add_state+1'b1;						//increament  Addition state.
													end
										6'h9	:begin
													add_var1<=8'b0;									//Make input variables of adder zero for calculating receiver phase.
													add_var2<=8'b0;												
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
										6'hA	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
//==================================================================================
// Computation for Rx path Phase
//==================================================================================
										6'hB	:begin
													add_var1<={1'b0, I2_Cmd_Rx_Ph_i};		
													add_var2<=Cf1_Rx[7:0];							//Add commanded receiver phase and  commanded phase due to receiver feeder.
													add_state<=add_state+1'b1;						//increament  Addition state.		
													end
										6'hC	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										6'hD	:begin
													add_var1<=addsum;
													add_var2<=Cf2_Rx_At[7:0];						//Add previous sum and commanded phase due to receiver attenuator
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
										6'hE	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.	
										6'hF	:begin
													add_var1<=addsum;
													add_var2<=Cf2_Rx_Ph[7:0];						//Add prvious sum and commanded phase due to receiver phase shifter
													add_state<=add_state+1'b1;						//increament  Addition state.				
													end
										6'h10	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.		
										6'h11	:begin
													add_var1<=addsum;
													add_var2<={7'b0,addsum[0]};					//Add  previous sum and half LSB i.e. 8th bit of the sum								
													add_state<=add_state+1'b1;						//increament  Addition state.					
													end
										6'h12	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										
										6'h13	:begin
													Buff_Rx_Ph=addsum[6:1];							//Divide sum by 2 and assign it to receiver phase buffer
													add_state<=add_state+1'b1;						//increament  Addition state.
													end
										6'h14	:begin
													add_var1<=8'b0;
													add_var2<=8'b0;									//Make all input variables of adder zero for new computation 
													add_state<=add_state+1'b1;						//increament  Addition state.			
													end
//==================================================================================
// Computation for Tx path Attenuation
//==================================================================================													
										6'h15	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										6'h16	:	begin
														add_var1<=Cf1_Tx[15:8];							//Add commanded  attenuation due to attenuator of transmitter and
														add_var2<=Cf2_Tx_At[15:8];						//commanded attenuation due transmitter feeder.
														add_state<=add_state+1'b1;						//increament  Addition state.		
													end
										6'h17	:	add_state<=add_state+1'b1;					//increament  Addition state to add computation time.
										6'h18	:	begin
															if (addsum[7]==1'b0)								//if addsum is less than 3F i.e. 64(decimal)
															begin
																add_var1<=addsum;						//Add previous sum and commanded attenuation due to transmit phase shifter 
																add_var2<=Cf2_Tx_Ph[15:8];													
																add_state<=add_state+1'b1;			//increament  Addition state.					
															end
															else
															add_state<=6'h1E;						//else jump to state 6'b011110
														end
										6'h19	:	add_state<=add_state+1;						//increament  Addition state to add computation time.
										6'h1A	:begin
													if (addsum[7]==1'b0)								//if MSB of addition is 0 then,
														begin
														add_var1<=addsum;								//add previous sum and commanded attenuation of transmitter.
														add_var2<={1'b0, I2_Cmd_Tx_At_i};													
														add_state<=add_state+1'b1;					//Increament addition state.					
														end
													else
														add_state<=6'h1E;						//else jump to state 6'b011110
													end
										6'h1B	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										6'h1C	:begin
													if (addsum[7]==1'b0)								//if MSB of addition is 0 then,
														begin
														add_var1<=addsum;
														add_var2<={7'b0,addsum[0]};				//Add half LSB of fimal addition.									
														add_state<=add_state+1'b1;					//Increament addition state.					
														end
													else
														add_state<=6'h1E;							//else jump to state 6'b011110
													end
										6'h1D	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										
										6'h1E	:begin
														if (addsum[7]==1'b0)							//if MSB of addition is 0 then,
															begin
																Buff_Tx_At=~(addsum[6:1]);			//divide addition by 2, subtract it from 63 and assign it to transmitter attenuation buffer.
																add_state<=add_state+1'b1;			//Increament addition state to add computation time.
																
															end 
														else
															begin
																Buff_Tx_At=6'b000000;					//Else send 3F to transmitter attenuation buffer.
																add_state<=add_state+1'b1;
															end
													end
										6'h1F	:begin
													add_var1<=8'b0;									//Make all input variable od adder 0 for further computation.
													add_var2<=8'b0;												
													add_state<=add_state+1'b1;						//Increament addition state.	
													end
										6'h20	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										
//==================================================================================
// Computation for Rx path Attenuation
//==================================================================================

										6'h21	:begin
													add_var1<=Cf1_Rx[15:8];							//Add commanded receiver feeder attenuation and Commanded receiver attenuation
													add_var2<=Cf2_Rx_At[15:8];
													add_state<=add_state+1'b1;						//Increament addition state.	
													end
										6'h22	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										6'h23	:begin
													if (addsum[7]==1'b0)								//if MSB of addition is 0 then,
														begin
														add_var1<=addsum;								//take previous sum
														add_var2<=Cf2_Rx_Ph[15:8];					//Add previous sum and commanded attenuation due to Receive phase shifter								
														add_state<=add_state+1'b1;					//Increament addition state to add computation time.		
														end
													else
														add_state<=6'h29;						//else jump to state 6'b101001 i.e. state 41****************** 
													end
										6'h24	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										6'h25	:begin
													if (addsum[7]==1'b0)								//If MSB of addition is 0 then
														begin
														add_var1<=addsum;								//Add previous sum and commanded receiver attenuation.                                                       
														add_var2<={1'b0, I2_Cmd_Rx_At_i};													
														add_state<=add_state+1'b1;					//Increament addition state.				
														end
													else
														add_state<=6'h29;							//else jump to state 6'b101001.
													end
										6'h26	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										6'h27	:begin
													if (addsum[7]==1'b0)								//if MSB of addition is 0 then,
														begin
														add_var1<=addsum;								//add half LSB of addition.
														add_var2<={7'b0,addsum[0]};													
														add_state<=add_state+1'b1;					//increamet addition state.					
														end
													else
														add_state<=6'h29;							//else jump to 6'b101001
													end
										6'h28	:	add_state<=add_state+1'b1;					//Increament addition state to add computation time.
										6'h29	:begin
														if (addsum[7]==1'b0)							// if MSB of addition is 0 then,
														begin
															Buff_Rx_At=~(addsum[6:1]);				//divide addition by 2 subtract it from 63 and assign it to Receiver attenuation buffer.
															add_var1<=8'b0;							//Make all input variables of adder 0
															add_var2<=8'b0;												
															add_state<=add_state+1'b1;				// increament addition state.
														end
														else
														begin
															Buff_Rx_At=6'b000000;					//else send value 63 ti receiver attenuation buffer
															add_var1<=8'b0;	
															add_var2<=8'b0;							// make all variables of adder input zero												
															add_state<=add_state+1'b1;				// increament addition state.
															
														
														end
														
													end
										6'h2A	:add_state<=add_state+1'b1;					//Increament addition state to add computational time.
										6'h2B	:begin
														adden<=1'b0;
														St_Cf = 0;										//make addition enable 0
														end
										default:	add_state<=6'h0;							
										endcase
							
									end
									
							default	:	St_Cf = 0;
						endcase
						
					end
					
					else 		//other than both Tx and Rx ON case
					begin
						St_Load = 0;
						
						case(I2_Cmd_Id_i)	
						
							4'd7	:	begin 
											Buff_Tx_Ph = Buff_Tx_Ph;
											Buff_Tx_At = ~I2_Cmd_Tx_At_i[6:1];
											Buff_Rx_Ph = Buff_Rx_Ph;
											Buff_Rx_At = ~I2_Cmd_Rx_At_i[6:1];
											
											
											
										end
							
							4'd8	:	begin 
											Buff_Tx_Ph = I2_Cmd_Tx_Ph_i[6:1];
											Buff_Tx_At = Buff_Tx_At;
											Buff_Rx_Ph = I2_Cmd_Rx_Ph_i[6:1];
											Buff_Rx_At = Buff_Rx_At;
										
										end
							
							4'd9	:	begin 
											Buff_Tx_Ph =  I2_Cmd_Tx_Ph_i[6:1];
											Buff_Tx_At = ~I2_Cmd_Tx_At_i[6:1];
											Buff_Rx_Ph =  I2_Cmd_Rx_Ph_i[6:1];
											Buff_Rx_At = ~I2_Cmd_Rx_At_i[6:1];
										
										end
							
							default	:	begin 
											Buff_Tx_Ph = Buff_Tx_Ph;
											Buff_Tx_At = Buff_Tx_At;
											Buff_Rx_Ph = Buff_Rx_Ph;
											Buff_Rx_At = Buff_Rx_At;
										end
						endcase
					end

			default	:	begin
							St_Load    = 0;
						
							
						end
		endcase
		
		
		I6_CF_TX_PH_O =Buff_Tx_Ph;
		I6_CF_TX_AT_O =~Buff_Tx_At;
		I6_CF_RX_PH_O =Buff_Rx_Ph;
		I6_CF_RX_AT_O =~Buff_Rx_At;
	end
end


//--------------------------------------------------------------------------------				
// ATTENUATOR/PHASE SHIFTER LOADING (LSB TRUNCATED)
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
	if(!GLBL_Reset_b_i)
	begin
		TM_Attn_b_o <= 6'b111111;													// Active low outputs
		TM_Phase_o  <= 6'b000000;
	end
	else if (I2_Mode_Sel_i == 2'b11)
	begin
			 if(prf_ff[0] && !prf_ff[1])							//Rising edge of PRT
			begin
				TM_Phase_o  <= Buff_Tx_Ph;											// LSB truncated
				TM_Attn_b_o <= Buff_Tx_At;											// LSB truncated
			end
			
			else if(!prf_ff[0] && prf_ff[1])						//falling edge of PRT
			begin
				 TM_Phase_o  <= Buff_Rx_Ph;										// LSB truncated
				TM_Attn_b_o <= Buff_Rx_At;											// LSB truncated
			end
   end			
	else
	begin
			if(I4_PRF_glich_free)
			begin
				TM_Phase_o  <= Buff_Tx_Ph;											// LSB truncated
				TM_Attn_b_o <= Buff_Tx_At;											// LSB truncated
			end
			else
			begin
				 TM_Phase_o  <= Buff_Rx_Ph;										// LSB truncated
				TM_Attn_b_o <= Buff_Rx_At;											// LSB truncated
			end	
	end 
	
end

//--------------------------------------------------------------------------------				
// SYNCHRONIZER TO REDUCE METASTABILITY 
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i  )
begin
    if(!GLBL_Reset_b_i)	
	begin													// Synchronous Reset (Active low)
	prf_ff <= 0;
	I4_PRF_glich_free<=0; 
	count_hg<=0; 
	count_lo<=0; 
	end
	else																		// Synchronization for reducing metastability
	begin
	
		if (TM_Prf_i)
		begin
			if ( count_hg<24)
			begin
				count_lo<=0;
				count_hg<=count_hg+1;  		//checking for Tx PRT greater than 0.5 us 
			end
			else
			begin
				I4_PRF_glich_free<=1'b1;
				count_hg<=0; 
				count_lo<=0; 
			end

		end	
		else
		begin
			if (count_lo<24)
			begin
				count_hg<=0;
				count_lo<=count_lo+1; 	//checking for Rx PRT greater than 0.5 us 
			end
			else
			begin
				I4_PRF_glich_free<=1'b0;
				count_hg<=0; 
				count_lo<=0; 
			end

		end
		prf_ff[0] <= I4_PRF_glich_free;
		prf_ff[1] <= prf_ff[0];
	end
end 



//--------------------------------------------------------------------------------				
// PW AND PRT MEASUREMENT FOR EXCESS DUTY
//--------------------------------------------------------------------------------			

assign I6_Mon_Prt_o = (Prt_Always_Low | I6_Excess_Duty_o)? 0 : 1;

//(PW -> 10 µs to 2 ms) (PRT -> 0.1 ms to 20 ms)

always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
		cnt_pw           <= 1;
		cnt_prt          <= 0;		
		St_duty          <= 0;
		I6_Excess_Duty_o <= 1;
		Prt_Always_Low   <= 0;
		// excess_prt		  <=3'b000;	
		excess_prt		<=3'b111;						// Modified as default state is protection state
		min_pw			<=3'b111;		
	end
	
	else 
	begin
		case(St_duty)
		
			0	:	if(prf_ff[0] && !prf_ff[1])									// Checking for a rising edge on PRT
					begin
						St_duty         <= 1;									// Checking for PW measurement
						cnt_pw          <= 0;
						cnt_prt         <= 0;
						Prt_Always_Low  <= 0;								// De-asserted							
						
						//if (excess_prt[2:0]==3'b111)
						//I6_Excess_Duty_o <= 1;
						//else
						//I6_Excess_Duty_o <= 0;
						if (excess_prt[2:0]==3'b000 && min_pw[2:0]==3'b000 && Prt_Always_Low == 0)				
							I6_Excess_Duty_o <= 0;						//to allow triggers only after 3 good triggers
						else				
							I6_Excess_Duty_o <= 1;						// to set excess duty flag after 1 excess duty or low PW sensing
						
						
						if(cnt_prt < (9 * cnt_pw) - 1)
						begin
							excess_prt[2]<=excess_prt[1];
							excess_prt[1]<=excess_prt[0];
							excess_prt[0]<=1'b1;
						
							
						end
						else
						begin
														// Excess duty not detected
							excess_prt[2]<=excess_prt[1];
							excess_prt[1]<=excess_prt[0];
							excess_prt[0]<=1'b0;
						end
						
						if( cnt_pw < 250 )			// check for minimum PW 5us
						begin
							min_pw[2]<=min_pw[1];
							min_pw[1]<=min_pw[0];
							min_pw[0]<=1'b1;
						end
						else						// Excess duty not detected
						begin
							min_pw[2]<=min_pw[1];						
							min_pw[1]<=min_pw[0];
							min_pw[0]<=1'b0;
						end
						
						
					end
					
					else							// Checking if(prf_ff[0] && !prf_ff[1]) that is falling edge of PRT is present
					begin
						St_duty <= 0;
						
						// if(cnt_prt < 1000000)									// 20 ms duration
						if(cnt_prt < 2000000)									// 40 ms duration (25Hz)
						begin
							cnt_prt        <= cnt_prt + 1'b1;
							Prt_Always_Low <= 0;
							excess_prt		<= excess_prt;				// added to keep trigger health status as same
							min_pw			<= min_pw;					// added to keep trigger health status as same
						end
						
						else													// No PRT detected
						begin
							cnt_prt        <= cnt_prt;
							Prt_Always_Low <= 1;
							excess_prt		<=3'b111;					// added to keep trigger health status as not good if no trigger is present 
							min_pw			<=3'b111;
							I6_Excess_Duty_o	<= 1;						// added to keep trigger health status as not good if no trigger is present
						end
					end
						
			1	:	begin
						if(cnt_pw <= 100000)										// 2 ms pulse width duration
						begin
							cnt_pw  <= cnt_pw + 1'b1;
							cnt_prt <= cnt_prt + 1'b1;
							
								if(!prf_ff[0] && prf_ff[1])     // Checking for a falling edge on PRT
								begin
									St_duty          <= 0;									
								end							
								else
								begin
									St_duty      <= 1;
								end									
							
						end

						else if(cnt_pw < 1000000)								// 20 ms
						begin
							cnt_pw           <= cnt_pw + 1'b1;
							cnt_prt          <= cnt_prt + 1'b1;
							I6_Excess_Duty_o <= 1;								// Excess duty detected
						
							if(!prf_ff[0] && prf_ff[1])
							St_duty <= 0;

							else
							St_duty <= 1;
						end
						
						else
						begin
							if(!prf_ff[0] && prf_ff[1])
							St_duty <= 0;
							else
							St_duty <= 1;
						end
					end
					
			default	:	begin
							cnt_pw           <= 0;
							cnt_prt          <= 0;
							St_duty          <= 0;
							I6_Excess_Duty_o <= 1;
							Prt_Always_Low   <= 0;
						end
		endcase					
	end
end

//--------------------------------------------------------------------------------				
// TIMING GENERATION THROUGH MODE SELECT FRAME
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
	    pulse  		  <= 0;
		cnt_timing    <= 9;
	end
	
	else if(I4_PRF_glich_free)
	begin
		pulse      <= 1;
		cnt_timing <= 0;
	end
	
	else if(cnt_timing < 9)														// 200ns after trailing edge on PRF
	begin
		pulse      <= 1;
		cnt_timing <= cnt_timing + 1'b1;
	end
	
	else
	begin
		pulse      <= 0;
	end
end
   	
//--------------------------------------------------------------------------------				
// TIMING GENERATION'S OUTPUT ASSIGNMENTS
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)															// Tx -> OFF, Rx -> OFF	(Default)
	begin
		TM_Tr_Switch_o	<= 0;
		TM_Tx_Spdt_o	<= 0;	
		TM_Rx_Spdt_o	<= 1;
		TM_Prot_Sw_o    <= 1;
		TM_Etx_o        <= 0;
		TM_Rx_Gates_o	<= 1;
		TM_Tx_Sp_En_o	<= 1;
		TM_Rx_Sp_En_o	<= 1;
		TM_Ctrl_Vd_o	<= 0;
	end
	
	//else if(!I6_Excess_Duty_o)	// commented because now the flag should be applicable only when trigger is used in modes 
	//begin
	else if(!I4_Excess_Temp_i)								// Pulse width maximum on time of 2ms and 10% duty
		begin
			case(I2_Mode_Sel_i)														// [Rx path : Tx path]
			// Tx -> OFF, Rx -> OFF													// Default
				2'b00	:	begin
								TM_Tr_Switch_o	<= 0;
								TM_Tx_Spdt_o	<= 0;	
								TM_Rx_Spdt_o	<= 1;
								TM_Prot_Sw_o    <= 1;
								TM_Etx_o        <= 0;
								TM_Rx_Gates_o	<= 1;
								TM_Tx_Sp_En_o	<= 1;
								TM_Rx_Sp_En_o	<= 1;
								TM_Ctrl_Vd_o	<= 0;
							end
							
			// Tx -> ON, Rx -> OFF	
				2'b01	:	begin
								if(!I6_Excess_Duty_o)
								begin 
									TM_Tr_Switch_o	<= I4_PRF_glich_free | pulse;
									TM_Etx_o        <= I4_PRF_glich_free;
									TM_Tx_Spdt_o	<= I4_PRF_glich_free;
									TM_Ctrl_Vd_o	<= I4_PRF_glich_free;
									TM_Rx_Spdt_o	<= 1;
									TM_Prot_Sw_o    <= 1;
									TM_Rx_Gates_o	<= 1;
									TM_Tx_Sp_En_o	<= 0;
									TM_Rx_Sp_En_o	<= 1;
								end 
								else
								begin
									TM_Tr_Switch_o	<= 0;
									TM_Tx_Spdt_o	<= 0;	
									TM_Rx_Spdt_o	<= 1;
									TM_Prot_Sw_o    <= 1;
									TM_Etx_o        <= 0;
									TM_Rx_Gates_o	<= 1;
									TM_Tx_Sp_En_o	<= 1;
									TM_Rx_Sp_En_o	<= 1;
									TM_Ctrl_Vd_o	<= 0;	
								end

							end
				
			// Tx -> OFF, Rx -> ON				
				2'b10	:	begin
								TM_Tr_Switch_o	<= 0;
								TM_Tx_Spdt_o	<= 0;
								TM_Rx_Spdt_o	<= 0;
								TM_Prot_Sw_o    <= 0;
								TM_Etx_o        <= 0;
								TM_Rx_Gates_o	<= 0;
								TM_Tx_Sp_En_o	<= 1;
								TM_Rx_Sp_En_o	<= 0;
								TM_Ctrl_Vd_o	<= 0;
							end
							
			// Tx -> ON, Rx -> ON
				2'b11	:	begin
								if(!I6_Excess_Duty_o)
								begin
									TM_Tx_Sp_En_o	<= 0;
									TM_Rx_Sp_En_o	<= 0;
									TM_Tr_Switch_o	<= I4_PRF_glich_free | pulse;
									TM_Etx_o        <= I4_PRF_glich_free;
									TM_Tx_Spdt_o	<= I4_PRF_glich_free;
									TM_Prot_Sw_o    <= I4_PRF_glich_free;
									TM_Ctrl_Vd_o	<= I4_PRF_glich_free;
									TM_Rx_Spdt_o	<= I4_PRF_glich_free | pulse;
									TM_Rx_Gates_o	<= I4_PRF_glich_free | pulse;
								end 
								else
								begin
									TM_Tr_Switch_o	<= 0;
									TM_Tx_Spdt_o	<= 0;	
									TM_Rx_Spdt_o	<= 1;
									TM_Prot_Sw_o    <= 1;
									TM_Etx_o        <= 0;
									TM_Rx_Gates_o	<= 1;
									TM_Tx_Sp_En_o	<= 1;
									TM_Rx_Sp_En_o	<= 1;
									TM_Ctrl_Vd_o	<= 0;
								end 
							end
							
			// Tx -> OFF, Rx -> OFF						
				default	:	begin												
								TM_Tr_Switch_o	<= 0;
								TM_Tx_Spdt_o	<= 0;	
								TM_Rx_Spdt_o	<= 1;
								TM_Prot_Sw_o    <= 1;
								TM_Etx_o        <= 0;
								TM_Rx_Gates_o	<= 1;
								TM_Tx_Sp_En_o	<= 1;
								TM_Rx_Sp_En_o	<= 1;
								TM_Ctrl_Vd_o	<= 0;
							end
			endcase
		end
		
	else																		//Default CONDITION		--// Excess duty on PRF, auto shutdown
	begin																		// Tx -> OFF, Rx -> OFF		
		TM_Tr_Switch_o	<= 0;
		TM_Tx_Spdt_o	<= 0;	
		TM_Rx_Spdt_o	<= 1;
		TM_Prot_Sw_o    <= 1;
		TM_Etx_o        <= 0;
		TM_Rx_Gates_o	<= 1;
		TM_Tx_Sp_En_o	<= 1;
		TM_Rx_Sp_En_o	<= 1;
		TM_Ctrl_Vd_o	<= 0;
	end	
end	


			       
endmodule
