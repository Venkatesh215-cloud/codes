`timescale 1ns / 1ps                                              

module 	DATA_BUFF 		(
						// Inputs 
						GLBL_Clk_i,		
						UART_Clk_i,		
						ADC_Clk_i,		
						GLBL_Reset_b_i,	
						TM_Sdi_i,		
						TM_Sclk_i,		
						TM_Sob_i,
						TRP_i,
						Attn_Readcal,						
						// Outputs 
						I1_Intrpt_Rst_o,
						I3_Trig_Mode_o,
						I3_Trig_Load_o,
						I3_Trig_Flash_o,
						I3_Trig_Status_o,
						I3_Tx_Rx_Path_o,
						I3_Temp_Rng_o,
						I3_Freq_Rng_o,
						I3_Fl_attn,
						I3_Fl_PA,
						I3_Fl_Cf1_o,
						I3_Fl_Op_o,
						I3_Fl_At_Ph_o,	
						I3_Fl_Tx_Rx_o,	
						I3_Fl_AtPh_St_o,
						I3_Fl_offset_add,
						I3_Fl_attn_Tx,
						I3_Fl_attn_Rx,
						I3_Fl_Cf_Attn_o,
						I3_Fl_Cf_Ph_o,							
						I3_Cmd_Tx_Ph_o,	
						I3_Cmd_Tx_At_o,	
						I3_Cmd_Rx_Ph_o,	
						I3_Cmd_Rx_At_o,	
						I3_Cmd_Id_o,	
						I6_Intrpt_Nack_o,	
						I6_Intrpt_Rdbk_o,
						I8_Busy_o,
						I8_Chksum_Err_o,
						I8_Invalid_Data_o,
						I6_version_Status,
						fifty_volt_bias_enable,
						out_of_limits_detect,
			            ADC_SPI_SCLK,
			            ADC_SPI_MISO,
			            ADC_SPI_CS,
			            ADC_SPI_MOSI,
			            SDO_ADC_Test,
                        // INPUTS 
                        A2D1_DQ_i,					
                        // OUTPUTS 
                        A2D1_Clk_o,
                        A2D1_CS_b_o,
                        A2D1_SEL_o,
                        // INPUTS 
                        A2D2_DQ_i,					
                        // OUTPUTS 
                        A2D2_Clk_o,
                        A2D2_CS_b_o,
                        A2D2_SEL_o,
                        SDO_Parallel_ADC_Test,
                        out_of_limits_detect_output                       		            						
						);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input					GLBL_Clk_i;																// Global clock for all internal logic
input					UART_Clk_i;																// UART Clock
input					ADC_Clk_i;																// ADC Clock
input					GLBL_Reset_b_i;															// Global reset
input					TM_Sdi_i;																// Serial data input (10 Mbps)
input					TM_Sclk_i;																// Serial clock input (10 MHz)
input					TM_Sob_i;																// Strobe input
input					TRP_i;																
input					[47:0]	Attn_Readcal;
input                   out_of_limits_detect;		
reg                     out_of_limits_detect_temp;		
wire                    out_of_limits_detect_parallel1;		
wire                    out_of_limits_detect_parallel2;		
//--------------------------------------------------------------------------------				
// OUTPUTS REGISTERED
//--------------------------------------------------------------------------------				
output	reg		 		I1_Intrpt_Rst_o;
output	reg		 		I3_Trig_Mode_o;
output	reg				I3_Trig_Status_o;
output   reg			 	I3_Trig_Flash_o;
output	reg				I3_Trig_Load_o;
output	reg		[1:0]	I3_Tx_Rx_Path_o;
reg		[1:0]	I3_Tx_Rx_Path_sig;
output	reg		[3:0]	I3_Freq_Rng_o;
output	reg		[2:0]	I3_Temp_Rng_o;
output	reg		[3:0]	I3_Cmd_Id_o;
output	reg		[2:0]	I3_Fl_Op_o;
output	reg		[7:0]	I3_Fl_Cf_Attn_o;
output	reg		[7:0]	I3_Fl_Cf_Ph_o;
output	reg				I3_Fl_At_Ph_o;
output	reg			   I3_Fl_Tx_Rx_o;
output	reg		[5:0]	I3_Fl_AtPh_St_o;
output	reg		[6:0] I3_Cmd_Tx_Ph_o;
output	reg		[6:0] I3_Cmd_Tx_At_o;
output	reg		[6:0] I3_Cmd_Rx_Ph_o;
output	reg		[6:0] I3_Cmd_Rx_At_o;
output	reg				I3_Fl_Cf1_o;
output	reg		      I6_Intrpt_Nack_o;
output	reg				I6_Intrpt_Rdbk_o;
output						I8_Busy_o;
output	reg				I8_Chksum_Err_o;
output	reg				I8_Invalid_Data_o;
output	reg				I6_version_Status;
output	reg				I3_Fl_PA;
output	reg				fifty_volt_bias_enable;


output	reg				I3_Fl_attn;
output	reg		[7:0]	I3_Fl_attn_Tx;
output	reg		[7:0]	I3_Fl_attn_Rx;
output	reg		[1:0]	I3_Fl_offset_add;

output					ADC_SPI_SCLK;
input					ADC_SPI_MISO;
output					ADC_SPI_CS;
output					ADC_SPI_MOSI;
output					SDO_ADC_Test;


input		[7:0]		A2D1_DQ_i;											    // Data Bus from ADC
input		[7:0]		A2D2_DQ_i;												// Data Bus from ADC

output				A2D1_Clk_o;												    // ADC clock
output            	A2D1_CS_b_o;												// ADC chip select
output            	A2D1_SEL_o;   												// ADC read

output				A2D2_Clk_o;												    // ADC clock
output            	A2D2_CS_b_o;												// ADC chip select
output            	A2D2_SEL_o;   												// ADC read

output            	SDO_Parallel_ADC_Test;   									
output            	out_of_limits_detect_output;   									


//--------------------------------------------------------------------------------				
// SIGNALS
//--------------------------------------------------------------------------------				
reg				[1:0]		dff_data;												// Double sync for serial data
reg				[1:0]		dff_clk;													// Double sync for serial clock
reg				[2:0]		dff_latch;												// Double sync for strobe
reg				[1:0]		dff_rdy;															
reg            [47:0]	shft_buff;
reg             [5:0]	cnt_shft;
reg             [3:0]	command;
reg                  	fr_rdy;
reg							I3_Trig_Mode;  
reg							I3_Trig_Status;
reg							I3_Trig_Flash;	
reg							I3_Trig_Load;	

reg 		[1:0] tx_rx_parameter;
reg 		SPI_Trigger;
reg			SPI_READ;
reg			SPI_WRITE;
reg 		[1:0] SPI_Trigger1;

reg			[99:0] SPI_data_tx;
wire		[99:0] SPI_data_rx;
reg			[7:0] SPI_NO_OF_BITS_TX;
reg			[7:0] SPI_NO_OF_BITS_RX;
reg			SPI_MSB_FIRST_LSB_FIRST_BAR_BIT;     
wire		SPI_BUSY;	
reg         SPI_BUSY_D;
reg         SPI_BUSY_D_D;

reg uart_trigger;
reg [95:0] data_tx;
reg [7:0] NO_OF_BYTES_TX;

wire ADC_Parallel_Trigger_detect;
reg ADC_Parallel_Trigger;
reg ADC_Parallel_Trigger1;
reg ADC_Parallel_Trigger_time;
wire uart_busy;
reg uart_busy_d;
reg uart_busy_d_d;
reg TRP_i_d;
reg TRP_i_d_d;
reg [1:0] continuous_read;
reg [1:0] continuous_read1;
reg  rx_parameter_read;
reg [7:0] ch_sel;
reg [7:0] temp_fail_count;

//--------------------------------------------------------------------------------				
// PARAMETERS
//--------------------------------------------------------------------------------				
parameter		[3:0]	cmd_00 = 0;												// Null Command
parameter		[3:0]	cmd_01 = 1;												// Reset Command
parameter		[3:0]	cmd_02 = 2;												// Mode Command
parameter		[3:0]	cmd_03 = 3;												// Attenuation & Phasr read back request
parameter		[3:0]	cmd_04 = 4;												// Flash Read Command Frame
parameter		[3:0]	cmd_05 = 5;												// Flash Write Command frame
parameter		[3:0]	cmd_06 = 6;												// Flash Chip Erase Command frame
parameter		[3:0]	cmd_07 = 7;												// Attenuation Command Frame
parameter		[3:0]	cmd_08 = 8;												// Phase Shifter Command frame
parameter		[3:0]	cmd_09 = 9;												// Phase & Attenuation command frame
parameter		[3:0]	cmd_10 = 10;											// Status Request Frame
											
parameter		[2:0]	sfIDexit = 3'b000; 									
parameter		[2:0]	mode   = 3'b001;
parameter		[2:0]	status = 3'b010;
parameter		[2:0]	phase  = 3'b011;
parameter		[2:0]	attn   = 3'b100;
parameter		[2:0]	temp   = 3'b101;
parameter		[2:0]	power  = 3'b110;
parameter		[2:0]	error  = 3'b111;

parameter       SPI_CS_ACTIVE_STATE = 1'b1;
parameter       CPOL = 1'b0;
parameter       CPHA = 1'b1;




//(* MARK_DEBUG = "TRUE" *) wire [47:0] shft_buff;
//(* MARK_DEBUG = "TRUE" *) reg fr_rdy;
//(* MARK_DEBUG = "TRUE" *) reg I6_Intrpt_Nack_o;
//(* MARK_DEBUG = "TRUE" *) reg I8_Chksum_Err_o;
//(* MARK_DEBUG = "TRUE" *) reg I3_Trig_Status;
//(* MARK_DEBUG = "TRUE" *) wire GLBL_Reset_b_i;
//(* MARK_DEBUG = "TRUE" *) reg [1:0] dff_clk;
//(* MARK_DEBUG = "TRUE" *) reg [1:0] dff_data;
//(* MARK_DEBUG = "TRUE" *) reg [2:0] dff_latch;


//--------------------------------------------------------------------------------				
// CONTINUOUS ASSIGNMENT
//--------------------------------------------------------------------------------				
assign I8_Busy_o = TM_Sob_i;

//--------------------------------------------------------------------------------				
// SYNCHRONIZER
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)																			// Synchronous Reset (active low)
	begin
		dff_data  			<= 0;
	   dff_clk	  			<= 0;
	   dff_latch 			<= 0;
		dff_rdy   			<= 0;
		I3_Trig_Mode_o   	<= 0;
		I3_Trig_Status_o 	<= 0;
		I3_Trig_Flash_o	<= 0;
		I3_Trig_Load_o	 	<= 0;
	end
	 
	else				// Double synchronization of clk, data & latch,for detecting rasing or falling edge.
	begin
													
		dff_clk[0]   <= TM_Sclk_i;
		dff_clk[1]   <= dff_clk[0];
		
		dff_data[0]  <= TM_Sdi_i;
		dff_data[1]  <= dff_data[0];
		
		dff_latch[0] <= TM_Sob_i;
		dff_latch[1] <= dff_latch[0];
		dff_latch[2] <= dff_latch[1];
		
		dff_rdy[0]   <= fr_rdy;
		dff_rdy[1]   <= dff_rdy[0];
		
		I3_Trig_Mode_o   	<= I3_Trig_Mode;
		I3_Trig_Status_o	<= I3_Trig_Status;
		I3_Trig_Flash_o	<= I3_Trig_Flash;
		I3_Trig_Load_o		<= I3_Trig_Load;
	end
end

//--------------------------------------------------------------------------------				
// BUFFERING THE SDI UPON THE FALLING EDGE OF SCLK
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)									// Synchronous Reset (active low)
	begin
		cnt_shft   		  	<= 0;
		shft_buff  		  	<= 0;
		I6_Intrpt_Nack_o  <= 0;
		command    		  	<= 0;
		fr_rdy     		  	<= 0;
		I8_Chksum_Err_o   <= 0;
		I8_Invalid_Data_o <= 0;
	end
	 
	else if(dff_latch[1])
	begin
		fr_rdy 			  <= 0;
		I6_Intrpt_Nack_o  <= 0;
		
		if(!dff_clk[0] && dff_clk[1])					// Falling edge of SCLK
		begin
		    cnt_shft            <= cnt_shft + 1'b1;
			shft_buff[cnt_shft] <= dff_data[1];		// Serial data (LSB first) shifted into shift register
		end
		
		else
		begin
			cnt_shft  <= cnt_shft;
			shft_buff <= shft_buff;
		end
	end
	
	else if(!dff_latch[1] && dff_latch[2])								//falling edge of sob indicates end of transmission 
	begin
		if(cnt_shft == 16 || cnt_shft == 24 || cnt_shft == 48)	//based on frame formats,detects 2byte(16 bits) command,3 bytes(24 bits),6 (48 bits)bytes 
		begin
				I8_Invalid_Data_o 	<= 0;
				cnt_shft 		  		<= 0;
				command   		  		<= shft_buff[3:0];
			
			case(shft_buff[3:0])
				//------------------------------------------------------------------------------------------------------------------------------------------		
				//if  calculated checksum and transmitted check sum are equal then command is processed by generating frame ready signal.
				//else error frame format is tramnitted,by enabling negative acnowledgement and check sum error.
				//------------------------------------------------------------------------------------------------------------------------------------------					
				//Null command
				//----------------------------------------------
				4'h0	:	begin
								fr_rdy     		 	<= 0;    
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;
							end
							
				//-------------------------------------------------------------------------------		
				//Reset Command,2 bytes of data is transmitted,checksum calculation byte2= byte1 
				//------------------------------------------------------------------------------
				4'h1	:	if(shft_buff[15:8] == shft_buff[7:0]) 
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;		
								I8_Chksum_Err_o  	<= 0;		
							end
							
							else
							begin
								fr_rdy     		 	<= 0;
								I6_Intrpt_Nack_o 	<= 1;	
								I8_Chksum_Err_o  	<= 1;							
							end
				//--------------------------------------------------------------------------------------------			
				//Mode Command,3 bytes of data is transmitted,checksum calculation byte3=byte2 XOR byte1,frame re
				//--------------------------------------------------------------------------------------------
				4'h2	:	if(shft_buff[23:16] ==( shft_buff[7:0]^ shft_buff[15:8]))
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 	<= 0;
								I6_Intrpt_Nack_o 	<= 1;
								I8_Chksum_Err_o  	<= 1;							
							end
				//-------------------------------------------------------------------------------------------------------------		
				//Phase & attenuation readback request Command,2 bytes of data is transmitted,checksum calculation byte2=byte1
				//--------------------------------------------------------------------------------------------------------------		
				4'h3	:	if(shft_buff[15:8] == shft_buff[7:0])
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;	
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 	<= 0;
								I6_Intrpt_Nack_o 	<= 1;	
								I8_Chksum_Err_o  	<= 1;							
							end
				//--------------------------------------------------------------------		
				//Flash Read Command Frame,checksum calculation byte3=byte2 XOR byte1
				//--------------------------------------------------------------------
				4'h4	:	if(shft_buff[23:16] == (shft_buff[7:0] ^ shft_buff[15:8]))
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 	<= 0;
								I6_Intrpt_Nack_o 	<= 1;
								I8_Chksum_Err_o  	<= 1;							
							end
				//--------------------------------------------------------------------------------------------------		
				//Flash Write Command Frame,checksum calculation byte6=byte5 XOR byte4 XOR byte3 XOR byte2 XOR byte1
				//---------------------------------------------------------------------------------------------------
				4'h5	:	if(shft_buff[47:40] == (shft_buff[7:0] ^ shft_buff[15:8] ^ shft_buff[23:16] ^ shft_buff[31:24] ^ shft_buff[39:32]))
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;
								I8_Chksum_Err_o  <= 1;							
							end
				
				//---------------------------------------------------------------------------		
				//Flash Chip Erase Command frame,checksum calculation byte3= byte2 XOR byte1
				//---------------------------------------------------------------------------
				4'h6	:	if(shft_buff[23:16] ==( shft_buff[7:0] ^ shft_buff[15:8]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;
								I8_Chksum_Err_o  <= 0;	
							end
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;
								I8_Chksum_Err_o  <= 1;							
							end
				//---------------------------------------------------------------------------		
				//Attenuation Command Frame,checksum calculation byte3= byte2 XOR byte1
				//---------------------------------------------------------------------------			
				4'h7	:	if(shft_buff[23:16] == (shft_buff[7:0] ^ shft_buff[15:8]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end
				//---------------------------------------------------------------------------		
				//Phase Shifter Command frame,checksum calculation byte3= byte2 XOR byte1
				//---------------------------------------------------------------------------					
				4'h8	:	if(shft_buff[23:16] == (shft_buff[7:0]^ shft_buff[15:8]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end
				//--------------------------------------------------------------------------------------------------		
				//Phase & Attenuation command frame,checksum calculation byte6=byte5 XOR byte4 XOR byte3 XOR byte2 XOR byte1
				//---------------------------------------------------------------------------------------------------			
				4'h9	:	if(shft_buff[47:40] ==( shft_buff[7:0] ^ shft_buff[15:8] ^ shft_buff[23:16] ^ shft_buff[31:24] ^ shft_buff[39:32]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;
								I8_Chksum_Err_o  <= 1;							
							end
				//---------------------------------------------------------------------------------------		
				//Status Request Frame,2 bytes of data is transmitted,checksum calculation byte2= byte1 
				//---------------------------------------------------------------------------------------			
				4'hA	:	if(shft_buff[15:8] == shft_buff[7:0])
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end
				//---------------------------------------------------------------------------------------		
				//Software Version Request Frame,2 bytes of data is transmitted,checksum calculation byte2= byte1 
				//---------------------------------------------------------------------------------------	
				4'hB	:	if(shft_buff[15:8] == shft_buff[7:0])
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end

				4'hC	:	if(shft_buff[23:16] == (shft_buff[7:0]^ shft_buff[15:8]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end							

				4'hD	:	if(shft_buff[23:16] == (shft_buff[7:0]^ shft_buff[15:8]))
							begin
								fr_rdy     		 <= 1;
								I6_Intrpt_Nack_o <= 0;	
								I8_Chksum_Err_o  <= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;	
								I8_Chksum_Err_o  <= 1;							
							end	

				4'hE	:	if(shft_buff[47:40] == (shft_buff[7:0] ^ shft_buff[15:8] ^ shft_buff[23:16] ^ shft_buff[31:24] ^ shft_buff[39:32]))
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;
								I8_Chksum_Err_o  <= 1;							
							end
				4'hF	:	if(shft_buff[47:40] == (shft_buff[7:0] ^ shft_buff[15:8] ^ shft_buff[23:16] ^ shft_buff[31:24] ^ shft_buff[39:32]))
							begin
								fr_rdy     		 	<= 1;
								I6_Intrpt_Nack_o 	<= 0;
								I8_Chksum_Err_o  	<= 0;							
							end
							
							else
							begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 1;
								I8_Chksum_Err_o  <= 1;							
							end				
				default	:	begin
								fr_rdy     		 <= 0;
								I6_Intrpt_Nack_o <= 0;	
							
							end
							
			endcase
		end
		
		else  //based on frame format,detects 2byte(16 bits) command,3 bytes(24 bits),6 (48 bits)bytes ,if excess bits are detected data is invalid
		begin
			cnt_shft   		  <= 0;
			fr_rdy     		  <= 0;
			I6_Intrpt_Nack_o  <= 0;
			I8_Invalid_Data_o <= 1;

		end
	end
	//on falling edge of frame ready,below variables are reseted.
	else if(!dff_rdy[0] && dff_rdy[1])
	begin
		shft_buff <= 0;
		I8_Invalid_Data_o <= 0;
	end
	
	else
	begin
		cnt_shft   		 <= 0;
		fr_rdy     		 <= 0;
		I6_Intrpt_Nack_o <= 0;
		I8_Invalid_Data_o <= 0;
	end
end

//--------------------------------------------------------------------------------				
// FRAME INTERPRETATION
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)															// Synchronous Reset (active low)
	begin
		I1_Intrpt_Rst_o  <= 0;
		I6_Intrpt_Rdbk_o <= 0;
		I3_Tx_Rx_Path_o  <= 2'b00;												// "00" -> default Rx off, Tx off
		I3_Tx_Rx_Path_sig<= 2'b00;												// "00" -> default Rx off, Tx off
        I3_Freq_Rng_o	 <= 4'b0101;											// "0101" -> default 1.35GHz
		I3_Temp_Rng_o    <= 3'b000;
		I3_Trig_Mode   <= 0;
		I3_Trig_Status <= 0;
		I3_Trig_Flash  <= 0;
		I3_Trig_Load	 <= 0;
		I3_Fl_Op_o		 <= 3'b000;
		I3_Fl_Cf_Attn_o  <= 0;
		I3_Fl_Cf_Ph_o    <= 0;
		I3_Fl_At_Ph_o    <= 0;
		I3_Fl_Tx_Rx_o    <= 0;
		I3_Fl_Cf1_o		 <= 0;
		I3_Fl_AtPh_St_o  <= 0;
		I3_Cmd_Tx_Ph_o   <= 0;
		I3_Cmd_Tx_At_o   <= 0;
		I3_Cmd_Rx_Ph_o   <= 0;
		I3_Cmd_Rx_At_o   <= 0;
		I3_Cmd_Id_o      <= 0;
		I3_Fl_attn	  		<= 0;
		I3_Fl_attn_Tx 		<= 0;
		I3_Fl_attn_Rx 		<= 0;
		I3_Fl_offset_add 	<= 0;		
		I6_version_Status<= 0;
		fifty_volt_bias_enable<=1'b1;
	    SPI_Trigger<=1'b0;
	    SPI_READ<=1'b0;
	    SPI_WRITE<=1'b0;
        SPI_data_tx<=100'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
        SPI_NO_OF_BITS_TX<= 8'b00000000;
        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT<= 1'b1;
		SPI_BUSY_D		<=	1'b0;	
		SPI_BUSY_D_D	<=	1'b0;			
		uart_busy_d   	<=	1'b0;			
		uart_busy_d_d   <=	1'b0;
		uart_trigger    <=  1'b0;
		ADC_Parallel_Trigger    <=  1'b0;
		SPI_NO_OF_BITS_RX<= 8'h00;       	    
		data_tx          <= 96'h000000000000;       	    
		NO_OF_BYTES_TX   <= 8'h00;
		TRP_i_d<=1'b0;       	    
		TRP_i_d_d<=1'b0;
		SPI_Trigger<=1'b0;
		SPI_Trigger1        <= 2'b00;       	    
		ADC_Parallel_Trigger1<= 1'b0;       	    
		ADC_Parallel_Trigger_time<= 1'b0;       	    
		tx_rx_parameter<=2'b10;       	    
		out_of_limits_detect_temp<=1'b0;       	    
		continuous_read<=2'b00;       	    
		continuous_read1<=2'b00;       	    
		rx_parameter_read<=1'b0;       	    
		ch_sel<=8'h00;       	    
		temp_fail_count<=8'h00;       	    
	end
	
	else if(dff_rdy[0] && !dff_rdy[1])
	begin
		if (command==4'hC)
		begin
			I3_Cmd_Id_o <= 4'h7;
		end
		else
		begin
			I3_Cmd_Id_o <= command;
		end
	
		case(command)
		
			4'h0 	:	begin
							I1_Intrpt_Rst_o  <= 0;								// null command		
							I6_Intrpt_Rdbk_o <= 0;
							I3_Trig_Flash  	 <= 0;
							I3_Trig_Load   	 <= 0;
							I3_Trig_Status 	 <= 0;
							I3_Trig_Mode	 <= 0;
							I6_version_Status<= 0;
						end
						
			4'h1 	:	begin
							I1_Intrpt_Rst_o <= 1;									// Reset interrupt 							
						end
						
			4'h2 	:	begin
			
			                if((out_of_limits_detect==1'b0)&&(out_of_limits_detect_parallel1==1'b0)&&(out_of_limits_detect_parallel2==1'b0)&&(out_of_limits_detect_temp==1'b0))
			                begin
							     I3_Tx_Rx_Path_o <= shft_buff[9:8];				// Tx RX path on/off - 0: off, 1: on
							     I3_Tx_Rx_Path_sig <= shft_buff[9:8];			// Tx RX path on/off - 0: off, 1: on
							end
							else
							begin
							     I3_Tx_Rx_Path_o[1] <= shft_buff[9];			
							     I3_Tx_Rx_Path_sig[1] <= shft_buff[9];
							     I3_Tx_Rx_Path_o[0] <= 1'b0;			
							     I3_Tx_Rx_Path_sig[0] <= 1'b0;						     												     										
							end
							
							I3_Freq_Rng_o	<= shft_buff[14:11];				// Operating frequency range
							I3_Trig_Mode    <= 1;
						end
						
			4'h3 	:	I6_Intrpt_Rdbk_o    <= 1;
						
			4'h4 	:	begin
							I3_Temp_Rng_o   <= shft_buff[10:8];					// Temperature range
							I3_Fl_attn	  	 <= shft_buff[15];
							I3_Fl_PA			 <= shft_buff[14];	
							I3_Fl_At_Ph_o   <= shft_buff[11];				// Attenuation(0)/phase(1)
							I3_Fl_Tx_Rx_o   <= shft_buff[12];				// Transmit(1)/Receive(0)			               
							I3_Fl_Cf1_o     <= shft_buff[13];
							I3_Fl_Op_o      <= 3'b010;								// Flash read operation
							I3_Trig_Flash   <= 1;									// Flash Trigger								 
						end
		
			4'h5 	:	begin
							I3_Fl_attn	  		<= shft_buff[15];
							I3_Fl_attn_Tx 		<= shft_buff[39:32];
							I3_Fl_attn_Rx 		<= shft_buff[31:24];
							I3_Fl_offset_add 	<= shft_buff[17:16];
							
							
							I3_Fl_PA			 <= shft_buff[14];	
							I3_Fl_Cf1_o     <= shft_buff[13];					// Correction factor 1
							I3_Temp_Rng_o   <= shft_buff[10:8];					// Temperature range
			                I3_Fl_At_Ph_o   <= shft_buff[11];					// Attenuation(0)/phase(1)
			                I3_Fl_Tx_Rx_o   <= shft_buff[12];					// Transmit(1)/Receive(0)							
							I3_Fl_AtPh_St_o <= shft_buff[21:16];
							I3_Fl_Cf_Attn_o <= shft_buff[39:32];				// MSB -> Sign bit
							I3_Fl_Cf_Ph_o   <= shft_buff[31:24];				// MSB -> Sign bit
							I3_Fl_Op_o      <= 3'b001;							   // Flash write operation
							I3_Trig_Flash   <= 1;									// Flash Trigger							
						end                          
						
			4'h6 	:	begin
							 if(shft_buff[15])
							 begin
								if(!shft_buff[14] && !shft_buff[13])
								begin											// Flash Block erase operation attenuation
									I3_Fl_attn	  	 <= 1'b1;
									I3_Fl_PA			 <= 1'b0;
									I3_Fl_Op_o      <= 3'b111;	
								end
							 end
							 else
							 begin
								 if(shft_buff[14] && shft_buff[13])
								 begin
									I3_Fl_attn	  	 <= 1'b0;
									I3_Fl_PA			 <= 1'b0;
									I3_Fl_Op_o    	 <= 3'b100;						// Flash chip erase operation
								 end
								 else if(shft_buff[14] && !shft_buff[13])	
								 begin													// Flash Block erase operation
									I3_Fl_attn	  	 <= 1'b0;
									I3_Fl_PA			 <= 1'b0;								 
									I3_Fl_Tx_Rx_o   <= shft_buff[8];				// Transmit(1)/Receive(0)								
									I3_Temp_Rng_o   <= shft_buff[11:9];			// Temperature range	
									I3_Fl_Cf1_o     <= shft_buff[12];							
									I3_Fl_Op_o      <= 3'b111;						// Flash Block erase operation 
								 end
								else if(!shft_buff[14] && shft_buff[13])		// Flash sector erase operation
								begin
									I3_Fl_attn	  	 <= 1'b0;
									I3_Fl_PA			 <= 1'b0;	
									I3_Fl_Tx_Rx_o   <= shft_buff[8];				// Transmit(1)/Receive(0)								
									I3_Temp_Rng_o   <= shft_buff[11:9];			// Temperature range	
									I3_Fl_Cf1_o     <= shft_buff[12];							
									I3_Fl_Op_o      <= 3'b110;						// Flash sector erase operation
								end	 
								 else if(!shft_buff[14] && !shft_buff[13])	
								 begin													// Flash Block erase operation PA
									I3_Fl_attn	  	 <= 1'b0;
									I3_Fl_PA			 <= 1'b1;
									I3_Fl_Op_o      <= 3'b111;								
								end
							end
							I3_Trig_Flash <= 1;								
						end
						
			4'h7 	:	begin
							I3_Cmd_Tx_At_o <= shft_buff[14:8];					// Attenuation only + half LSB
							I3_Cmd_Rx_At_o <= shft_buff[14:8];
							I3_Fl_Op_o     <= 3'b010;								// Flash read operation
							I3_Trig_Load   <= 1;
							
						end

			4'h8 	:	begin																// Phase only + half LSB
							I3_Cmd_Tx_Ph_o <= shft_buff[14:8];
							I3_Cmd_Rx_Ph_o <= shft_buff[14:8];
							I3_Fl_Op_o      <= 3'b010;								// Flash read operation
							I3_Trig_Load <= 1;
							
						end
						
			4'h9 	:	begin																// Attenuation & Phase command + half LSB
							I3_Cmd_Tx_Ph_o <= shft_buff[14:8];
							I3_Cmd_Tx_At_o <= shft_buff[30:24];
							I3_Cmd_Rx_Ph_o <= shft_buff[22:16];
							I3_Cmd_Rx_At_o <= shft_buff[38:32];
							I3_Fl_Op_o      <= 3'b010;								// Flash read operation
							I3_Trig_Load <= 1;
						end
						
			4'hA 	:	I3_Trig_Status <= 1;											// Status request
			
			4'hB 	:	I6_version_Status <= 1;										// software version request			

			4'hC 	:	begin
							case(shft_buff[9:8])
							2'b00	:	begin
								I3_Cmd_Rx_At_o <= 7'b0000000;			
								I3_Cmd_Tx_At_o <= 7'b0000000;		
								I3_Fl_Op_o     <= 3'b010;								// Flash read operation
								I3_Trig_Load   <= 1;
							end
							
							2'b01	:	begin
								I3_Cmd_Rx_At_o <= Attn_Readcal[6:0];			
								I3_Cmd_Tx_At_o <= Attn_Readcal[14:8];
								I3_Fl_Op_o     <= 3'b010;								// Flash read operation
								I3_Trig_Load   <= 1;
							end
							
							2'b10	:	begin
								I3_Cmd_Rx_At_o <= Attn_Readcal[22:16];			
								I3_Cmd_Tx_At_o <= Attn_Readcal[30:24];
								I3_Fl_Op_o     <= 3'b010;								// Flash read operation
								I3_Trig_Load   <= 1;								
							end							

							2'b11	:	begin
								I3_Cmd_Rx_At_o <= Attn_Readcal[38:32];			
								I3_Cmd_Tx_At_o <= Attn_Readcal[46:40];
								I3_Fl_Op_o     <= 3'b010;								// Flash read operation
								I3_Trig_Load   <= 1;							
							end
							default	:	begin
								I3_Fl_Op_o     <= 3'b000;								// Flash read operation
								I3_Trig_Load   <= 0;	
							end							
							
							endcase
							
							
						end	
						
			4'hD 	:	begin
			                if((out_of_limits_detect==1'b0)&&(out_of_limits_detect_parallel1==1'b0)&&(out_of_limits_detect_parallel2==1'b0)&&(out_of_limits_detect_temp==1'b0))
			                begin
							     fifty_volt_bias_enable	  		<= (shft_buff[8] ^ 1'b1);
							end
							else
							begin
							     fifty_volt_bias_enable	  		<= (1'b1);					     												     										
							end			
														
						end

			4'hE 	:	begin                                           
                                    if(shft_buff[23:16]==8'h30)
                                    begin
                                        SPI_Trigger 						    <= 1'b0;
                                        SPI_Trigger1     						<= 2'b11;
                                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                                        SPI_data_tx[7:0]         			    <= 8'b00001000;
                                        SPI_data_tx[15:8]        	            <= 8'b00010001;
                                        SPI_data_tx[23:16]       		        <= shft_buff[39:32];
                                        //ch_sel                                  <= shft_buff[39:32];
                                        if(shft_buff[39:32]==8'h05)  
                                        begin                                  
                                            rx_parameter_read       		        <= 1'b1;
                                        end
                                        else 
                                        begin
                                            rx_parameter_read       		        <= 1'b0;
                                        end
                                                                               
//                                        SPI_READ    						    <= 1'b0;
//                                        SPI_WRITE   						    <= 1'b1;
//                                        SPI_NO_OF_BITS_TX 				        <= 8'b00011000;                                          
                                    end                                    
													
						end  					   								
			4'hF 	:	begin       
                                        ADC_Parallel_Trigger1 					<= 1'b1;
													
						end 						
			default	:	begin
								I1_Intrpt_Rst_o  <= 0;
								I6_Intrpt_Rdbk_o <= 0;
								I3_Trig_Flash  <= 0;
								I3_Trig_Load   <= 0;
								I3_Trig_Status <= 0;
								I3_Trig_Mode	 <= 0;
								I6_version_Status <= 0;	
							end
		endcase
	end
	
	else
	
	begin
		I1_Intrpt_Rst_o  <= 0;
		I6_Intrpt_Rdbk_o <= 0;
		I3_Trig_Flash  <= 0;
		I3_Trig_Load   <= 0;
		I3_Trig_Status <= 0;
		I3_Trig_Mode	 <= 0;
		I6_version_Status <= 0;
		
		SPI_BUSY_D		<=	SPI_BUSY;	
		SPI_BUSY_D_D	<=	SPI_BUSY_D;			
		uart_busy_d   	<=	uart_busy;			
		uart_busy_d_d   <=	uart_busy_d;
	    TRP_i_d         <=  TRP_i;
	    TRP_i_d_d       <=  TRP_i_d;
	    
        if((out_of_limits_detect==1'b1)||(out_of_limits_detect_parallel1==1'b1)||(out_of_limits_detect_parallel2==1'b1)||(out_of_limits_detect_temp==1'b1))
        begin
             fifty_volt_bias_enable	  		<= (1'b1);
             I3_Tx_Rx_Path_o[0]             <= 1'b0;			
			 I3_Tx_Rx_Path_sig[0]           <= 1'b0;	
        end	    					


            if (SPI_Trigger1==2'b11)
            begin    

                if(TRP_i_d_d==1'b0 && TRP_i_d==1'b1)
                begin 
                    if(continuous_read1==2'b00 && rx_parameter_read==1'b0)
                    begin
                        SPI_Trigger<=1'b1;               
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;                                 
                        SPI_READ    						    <= 1'b0;
                        SPI_WRITE   						    <= 1'b1;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00011000;
                        continuous_read1                        <= 2'b10;                                 
                    end                
                    else if(continuous_read1==2'b10 && rx_parameter_read==1'b0)
                    begin
                        continuous_read1                        <= 2'b11;
                        continuous_read                         <= 2'b00;
                        SPI_Trigger                             <= 1'b1;
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                        SPI_data_tx[7:0]         			    <= 8'b00010000;
                        SPI_data_tx[15:8]        	            <= 8'b00010001;
                        SPI_data_tx[23:16]       		        <= 8'b00000000;                                     
                        SPI_READ    						    <= 1'b1;
                        SPI_WRITE   						    <= 1'b1;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00011000;                                       
                        SPI_NO_OF_BITS_RX 				        <= 8'b00011000;                  
                    end                           
                    else if(continuous_read1==2'b11 && rx_parameter_read==1'b0)
                    begin
                        continuous_read1                        <= 2'b01;
                        continuous_read                         <= 2'b00;
                        SPI_Trigger                             <= 1'b1;                        
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                        SPI_data_tx[7:0]         			    <= 8'b00000000;
                        SPI_data_tx[15:8]        	            <= 8'b00000000;
                        SPI_data_tx[23:16]       		        <= 8'b00000000;                                     
                        SPI_READ    						    <= 1'b1;
                        SPI_WRITE   						    <= 1'b0;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00000000;                                       
                        SPI_NO_OF_BITS_RX 				        <= 8'b00010000;                        
                    end
                end    
                else if(TRP_i_d_d==1'b1 && TRP_i_d==1'b0)
                begin
                    if(continuous_read1==2'b00 && rx_parameter_read==1'b1)
                    begin
                        SPI_Trigger<=1'b1;               
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;                                 
                        SPI_READ    						    <= 1'b0;
                        SPI_WRITE   						    <= 1'b1;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00011000;
                        continuous_read1                        <= 2'b10;                                 
                    end
                    else if(continuous_read1==2'b10 && rx_parameter_read==1'b1)
                    begin
                        continuous_read1                        <= 2'b11;
                        continuous_read                         <= 2'b00;
                        SPI_Trigger                             <= 1'b1;
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                        SPI_data_tx[7:0]         			    <= 8'b00010000;
                        SPI_data_tx[15:8]        	            <= 8'b00010001;
                        SPI_data_tx[23:16]       		        <= 8'b00000000;                                     
                        SPI_READ    						    <= 1'b1;
                        SPI_WRITE   						    <= 1'b1;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00011000;                                       
                        SPI_NO_OF_BITS_RX 				        <= 8'b00011000;                  
                    end                        
                    else if(continuous_read1==2'b11  && rx_parameter_read==1'b1)
                    begin
                        continuous_read1                        <= 2'b01;
                        continuous_read                         <= 2'b00;
                        SPI_Trigger                             <= 1'b1;                        
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                        SPI_data_tx[7:0]         			    <= 8'b00000000;
                        SPI_data_tx[15:8]        	            <= 8'b00000000;
                        SPI_data_tx[23:16]       		        <= 8'b00000000;                                     
                        SPI_READ    						    <= 1'b1;
                        SPI_WRITE   						    <= 1'b0;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00000000;                                       
                        SPI_NO_OF_BITS_RX 				        <= 8'b00010000;                        
                    end                    
                end 
                
            end
            else
            begin               
                if(TRP_i_d_d==1'b0 && TRP_i_d==1'b1)
                begin            
                    if(continuous_read==2'b01)
                    begin
                        continuous_read                         <= 2'b10;
                        SPI_Trigger                             <= 1'b1;
                        SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                        SPI_data_tx[7:0]         			    <= 8'b00000000;
                        SPI_data_tx[15:8]        	            <= 8'b00000000;
                        SPI_data_tx[23:16]       		        <= 8'b00000000;                                     
                        SPI_READ    						    <= 1'b1;
                        SPI_WRITE   						    <= 1'b0;
                        SPI_NO_OF_BITS_TX 				        <= 8'b00000000;                                       
                        SPI_NO_OF_BITS_RX 				        <= 8'b00010000;                        
                    end
                end    
                else if(TRP_i_d_d==1'b1 && TRP_i_d==1'b0)
                begin
                    SPI_Trigger                             <= 1'b1;              
                    SPI_MSB_FIRST_LSB_FIRST_BAR_BIT         <= 1'b1;
                    SPI_data_tx[7:0]         			    <= 8'b00001000;
                    SPI_data_tx[15:8]        	            <= 8'b00010001;
                    SPI_data_tx[23:16]       		        <= 8'b00000100;                                    
                    SPI_READ    						    <= 1'b0;
                    SPI_WRITE   						    <= 1'b1;
                    SPI_NO_OF_BITS_TX 				        <= 8'b00011000;
                    continuous_read                         <= 2'b01;                                    
                end 
            end              


        if(ADC_Parallel_Trigger_detect==1'b1)
        begin
            ADC_Parallel_Trigger<= 1'b0;
            ADC_Parallel_Trigger_time<=1'b0;
        end
        
        if(TRP_i_d_d==1'b0 && TRP_i_d==1'b1)
        begin            
            if (ADC_Parallel_Trigger1==1'b1)
            begin
                ADC_Parallel_Trigger<=1'b1;
                ADC_Parallel_Trigger1<=1'b0;
            end
            else
            begin
                ADC_Parallel_Trigger_time<=1'b1;
            end
        end 
        
        
        if (SPI_BUSY_D_D==1'b1 && SPI_BUSY_D==1'b0)
        begin
            SPI_Trigger<= 1'b0;
            if(continuous_read1==2'b11)
            begin
                if(SPI_READ==1'b1 && SPI_WRITE==1'b1)
                begin
                    //uart_trigger        <=  1'b1;
                    NO_OF_BYTES_TX      <=  8'h06;
                    data_tx[7:0]        <=  8'h13;
                    data_tx[15:8]       <=  8'h06;
                    data_tx[23:16]      <=  8'h11;
                    data_tx[31:24]      <=  SPI_data_rx[7:0];
                    ch_sel              <=  SPI_data_rx[7:0];
                    data_tx[39:32]      <=  8'h00;
                    data_tx[47:40]      <=  8'h13 ^ 8'h06 ^ 8'h11 ^ SPI_data_rx[7:0] ^ 8'h00;
                end            
            end            
            else if (continuous_read1==2'b01)
            begin
                if(SPI_READ==1'b1 && SPI_WRITE==1'b0)
                begin
                    continuous_read1    <=  2'b00;
                    SPI_Trigger1        <=  2'b00;
                    uart_trigger        <=  1'b1;
                    NO_OF_BYTES_TX      <=  8'h06;
                    data_tx[7:0]        <=  8'h13;
                    data_tx[15:8]       <=  8'h06;
                    data_tx[23:16]      <=  ch_sel;
                    data_tx[31:24]      <=  SPI_data_rx[7:0];
                    data_tx[39:32]      <=  SPI_data_rx[15:8];
                    data_tx[47:40]      <=  8'h13 ^ 8'h06 ^ ch_sel ^ SPI_data_rx[7:0] ^ SPI_data_rx[15:8] ^ 8'h00;
                end            
            end
            else if (continuous_read==2'b10) 
            begin
                
                NO_OF_BYTES_TX      <=  8'h06;
//                data_tx[7:0]        <=  8'h13;
//                data_tx[15:8]       <=  8'h06;
//                data_tx[23:16]      <=  SPI_data_rx[7:0];
//                data_tx[31:24]      <=  SPI_data_rx[15:8];
//                data_tx[39:32]      <=  8'h00;
//                data_tx[47:40]      <=  8'h13 ^ 8'h06 ^ SPI_data_rx[7:0] ^ SPI_data_rx[15:8] ^ 8'h00;

                data_tx[7:0]        <=  8'h13;
                data_tx[15:8]       <=  8'h06;
                data_tx[23:16]      <=  {6'b000000,out_of_limits_detect_parallel2,out_of_limits_detect_parallel1};
                data_tx[31:24]      <=  {6'b000000,out_of_limits_detect_temp,out_of_limits_detect};
                data_tx[39:32]      <=  8'h00;
                data_tx[47:40]      <=  8'h13 ^ 8'h06 ^ {6'b000000,out_of_limits_detect_parallel2,out_of_limits_detect_parallel1} ^ {6'b000000,out_of_limits_detect_temp,out_of_limits_detect} ^ 8'h00;


                
                uart_trigger        <=  1'b0;
                                
                if({SPI_data_rx[7:0],SPI_data_rx[15:12]}>=2184)
                begin
                    if (temp_fail_count>=3)
                        begin
                            out_of_limits_detect_temp<=1'b1;
                            temp_fail_count<=8'h00;
                        end
                    else
                    begin
                        temp_fail_count<=temp_fail_count+8'h01;
                    end
                    
                    //uart_trigger        <=  1'b0;
                end
                else
                begin
                    out_of_limits_detect_temp<=1'b0;
                    temp_fail_count<=8'h00;
                    //uart_trigger        <=  1'b1;
                end
              
                            
            end            
        end	
        
        if (uart_busy_d_d==1'b1 && uart_busy_d==1'b0)
        begin
            uart_trigger        <=  1'b0;
            SPI_Trigger         <=  1'b0;
        end	        
// 		if(SPI_BUSY==1'b1)
//		begin	
//            SPI_Trigger<= 1'b0;
//        end 
        
	end
end		



			
SPI_Master_Template1    Inst_SPI_Master_Template1	
					(
			         .RESET(GLBL_Reset_b_i),
			         .MAIN_CLK(GLBL_Clk_i),
			         .SPI_CLK(ADC_Clk_i),		
			         .SPI_Trigger(SPI_Trigger),
			         .SPI_READ(SPI_READ),
			         .SPI_WRITE(SPI_WRITE),
			         .SPI_data_tx(SPI_data_tx),
			         .SPI_data_rx(SPI_data_rx),
			         .SPI_NO_OF_BITS_TX(SPI_NO_OF_BITS_TX),
			         .SPI_NO_OF_BITS_RX(SPI_NO_OF_BITS_RX),
			         .SPI_MSB_FIRST_LSB_FIRST_BAR_BIT(SPI_MSB_FIRST_LSB_FIRST_BAR_BIT),
			         .SPI_SCLK(ADC_SPI_SCLK),
			         .SPI_MISO(ADC_SPI_MISO),
			         .SPI_CS(ADC_SPI_CS),
			         .SPI_MOSI(ADC_SPI_MOSI),
			         .SPI_LE(),
			         .SPI_BUSY(SPI_BUSY)	
					);
					
ADC_Parallel		Inst_ADC_Parallel	(					
					.GLBL_Clk_i				(GLBL_Clk_i),
					.UART_Clk_i				(UART_Clk_i),
					.ADC_Clk_i				(ADC_Clk_i),
					.GLBL_Reset_b_i		    (GLBL_Reset_b_i),				
//					.TM_Prf_i				(w_I4_PRF_glich_free),
//					.I3_Mon_Prt_o			(w_I6_Mon_Prt_o),
//					.I3_Trigger_i			(w_I4_Intrpt_Adc_o),
//					.I6_Trigger_i			(w_I4_Adc_Trig_o),
                    .ADC_Parallel_Trigger   (ADC_Parallel_Trigger),
                    .ADC_Parallel_Trigger_time  (ADC_Parallel_Trigger_time),
					.A2D1_DQ_i			    (A2D1_DQ_i),						
					.A2D1_Clk_o				(A2D1_Clk_o),
					.A2D1_CS_b_o			(A2D1_CS_b_o),
					.A2D1_SEL_o				(A2D1_SEL_o),
					.A2D2_DQ_i			    (A2D2_DQ_i),						
					.A2D2_Clk_o				(A2D2_Clk_o),
					.A2D2_CS_b_o			(A2D2_CS_b_o),
					.A2D2_SEL_o				(A2D2_SEL_o),					
					.SDO_Parallel_ADC_Test (SDO_Parallel_ADC_Test),
					.ADC_Parallel_Trigger_detect_o(ADC_Parallel_Trigger_detect),
					.out_of_limits_detect_parallel1(out_of_limits_detect_parallel1),
					.out_of_limits_detect_parallel2(out_of_limits_detect_parallel2)
					);	
					
								

uart_tx_test Inst_uart_tx_test
(
	.rst(GLBL_Reset_b_i),
	.main_clk(GLBL_Clk_i),
	.clk_tx(UART_Clk_i),
	.trigger(uart_trigger),
	.data_tx(data_tx),
	.NO_OF_BYTES_TX(NO_OF_BYTES_TX),
	.MSB_FIRST_LSB_FIRST_BAR_BYTE(1'b0),
	.MSB_FIRST_LSB_FIRST_BAR_BIT(1'b0),
	.uart_tx(SDO_ADC_Test),
	.uart_busy(uart_busy)
);	


ila_0 ila_0_test (
GLBL_Clk_i,
data_tx[7:0],
data_tx[15:8],
data_tx[23:16],
data_tx[31:24],
data_tx[39:32],
data_tx[47:40],
NO_OF_BYTES_TX,
{uart_trigger,SPI_Trigger1,TM_Sclk_i,TM_Sdi_i,TM_Sob_i,TRP_i,SPI_Trigger,SPI_READ,dff_rdy[0],dff_rdy[1],TRP_i_d,TRP_i_d_d,GLBL_Reset_b_i,uart_busy_d,uart_busy_d_d}
);

assign out_of_limits_detect_output =  out_of_limits_detect | out_of_limits_detect_parallel1 | out_of_limits_detect_parallel2 | out_of_limits_detect_temp;

endmodule
