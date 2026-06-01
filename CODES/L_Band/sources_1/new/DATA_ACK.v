`timescale 1ns / 1ps

module 	DATA_ACK	(
					// Inputs
					GLBL_Clk_i,
					GLBL_Reset_b_i,
					TM_Mon_P50V_i,					
					I2_Intrpt_Nack_i,
					I2_Intrpt_Rdbk_i,
					I2_Temp_Range_i,
					I2_Freq_Range_i,
					I2_St_Tx_Ph_i,
					I2_St_Tx_At_i,
					I2_St_Rx_Ph_i,
					I2_St_Rx_At_i,
					I2_Rx_Tx_path_i,
					I2_Flash_AtPh_i,
					I2_Flash_TxRx_i,
					I3_Intrpt_Status_i,
					I3_Mon_Pa_i,
					I3_PA_pwr_i,	
					I3_Mon_Prt_i,	
					I3_Excess_Duty_i,
					I3_Fifo_Full_i,
					I3_Fifo_Empty_i,
					I3_Fifo_Valid_i,
					I3_Fifo_Dout_i,
					I4_Temp_i,
					I7_Txrdy_i,
					I1_Clk_sel_i,
					I3_version_Status,
					I3_Fl_Cf1_o,
					I8_Flash_Suc_i,					
					// Outputs
					I3_Fifo_Rd_o,
					I3_Fifo_Rst_o,
					I7_Prl_data_o,
					I7_Wr_en_o,
					I4_Adc_Trig_o
					);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input				GLBL_Clk_i;
input          GLBL_Reset_b_i;
input				TM_Mon_P50V_i;
input				I1_Clk_sel_i;
input		[1:0]	I2_Rx_Tx_path_i;
input          I2_Intrpt_Nack_i;
input          I2_Intrpt_Rdbk_i;
input		[2:0]	I2_Temp_Range_i;
input		[3:0]	I2_Freq_Range_i;
input				I2_Flash_AtPh_i;
input          I2_Flash_TxRx_i;
input		[5:0]	I2_St_Tx_Ph_i;
input		[5:0]	I2_St_Tx_At_i;
input		[5:0]	I2_St_Rx_Ph_i;
input		[5:0]	I2_St_Rx_At_i;
input          I3_Intrpt_Status_i;
input          I3_Mon_Pa_i;	
input    [7:0] I3_PA_pwr_i;
input          I3_Mon_Prt_i;	
input          I3_Excess_Duty_i;
input          I3_Fifo_Full_i;
input          I3_Fifo_Empty_i;
input          I3_Fifo_Valid_i;
input   [15:0] I3_Fifo_Dout_i;
input		[7:0]	I4_Temp_i;
input          I7_Txrdy_i;
input 		   I3_version_Status;
input				I3_Fl_Cf1_o;
input				I8_Flash_Suc_i;
//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output	reg			I3_Fifo_Rd_o;
output   reg         I3_Fifo_Rst_o;
output	reg	[7:0] I7_Prl_data_o;
output   reg         I7_Wr_en_o;
output	reg			I4_Adc_Trig_o;

//--------------------------------------------------------------------------------				
// SIGNALS
//--------------------------------------------------------------------------------				
reg					Trig_Auto_Status;											// Automatic status reply trigger(5 sec interval)
reg					Trig_At_Ph;													// Triiger to indicate At/Ph state being transmitted to UART
reg			[2:0]	St_Resp;
reg			[4:0]	St_Flsh;	
reg			[4:0]	St_Byte;	
reg					St_Intrpt;											
reg			[27:0]Cnt_Timer;													// 5sec counter
reg			[1:0]	Txrdy;
reg			[7:0]	Checksum;
reg					Busy;										// Transmission in progress
reg			[6:0] Buff_At;								// Temporary buffer to store Attenuation state read from flash
reg			[6:0]	Buff_Ph;									// Temporary buffer to store Phase state read from flash
reg					Nack_Pending;  
reg               Rdbk_Pending; 
reg               Status_Pending;
reg					Irq_Done;
reg			[1:0]	Intrpt;

//--------------------------------------------------------------------------------				
// PARAMETERS
//--------------------------------------------------------------------------------				



//--------------------------------------------------------------------------------				
// 5 sec Status Trigger generator
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
		Trig_Auto_Status <= 0;
		Cnt_Timer        <= 0;
		I4_Adc_Trig_o   <= 0;
	end

	else if(Busy)																// Transmission in progress.. halt the timer
	begin
		Cnt_Timer        <= 0;
		Trig_Auto_Status <= 0;
		I4_Adc_Trig_o   <= 0;
	end

	else if(Cnt_Timer < 250000000)	//250000000											// 5sec counter (250000000)
	begin
		Cnt_Timer		 <= Cnt_Timer + 1'b1;
		Trig_Auto_Status <= 0;
		I4_Adc_Trig_o   <= 0;
	end
	
	else
	begin
		Trig_Auto_Status <= 0;	//1												// Trigger for automatic status response generation 
		I4_Adc_Trig_o   <= 1;
		Cnt_Timer        <= 0;													// Reset timer 
	end
end

//--------------------------------------------------------------------------------				
// INTERRUPT SERVICING
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
		Nack_Pending   <= 0;
		Rdbk_Pending   <= 0;
		Status_Pending <= 0;
		St_Intrpt      <= 0;
		Intrpt         <= 0;
	end
	
	else 
	begin
		case(St_Intrpt)
		
			0	:	if(Busy)
					begin
						case(1'b1)	
						
							I2_Intrpt_Nack_i	:	begin
														St_Intrpt <= 1;
														Intrpt    <= 2'b01;
													end
							
							I2_Intrpt_Rdbk_i	:	begin
														St_Intrpt <= 1;
														Intrpt    <= 2'b10;
													end
													
							I3_Intrpt_Status_i	:	begin
														St_Intrpt <= 1;
														Intrpt    <= 2'b11;
													end
													
							default				:	begin
														St_Intrpt <= 0;
														Intrpt    <= 2'b00;
													end
							
						endcase
					end
					
					else
					begin
						St_Intrpt <= 0;
						Intrpt    <= 2'b00;
					end
					
			1	:	if(Txrdy[0] && !Txrdy[1])
					begin
						St_Intrpt <= 1;
						
						case(Intrpt)
							
							2'b00	:	begin
											Nack_Pending   <= 0;
											Status_Pending <= 0;
											Rdbk_Pending   <= 0;
										end
							
							2'b01	:	Nack_Pending   <= 1;
							
							2'b10	:	Rdbk_Pending   <= 1;
							
							2'b11	:	Status_Pending <= 1;
							
							default	:	begin
											Nack_Pending   <= 0;
											Status_Pending <= 0;
											Rdbk_Pending   <= 0;
										end
						endcase
					end
					
					else if(Irq_Done)
					begin
						Nack_Pending   <= 0;
						Status_Pending <= 0;
						Rdbk_Pending   <= 0;
						St_Intrpt      <= 0;
					end
					
					else
					begin
						Nack_Pending   <= Nack_Pending;
						Status_Pending <= Status_Pending;
						Rdbk_Pending   <= Rdbk_Pending;
						St_Intrpt      <= 1;
					end
					
			default	:	begin
							Nack_Pending   <= Nack_Pending;
							Status_Pending <= Status_Pending;
							Rdbk_Pending   <= Rdbk_Pending;
							St_Intrpt      <= 0;
						end
		endcase
	end
end

//--------------------------------------------------------------------------------				
// STATE MACHINE
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
		St_Resp       <= 0;
		St_Flsh       <= 0;
		St_Byte       <= 0;
		I7_Wr_en_o    <= 0;
		I7_Prl_data_o <= 8'b0;
		Checksum      <= 0;
		I7_Prl_data_o <= 0;
		Trig_At_Ph    <= 0;
		I3_Fifo_Rd_o  <= 0;
		I3_Fifo_Rst_o <= 0;
		Txrdy         <= 2'b00;
		Busy		  <= 0;	
		Buff_At		  <= 0;
		Buff_Ph		  <= 0;
		Irq_Done      <= 0;
	end
	
	else
	begin
		Txrdy[0]      <= I7_Txrdy_i;
		Txrdy[1]      <= Txrdy[0];
		I3_Fifo_Rst_o <= 0;		
		Irq_Done      <= 0;		
		
		case(St_Resp)
//------------------------------
// IDLE STATE
//------------------------------
			0	:	begin
						I3_Fifo_Rst_o <= 0;
				
					if(I2_Intrpt_Nack_i | Nack_Pending)							// Error report frame trigger
						begin
							St_Resp       <= 1;
							St_Byte       <= 0;
							Busy          <= 1;
							I7_Wr_en_o 	  <= 0;
							Irq_Done      <= 1;
						end
						
						else if(I2_Intrpt_Rdbk_i | Rdbk_Pending)					// Attenuation/Phase readback frame trigger
						begin
							Busy       <= 1;
							St_Resp    <= 2;
							St_Byte    <= 0;
							I7_Wr_en_o <= 0;
							Irq_Done   <= 1;
						end
					
						else if(!I3_Fifo_Empty_i && I3_Fifo_Full_i)										// Fifo contents readback frame trigger
						begin
							Busy       <= 1;
							St_Resp    <= 3;
							St_Byte    <= 0;
							I7_Wr_en_o <= 0;
						end
						else 	if(I3_Intrpt_Status_i | Trig_Auto_Status | Status_Pending)	
						begin
							Busy       <= 1;
							St_Resp    <= 4;
							St_Byte    <= 0;
							I7_Wr_en_o <= 0;
							Irq_Done   <= 1;
						end
						else if( I3_version_Status)
						begin
							Busy       <= 1;
							St_Resp    <= 5;
							St_Byte    <= 0;
							I7_Wr_en_o <= 0;
							Irq_Done   <= 1;
						end
						else														// Wait for trigger
						begin
							Checksum   <= 0;
							Busy       <= 0;
							St_Resp    <= 0;
							St_Byte    <= 0;
							I7_Wr_en_o <= 0;
							Irq_Done   <= 0;
						end
					end															// Status response frame trigger
						
			
//------------------------------
// ERROR REPORT STATE
//------------------------------
			1	:	begin								
						
						case(St_Byte)
			
							0	:	
									if (I7_Txrdy_i && !I7_Wr_en_o)
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h02;
										St_Byte       <= 1;
										St_Resp       <= 1;
									end
									
							1	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h02;
//										St_Byte       <= 0;
										St_Resp       <= 0;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 1;
										St_Resp       <= 1;
									end
									
							default	:	begin
											I7_Wr_en_o    <= 0;
											I7_Prl_data_o <= I7_Prl_data_o;
											St_Byte       <= 0;
											St_Resp       <= 0;
										end
										
						endcase
					end	
			
//------------------------------
// AT/PH READBACK STATE
//------------------------------
			2	:	begin										
						
						case(St_Byte)
			
							0	:	if (I7_Txrdy_i && !I7_Wr_en_o)
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h03;
										Checksum      <= 8'h03;
										St_Byte       <= 1;
										St_Resp       <= 2;
									end
									
							1	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {1'b0, I2_Temp_Range_i, I2_Freq_Range_i};
										Checksum      <= Checksum ^ {1'b0, I2_Temp_Range_i, I2_Freq_Range_i};
										St_Byte       <= 2;
										St_Resp       <= 2;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 1;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							2	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {1'b0,I2_St_Tx_Ph_i[5:0]};
										Checksum      <= Checksum ^ {1'b0, I2_St_Tx_Ph_i[5:0]};
										St_Byte       <= 3;
										St_Resp       <= 2;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 2;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							3	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {1'b0,1'b0, I2_St_Tx_At_i[5:0]};
										Checksum      <= Checksum ^ {1'b0,1'b0, I2_St_Tx_At_i[5:0]}; // Checksum ^ {1'b0,1'b0,~ I2_St_Tx_At_i[5:0]}; Checksum caluclation bug
										St_Byte       <= 4;
										St_Resp       <= 2;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 3;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							4	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {1'b0, I2_St_Rx_Ph_i};
										Checksum      <= Checksum ^ {1'b0, I2_St_Rx_Ph_i};
										St_Byte       <= 5;
										St_Resp       <= 2;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 4;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							5	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {1'b0,1'b0, I2_St_Rx_At_i[5:0]};
										Checksum      <= Checksum ^ {1'b0,1'b0, I2_St_Rx_At_i[5:0]};  //Checksum ^ {1'b0,1'b0, ~I2_St_Rx_At_i[5:0]}; Checksum caluclation bug
										St_Byte       <= 6;
										St_Resp       <= 2;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 5;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							6	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= Checksum;
										Checksum      <= 0;
										St_Byte       <= 0;
										St_Resp       <= 0;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 6;
										St_Resp       <= 2;
										Checksum      <= Checksum;
									end
									
							default	:	begin
											I7_Wr_en_o    <= 0;
											I7_Prl_data_o <= I7_Prl_data_o;
											St_Byte       <= 0;
											St_Resp       <= 0;
											Checksum      <= Checksum;
											I3_Fifo_Rst_o <= 0;					
										end
										
						endcase
					end
			
//------------------------------
// FLASH READBACK STATE
//------------------------------
			3	:	begin
						
						
						case(St_Flsh)
						
							0	:	if (I7_Txrdy_i && !I7_Wr_en_o)
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h04;
										Checksum      <= 8'h04;
										St_Resp       <= 3;
										St_Flsh       <= 1;
									end
									
							1	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {2'b0,I3_Fl_Cf1_o, I2_Flash_TxRx_i, I2_Flash_AtPh_i, I2_Temp_Range_i};
										Checksum      <= Checksum ^ {2'b0,I3_Fl_Cf1_o, I2_Flash_TxRx_i, I2_Flash_AtPh_i, I2_Temp_Range_i};
										I3_Fifo_Rd_o  <= 1;						// Fifo read interrupt
										St_Resp       <= 3;
										St_Flsh       <= 2;						// Fifo read state
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Resp       <= 3;
										St_Flsh       <= 1;
										Checksum      <= Checksum;
									end
		//------------------------------
		// FIFO READ STATE
		//------------------------------							
							2	:	begin
										I3_Fifo_Rst_o <= 0;		
										I3_Fifo_Rd_o  <= 0;
										
										if(I3_Fifo_Valid_i)
										begin
											Buff_Ph <= I3_Fifo_Dout_i[6:0];		// Phase state buffer
											Buff_At <= I3_Fifo_Dout_i[14:8];    // Attenuation state buffer
											St_Flsh <= 3;						// 
											St_Resp <= 3;
										end
										
										else
										begin
											Buff_Ph <= Buff_Ph;
										    Buff_At <= Buff_At;
											St_Resp <= 3;
											St_Flsh <= 2;	
										end
									end 
							
							3	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										St_Resp       <= 3;
										
										if(!Trig_At_Ph)							// Attenuation read
										begin
											I7_Prl_data_o <= {1'b0, Buff_At};
											Checksum      <= Checksum ^ {1'b0, Buff_At};
											Trig_At_Ph    <= ~Trig_At_Ph;
											St_Flsh       <= 3;
											I3_Fifo_Rd_o  <= 0;
										end
										
										else									// Phase read
										begin
											I7_Prl_data_o <= {1'b0, Buff_Ph};
											Checksum      <= Checksum ^ {1'b0, Buff_Ph};
											Trig_At_Ph    <= ~Trig_At_Ph;
											
											if(I3_Fifo_Empty_i)
											begin
												I3_Fifo_Rd_o <= 0;
												St_Flsh      <= 4;
											end
											
											else
											begin
												St_Flsh       <= 2;
												I3_Fifo_Rd_o  <= 1;						// Fifo read interrupt
											end
										end
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Resp       <= 3;
										Checksum      <= Checksum;
										I3_Fifo_Rd_o  <= 0;
										St_Flsh       <= 3;
									end
									
							4	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= Checksum;
										Checksum      <= 0;
										St_Resp       <= 0;
										St_Flsh       <= 0;
										I3_Fifo_Rst_o <= 1;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I3_Fifo_Rst_o <= 0;
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Resp       <= 3;
										St_Flsh       <= 4;
										Checksum      <= Checksum;
									end
									
							default	:	begin
											I7_Wr_en_o    <= 0;
											I7_Prl_data_o <= I7_Prl_data_o;
											St_Resp       <= 0;
											St_Flsh       <= 0;
											Checksum      <= Checksum;
											Trig_At_Ph    <= 0;
											Buff_Ph       <= 0;
											Buff_At       <= 0;
											I3_Fifo_Rst_o <= 0;					
										end
						endcase
					end
		
//------------------------------
// STATUS RESPONSE FRAME
//------------------------------
			4	:	begin
						case(St_Byte)
						
							0	:	if (I7_Txrdy_i && !I7_Wr_en_o)
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h01;
										Checksum      <= 8'h01;
										St_Byte       <= 1;
										St_Resp       <= 4;
									end
									
									else
									begin
										I7_Wr_en_o 	  <= 0;						
										I7_Prl_data_o <= 0;
										St_Byte       <= 0;
										St_Resp       <= 4;
									end
									
							1	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= {I8_Flash_Suc_i, I1_Clk_sel_i, I3_Excess_Duty_i, I2_Rx_Tx_path_i, I3_Mon_Prt_i, I3_Mon_Pa_i, TM_Mon_P50V_i};
										Checksum      <= Checksum ^ {I8_Flash_Suc_i, I1_Clk_sel_i, I3_Excess_Duty_i, I2_Rx_Tx_path_i, I3_Mon_Prt_i, I3_Mon_Pa_i, TM_Mon_P50V_i}; // Checksum ^ {1'b0, I1_Clk_sel_i, I3_Excess_Duty_i, I2_Rx_Tx_path_i, I3_Mon_Prt_i, I3_Mon_Pa_i, TM_Mon_P50V_i}; Checksum caluclation bug
										St_Byte       <= 2;
										St_Resp       <= 4;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 1;
										St_Resp       <= 4;
										Checksum      <= Checksum;
									end
									
							2	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= I4_Temp_i;
										Checksum      <= Checksum ^ I4_Temp_i;
										St_Byte       <= 3;
										St_Resp       <= 4;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 2;
										St_Resp       <= 4;
										Checksum      <= Checksum;
									end
							3	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
								begin
									I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
									I7_Prl_data_o <= I3_PA_pwr_i;
									Checksum      <= Checksum ^ I3_PA_pwr_i;
									St_Byte       <= 4;
									St_Resp       <= 4;
								end
								
								else										// Wait until Tx uart is ready
								begin
									I7_Wr_en_o    <= 0;
									I7_Prl_data_o <= I7_Prl_data_o;
									St_Byte       <= 3;
									St_Resp       <= 4;
									Checksum      <= Checksum;
								end		
							4	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= Checksum;
										Checksum      <= 0;
//										St_Byte       <= 0;
										St_Resp       <= 0;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 4;
										St_Resp       <= 4;
										Checksum      <= Checksum;
									end
									
							default	:	begin
											I7_Wr_en_o    <= 0;
											I7_Prl_data_o <= I7_Prl_data_o;
											St_Byte       <= 0;
											St_Resp       <= 0;
											Checksum      <= Checksum;
										end
							endcase                  
					end
//-------------------------------------------------------
//-----------Version Information-------------------------
//-------------------------------------------------------	

	5	:	begin													
						
						case(St_Byte)
						
							0	:	if (I7_Txrdy_i && !I7_Wr_en_o)
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h0B;					//command ID
										Checksum      <= 8'h0B;
										St_Byte       <= 1;
										St_Resp       <= 5;
									end
									
									else
									begin
										I7_Wr_en_o 	  <= 0;						
										I7_Prl_data_o <= 0;
										St_Byte       <= 0;
										St_Resp       <= 5;
									end
									
							1	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h51;					//Major Software version
										Checksum      <= Checksum ^ 8'h51;
										St_Byte       <= 2;
										St_Resp       <= 5;
									end
									
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;			
										St_Byte       <= 1;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end
									
							2	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h01;					//Minor Software Version
										Checksum      <= Checksum ^ 8'h01;
										St_Byte       <= 3;
										St_Resp       <= 5;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 2;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end
									
							3	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h05;					//Patch Number			
										Checksum      <= Checksum ^ 8'h05 ;
										St_Byte       <= 4;
										St_Resp       <= 5;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 3;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end
							4	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h44;					//week of release
										Checksum      <= Checksum ^  8'h44;
										St_Byte       <= 5;
										St_Resp       <= 5;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 4;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end		
									
							5	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= 8'h19;					//year of release
										Checksum      <= Checksum ^  8'h19;
										St_Byte       <= 6;
										St_Resp       <= 5;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 5;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end	
									
							6	:	if(Txrdy[0] && !Txrdy[1])					// Tx uart ready for new data
									begin
										I7_Wr_en_o 	  <= 1;						// Write enable for Tx uart
										I7_Prl_data_o <= Checksum;				//checksum	
										St_Resp       <= 0;
									end
									
									else										// Wait until Tx uart is ready
									begin
										I7_Wr_en_o    <= 0;
										I7_Prl_data_o <= I7_Prl_data_o;
										St_Byte       <= 6;
										St_Resp       <= 5;
										Checksum      <= Checksum;
									end	
							default	:	begin
											I7_Wr_en_o    <= 0;
											I7_Prl_data_o <= I7_Prl_data_o;
											St_Byte       <= 0;
											St_Resp       <= 0;
											Checksum      <= Checksum;
										end
							endcase                  
					end	
			default	:	begin
							I7_Wr_en_o    <= 0;
							I7_Prl_data_o <= I7_Prl_data_o;
							St_Byte       <= 0;
							St_Resp       <= 0;
							Checksum      <= Checksum;
						end
		endcase
	end														
end
endmodule
