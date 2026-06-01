////////////////////////////////////////////////////////////////////
// Company		  	:	AMPL
// Engineer		  	:	RAVIKANTH.P
// Create Date   	:   12:06:39 07/13/2010 
// Design Name   	: 	Top-level entity
// Module Name   	:   Top_Module 
// Project Name  	: 	SHAR L-BAND 
// Target Devices	: 	XC3S400-4T144I
// Tool versions 	: 	ISE 10.1 SP3
// Description   	: 	--	 
// Revision      	:	1.1
// Last Edited on 	:
// Bug Fixes      	:   Attenuation controls are made active low
////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps  

/*______________________Top Module Port List______________________*/

module TOP_MODULE	#
					(
					parameter [12:0] CNT_BAUD = 25							// Set to 217 for baudrate of 115200 , 25 for 1 Mbps & 98 for 256000 bps
					)
//--------------
// LVDS ICs
//--------------
					(
					// INPUTS
 					SCLK_i,
					SDI_i,
					SOB_i,
					TRP_i,
					// OUTPUTS
					SDO_o,
					LVDS31_G_o,
					LVDS32_G_o,
//--------------
// ON BOARD
//--------------
					// INPUTS 
					SYNC_CLK_p_i,											
// 					SYNC_CLK_n_i,											
//					SPARE_p_i,								
//					SPARE_n_i, 				
					CLK_XTAL50_i,
					RST_i,     
					// OUTPUTS
					BUSY_LED_o,
					ERROR_LED_o,
					ALERT_LED_o,
					TM_xo_en_dis,
//--------------
// ADC
//--------------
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
					
//--------------
// FLASH
//--------------
					// INOUTS 
					DQ_io,
					// OUTPUTS 
					ADDR_o,
					WE_b_o,
					CE_b_o,  
					OE_b_o,
//--------------
// RF
//--------------
					// INPUTS 				
					P50V_MON_i,
					// OUTPUTS
					ATTN_o,
					ATTN_o_spare,
					PHASE_o,
					
					RX_CNTRL_1_o,
					RX_CNTRL_2_o,
					TR_SW_o,
            	    TX_CNTRL_1_o,
            	    TX_CNTRL_2_o,
            	    P50V_BIAS_ONOFF_o, 
            	    PRF_OUT_o,
			        ADC_SPI_SCLK,
			        ADC_SPI_MISO,
			        ADC_SPI_CS,
			        ADC_SPI_MOSI,
					
//					PROT_SW_o,
//					TR_SW_o,
//					RX_GATES_o,
//					ETX_o,
//					TX_SPDT_o,
//					RX_SPDT_o,
//					TX_SP_EN_o,
//					RX_SP_EN_o,   
//					CTRL_VD_o,
					
//--------------
// CHIPSCOPE
//--------------
//////////////////////////////////////////////////////////////////////////////////
					CDC,
					St_FLASH					
//////////////////////////////////////////////////////////////////////////////////
					);
/*_______________________End of Port List_________________________*/




//------------------------------------------------------------------------------------------------
// INPUTS 
//------------------------------------------------------------------------------------------------
input					CLK_XTAL50_i;												// Crystal Oscillator input 50MHz
input             RST_i;														// Power on reset
input				   SCLK_i;														// Serial clock input
input					SDI_i;														// Serial data input
input					SOB_i;														// Latch input
input					TRP_i;														// TR pulse input
input				  	SYNC_CLK_p_i;												// Synchronization clock +		// Uncomment later if External clock is required
//input             	SYNC_CLK_n_i;												// Synchronization clock -		// Uncomment later if External clock is required
//input             	SPARE_p_i;													// Spare differential +
//input             	SPARE_n_i;  												// Spare differential -
	
input		[7:0]		A2D1_DQ_i;													// Data Bus from ADC
input		[7:0]		A2D2_DQ_i;													// Data Bus from ADC

input             P50V_MON_i;  												// +50V supply monitoring

//------------------------------------------------------------------------------------------------
// INOUTS 
//------------------------------------------------------------------------------------------------
inout		[15:0]		DQ_io;														// Flash's bi-directional data bus

//------------------------------------------------------------------------------------------------
// OUTPUTS 
//------------------------------------------------------------------------------------------------


output				SDO_o;													    // Serial data output
output            	LVDS31_G_o;													// LVDS31 enable
output            	LVDS32_G_o;													// LVDS32 enable
output		[5:0]	ATTN_o;													    // 6 bit attenuator
output			    ATTN_o_spare;												// 1 bit spare for ATTN_o[1]
output   	[5:0]   PHASE_o;													// 6 bit phase shifter


wire		[5:0]	ATTN_o_wire;												// 6 bit attenuator
wire       	[5:0]   PHASE_o_wire;												// 6 bit phase shifter


wire				PROT_SW_o;													// Protectionn switch
wire            	RX_GATES_o;													// RX gates
wire            	ETX_o;														// Extended transmission
wire            	TX_SPDT_o;													// TX spdt switch control
wire            	RX_SPDT_o;													// RX spdt switch control
wire            	TX_SP_EN_o;													// Switch enable Tx path
wire            	RX_SP_EN_o;   												// Switch enable Rx path
wire				CTRL_VD_o;													// Tx drain control



wire				PRT_STATUS;													


output				RX_CNTRL_1_o;										        // 
output            	RX_CNTRL_2_o;										        // 
output            	TR_SW_o;													// 
output            	TX_CNTRL_1_o;												// 
output            	TX_CNTRL_2_o;												// 
output            	P50V_BIAS_ONOFF_o;											// 
output            	PRF_OUT_o;													// 





output		[16:0]	ADDR_o;														// Flash's Address bus
output            	WE_b_o;														// Write enable
output            	CE_b_o; 													// Chip enable
output            	OE_b_o;														// Output enable

output				A2D1_Clk_o;												    // ADC clock
output            	A2D1_CS_b_o;												// ADC chip select
output            	A2D1_SEL_o;   												// ADC read

output				A2D2_Clk_o;												    // ADC clock
output            	A2D2_CS_b_o;												// ADC chip select
output            	A2D2_SEL_o;   												// ADC read

//////////////////////////////////////////////////////////////////////////////////
output    		    	CDC;
output		[2:0]		St_FLASH;
//////////////////////////////////////////////////////////////////////////////////
output					BUSY_LED_o;													// LED for system busy indication
output            	ERROR_LED_o;												// LED for error indication
output            	ALERT_LED_o;   												// LED for excess temperature indication
output					TM_xo_en_dis;	
//------------------------------------------------------------------------------------------------
wire					w_GLBL_Clk_o;												// Global clock for logic
wire					w_GLBL_Reset_b_o;
wire					w_I1_Lock_o;
wire					w_I1_Intrpt_Rst_o;
wire					w_I3_Trig_Mode_o;
wire					w_I3_Trig_Flash_o;
wire					w_I3_Trig_Load_o;
wire					w_I3_Trig_Status_o;
wire		[1:0]		w_I3_Tx_Rx_Path_o;
wire		[2:0]		w_I3_Temp_Rng_o;
wire		[3:0]		w_I3_Freq_Rng_o;
wire					w_I3_Fl_attn;
wire		[1:0]		w_I3_offset_add;
wire		[7:0]		w_I3_Fl_attn_Tx;
wire		[7:0]		w_I3_Fl_attn_Rx;
wire					w_I3_Fl_PA;
wire					w_I3_Fl_Cf1_o;
wire		[2:0]		w_I3_Fl_Op_o;
wire					w_I3_Fl_At_Ph_o;	
wire					w_I3_Fl_Tx_Rx_o;	
wire		[5:0]		w_I3_Fl_AtPh_St_o;
wire		[7:0]		w_I3_Fl_Cf_Attn_o;
wire		[7:0]		w_I3_Fl_Cf_Ph_o;	
wire		[6:0]		w_I3_Cmd_Tx_Ph_o;
wire		[6:0]		w_I3_Cmd_Tx_At_o;	
wire		[6:0]		w_I3_Cmd_Rx_Ph_o;
wire		[6:0]		w_I3_Cmd_Rx_At_o;
wire		[3:0]		w_I3_Cmd_Id_o;
//wire		[7:0]		w_I3_Temp_o;
wire					w_I3_Fifo_Rd_o;
wire					w_I3_Fifo_Rst_o;
wire		[7:0]		w_I3_Ph_o;
wire		[7:0]		w_I3_At_o;
wire					w_I3_Data_Valid_o;
wire		[2:0]		w_I3_Therm_Rng_o;
wire					w_I4_Intrpt_Adc_o;
wire					w_I4_Adc_Trig_o;
wire					w_I5_Intrpt_Flash_o;
wire		[15:0]	w_I5_Flash_Data_o;
wire		[2:0]		w_I5_Flash_Op_o;
wire		[16:0]	w_I5_Flash_Addrs_o;
wire					w_I6_Intrpt_Nack_o;
wire					w_I6_Intrpt_Status_o;
wire              w_I6_Intrpt_Rdbk_o;
wire					w_I6_Mon_Prt_o;
wire					w_I6_Fifo_Full_o;
wire					w_I6_Fifo_Empty_o;
wire					w_I6_Fifo_Valid_o;
wire		[15:0]	w_I6_Fifo_Dout_o;
wire					w_I6_Excess_Duty_o;
wire					w_I6_Txrdy_o;
wire					w_I7_Wr_en_o;
wire		[7:0]		w_I7_Prl_data_o;
wire					w_I8_Excess_Temp_o;
wire					w_I8_Flash_Suc_o;
wire              w_I8_Flash_Fail_o;
wire					w_I8_Busy_o;
wire					w_I8_Chksum_Err_o;
wire					w_I8_Invalid_Data_o;
wire					w_I1_Clk_sel_o;
wire 					w_I6_version_Status;
wire		[7:0]		w_I6_pwr_o;
wire					w_I6_pwr_thr_o;
wire		[5:0]		w_I6_CF_TX_AT;
wire		[5:0]		w_I6_CF_TX_PH;
wire		[5:0]		w_I6_CF_RX_AT;
wire		[5:0]		w_I6_CF_RX_PH;
wire         		w_I4_PRF_glich_free;
wire		[7:0]		w_I4_50dbm_thr;
wire		[47:0]	w_Attn_Readcal;
wire        out_of_limits_detect;

output					ADC_SPI_SCLK;
input					ADC_SPI_MISO;
output					ADC_SPI_CS;
output					ADC_SPI_MOSI;
wire					SDO_ADC_Test;
wire					SDO_Parallel_ADC_Test;
wire					out_of_limits_detect_output;


//(* MARK_DEBUG = "TRUE" *) wire [7:0] w_I3_Temp_o;
//(* MARK_DEBUG = "TRUE" *) wire SCLK_i,SDI_i,SOB_i,TRP_i,SDO_o,RST_i,BUSY_LED_o,ERROR_LED_o,ALERT_LED_o,A2D_Clk_o,A2D_CS_b_o,A2D_SEL_o,WE_b_o,CE_b_o,OE_b_o,P50V_MON_i
//,PROT_SW_o,TR_SW_o,RX_GATES_o,ETX_o,TX_SPDT_o,RX_SPDT_o,TX_SP_EN_o,RX_SP_EN_o,CTRL_VD_o;


//------------------------------------------------------------------------------------------------
// INSTANTIATIONS
//------------------------------------------------------------------------------------------------

CLOCKING	Inst_0	(
					// Inputs
					.TM_Clk_Ext_p_i		(SYNC_CLK_p_i),										// Uncomment later if External clock is required
					.GLBL_Reset_b_i		(RST_i),		
					.TM_Clk_Xtal_i			(CLK_XTAL50_i),
					
					// Outputs
					.GLBL_Clk_o				(w_GLBL_Clk_o),
					.I1_Lock_o				(w_I1_Lock_o),
					.I1_Clk_sel_o			(w_I1_Clk_sel_o)

					);
					
RESET_GEN 	Inst_1	(
					// Inputs 
					.GLBL_Clk_i				(w_GLBL_Clk_o),
					.I0_Dcm_Lock_i			(w_I1_Lock_o),
					.I2_Intrpt_Rst_i		(w_I1_Intrpt_Rst_o),
					.GLBL_Reset_i			(RST_i),
					
					// Output 
					.GLBL_Reset_b_o		(w_GLBL_Reset_b_o)
					
					);
					
DATA_BUFF 	Inst_2	(
					// Inputs 
					.GLBL_Clk_i				(w_GLBL_Clk_o),		
					.UART_Clk_i				(CLOCK_1M),		
					.ADC_Clk_i				(ADC_Clk),		
					.GLBL_Reset_b_i		(w_GLBL_Reset_b_o),	
					.TM_Sdi_i				(SDI_i),		
					.TM_Sclk_i				(SCLK_i),			
					.TM_Sob_i				(SOB_i),
					.TRP_i                  (TRP_i),	
					.Attn_Readcal			(w_Attn_Readcal),					
					// Outputs 
					.I1_Intrpt_Rst_o		(w_I1_Intrpt_Rst_o),
					.I3_Trig_Mode_o			(w_I3_Trig_Mode_o),
					.I3_Trig_Flash_o		(w_I3_Trig_Flash_o),
					.I3_Trig_Load_o		(w_I3_Trig_Load_o),
					.I3_Trig_Status_o		(w_I3_Trig_Status_o),
					.I3_Tx_Rx_Path_o		(w_I3_Tx_Rx_Path_o),
					.I3_Temp_Rng_o			(w_I3_Temp_Rng_o),
					.I3_Freq_Rng_o			(w_I3_Freq_Rng_o),
					.I3_Fl_attn				(w_I3_Fl_attn),//
					.I3_Fl_PA				(w_I3_Fl_PA),
					.I3_Fl_Cf1_o			(w_I3_Fl_Cf1_o),
					.I3_Fl_Op_o				(w_I3_Fl_Op_o),
					.I3_Fl_At_Ph_o			(w_I3_Fl_At_Ph_o),
					.I3_Fl_offset_add		(w_I3_offset_add),//
					.I3_Fl_attn_Tx			(w_I3_Fl_attn_Tx),//
					.I3_Fl_attn_Rx			(w_I3_Fl_attn_Rx),//
					.I3_Fl_Tx_Rx_o			(w_I3_Fl_Tx_Rx_o),		
					.I3_Fl_AtPh_St_o		(w_I3_Fl_AtPh_St_o),
					.I3_Fl_Cf_Attn_o		(w_I3_Fl_Cf_Attn_o),
					.I3_Fl_Cf_Ph_o			(w_I3_Fl_Cf_Ph_o),	
					.I3_Cmd_Tx_Ph_o		(w_I3_Cmd_Tx_Ph_o),	
					.I3_Cmd_Tx_At_o		(w_I3_Cmd_Tx_At_o),	
					.I3_Cmd_Rx_Ph_o		(w_I3_Cmd_Rx_Ph_o),	
					.I3_Cmd_Rx_At_o		(w_I3_Cmd_Rx_At_o),	
					.I3_Cmd_Id_o			(w_I3_Cmd_Id_o),	
					.I6_Intrpt_Nack_o		(w_I6_Intrpt_Nack_o),	
					.I6_Intrpt_Rdbk_o		(w_I6_Intrpt_Rdbk_o),
					.I8_Busy_o				(w_I8_Busy_o),
					.I8_Chksum_Err_o		(w_I8_Chksum_Err_o),
					.I8_Invalid_Data_o	(w_I8_Invalid_Data_o),
					.I6_version_Status	(w_I6_version_Status),
					.fifty_volt_bias_enable(P50V_BIAS_ONOFF_o),
					.out_of_limits_detect(out_of_limits_detect),
			        .ADC_SPI_SCLK        (ADC_SPI_SCLK),
			        .ADC_SPI_MISO        (ADC_SPI_MISO),
			        .ADC_SPI_CS          (ADC_SPI_CS),
			        .ADC_SPI_MOSI        (ADC_SPI_MOSI),
			        .SDO_ADC_Test		 (SDO_ADC_Test),
                    .A2D1_DQ_i              (A2D1_DQ_i),					
                    .A2D1_Clk_o             (A2D1_Clk_o),
                    .A2D1_CS_b_o            (A2D1_CS_b_o),
                    .A2D1_SEL_o             (A2D1_SEL_o),
                    .A2D2_DQ_i              (A2D2_DQ_i),				
                    .A2D2_Clk_o             (A2D2_Clk_o),
                    .A2D2_CS_b_o            (A2D2_CS_b_o),
                    .A2D2_SEL_o             (A2D2_SEL_o),
                    .SDO_Parallel_ADC_Test  (SDO_Parallel_ADC_Test),
                    .out_of_limits_detect_output(out_of_limits_detect_output)				        	
					);
					
RF_CONTROLS	Inst_3	(
					// Inputs
					.GLBL_Clk_i				(w_GLBL_Clk_o),		
					.GLBL_Reset_b_i		(w_GLBL_Reset_b_o),		
					.TM_Prf_i				(TRP_i),					
					.I2_Trig_Mode_i		(w_I3_Trig_Mode_o),
					.I2_Trig_Flash_i		(w_I3_Trig_Flash_o),
					.I2_Trig_Load_i		(w_I3_Trig_Load_o),
					.I2_Trig_Status_i		(w_I3_Trig_Status_o),
					.I2_Mode_Sel_i			(w_I3_Tx_Rx_Path_o),
					.I2_Temp_Rng_i			(w_I3_Temp_Rng_o),
					.I2_Freq_Rng_i			(w_I3_Freq_Rng_o),
					.I2_Fl_attn				(w_I3_Fl_attn),//
					.I2_Fl_PA				(w_I3_Fl_PA),
					.I2_Fl_Cf1_i			(w_I3_Fl_Cf1_o),
					.I2_Fl_Op_i				(w_I3_Fl_Op_o),
					.I2_Fl_At_Ph_i			(w_I3_Fl_At_Ph_o),	
					.I2_Fl_Tx_Rx_i			(w_I3_Fl_Tx_Rx_o),	
					.I2_Fl_AtPh_St_i		(w_I3_Fl_AtPh_St_o),
					.I2_Fl_offset_add		(w_I3_offset_add),//
					.I2_Fl_attn_Tx			(w_I3_Fl_attn_Tx),//
					.I2_Fl_attn_Rx			(w_I3_Fl_attn_Rx),//										
					.I2_Fl_Cf_Attn_i		(w_I3_Fl_Cf_Attn_o),
					.I2_Fl_Cf_Ph_i			(w_I3_Fl_Cf_Ph_o),	
					.I2_Cmd_Tx_Ph_i		(w_I3_Cmd_Tx_Ph_o),	
					.I2_Cmd_Tx_At_i		(w_I3_Cmd_Tx_At_o),	
					.I2_Cmd_Rx_Ph_i		(w_I3_Cmd_Rx_Ph_o),	
					.I2_Cmd_Rx_At_i		(w_I3_Cmd_Rx_At_o),	
					.I2_Cmd_Id_i			(w_I3_Cmd_Id_o),						
					.I4_Ther_Rng_i			(w_I3_Therm_Rng_o),
					.I5_Data_Valid_i		(w_I3_Data_Valid_o),
					.I4_Excess_Temp_i		(w_I8_Excess_Temp_o),
					.I5_Fl_Ph_i				(w_I3_Ph_o),  
					.I5_Fl_At_i				(w_I3_At_o), 
					.I6_Fifo_Rd_i			(w_I3_Fifo_Rd_o),
					.I6_Fifo_Rst_i			(w_I3_Fifo_Rst_o),
					
					// Outputs
					.TM_Tr_Switch_o		(TR_SW_o),		
					.TM_Tx_Spdt_o			(TX_SPDT_o),    
					.TM_Rx_Spdt_o			(RX_SPDT_o),    
					.TM_Prot_Sw_o			(PROT_SW_o),    	
					.TM_Etx_o				(ETX_o),    
					.TM_Rx_Gates_o			(RX_GATES_o),   
					.TM_Tx_Sp_En_o			(TX_SP_EN_o),   
					.TM_Rx_Sp_En_o			(RX_SP_EN_o),   
					.TM_Ctrl_Vd_o			(CTRL_VD_o),    
					.TM_Attn_b_o			(ATTN_o_wire),			
					.TM_Phase_o				(PHASE_o_wire),			
					.I4_Intrpt_Adc_o		(w_I4_Intrpt_Adc_o),
					.I5_Intrpt_Flash_o	(w_I5_Intrpt_Flash_o),	
					.I5_Flash_Data_o		(w_I5_Flash_Data_o),	
					.I5_Flash_Addrs_o		(w_I5_Flash_Addrs_o),	
					.I5_Flash_Op_o			(w_I5_Flash_Op_o),
					.I6_Intrpt_Status_o	(w_I6_Intrpt_Status_o),						
					.I6_Mon_Prt_o			(w_I6_Mon_Prt_o),		
					.I6_Excess_Duty_o		(w_I6_Excess_Duty_o),
					.I6_Fifo_Full_o		(w_I6_Fifo_Full_o),
                    .I6_Fifo_Empty_o		(w_I6_Fifo_Empty_o),
                    .I6_Fifo_Valid_o		(w_I6_Fifo_Valid_o),
					.I6_Fifo_Dout_o		(w_I6_Fifo_Dout_o),
					.State_Flash_o			(St_FLASH),
					.I6_CF_TX_AT_O			(w_I6_CF_TX_AT),
					.I6_CF_TX_PH_O			(w_I6_CF_TX_PH),
					.I6_CF_RX_AT_O			(w_I6_CF_RX_AT),
					.I6_CF_RX_PH_O			(w_I6_CF_RX_PH),
					.I4_PRF_glich_free   (w_I4_PRF_glich_free)
					);
					
					
//ADC			Inst_4	(
//					// Inputs
					
//					.GLBL_Clk_i				(w_GLBL_Clk_o),
//					.ADC_Clk_i				(CLOCK_1M),
//					.GLBL_Reset_b_i		    (w_GLBL_Reset_b_o),
//					.TM_Adc_Data_i			(A2D_DQ_i),					
//					.TM_Prf_i				(w_I4_PRF_glich_free),
//					.I3_Mon_Prt_o			(w_I6_Mon_Prt_o),
//					.I3_Trigger_i			(w_I4_Intrpt_Adc_o),
//					.I6_Trigger_i			(w_I4_Adc_Trig_o),
//					.I4_50dbm_thr			(w_I4_50dbm_thr),	
//					// Outputs 
//					.TM_Clk_o				(),
//					.TM_Cs_b_o				(),
//					.TM_SEL_o				(),
//					.I3_Temp_o				(),
//					.I3_power_o				(),					
//					.I3_Therm_Rng_o			(),
//					.I8_Excess_Temp_o		(),
//					.Pwr_thr				()
//					);


					
SST2Mbit	Inst_5	(
					// Inputs
					.GLBL_Clk_i				(w_GLBL_Clk_o),
					.GLBL_Reset_b_i			(w_GLBL_Reset_b_o),
					.I3_Flash_Op_i			(w_I5_Flash_Op_o),
					.I3_Flash_Data_i		(w_I5_Flash_Data_o),
					.I3_Flash_Addrs_i		(w_I5_Flash_Addrs_o),
					.I3_Trigger_i			(w_I5_Intrpt_Flash_o),
					
					// Inouts
					.TM_Dq_io				(DQ_io),
				
					// Outputs
					.TM_Addr_o				(ADDR_o),
					.TM_We_b_o				(WE_b_o),
					.TM_Ce_b_o				(CE_b_o),
					.TM_Oe_b_o				(OE_b_o),
					.I8_Flash_Suc_o		(w_I8_Flash_Suc_o),
					.I8_Flash_Fail_o		(w_I8_Flash_Fail_o),
					.I3_Ph_o					(w_I3_Ph_o),
					.I3_At_o					(w_I3_At_o),
					.I3_Data_Valid_o		(w_I3_Data_Valid_o),
					
					.I4_50dbm_thr			(w_I4_50dbm_thr),
					.Attn_Readcal			(w_Attn_Readcal),
					
//////////////////////////////////////////////////////////////////////////////////
					.sig_o					(CDC)
//////////////////////////////////////////////////////////////////////////////////
					);
					
DATA_ACK	Inst_6	(
					// Inputs
					.GLBL_Clk_i				(w_GLBL_Clk_o),
					.GLBL_Reset_b_i		(w_GLBL_Reset_b_o),
					.TM_Mon_P50V_i			(P50V_MON_i),
					.I2_Intrpt_Nack_i		(w_I6_Intrpt_Nack_o),
					.I2_Intrpt_Rdbk_i		(w_I6_Intrpt_Rdbk_o),
					.I2_Temp_Range_i		(w_I3_Temp_Rng_o),
					.I2_Freq_Range_i		(w_I3_Freq_Rng_o),
					.I2_St_Tx_Ph_i			(w_I6_CF_TX_PH),
					.I2_St_Tx_At_i			(w_I6_CF_TX_AT),
					.I2_St_Rx_Ph_i			(w_I6_CF_RX_PH),
					.I2_St_Rx_At_i			(w_I6_CF_RX_AT),
					.I2_Rx_Tx_path_i		(w_I3_Tx_Rx_Path_o),
					.I2_Flash_AtPh_i		(w_I3_Fl_At_Ph_o),
					.I2_Flash_TxRx_i		(w_I3_Fl_Tx_Rx_o),
					.I3_Intrpt_Status_i	(w_I6_Intrpt_Status_o),
					.I3_Mon_Pa_i			(w_I6_pwr_thr_o),	
					.I3_PA_pwr_i			(w_I6_pwr_o),
					.I3_Mon_Prt_i			(w_I6_Mon_Prt_o),	
					.I3_Excess_Duty_i		(w_I6_Excess_Duty_o),
					.I3_Fifo_Full_i		(w_I6_Fifo_Full_o),
					.I3_Fifo_Empty_i		(w_I6_Fifo_Empty_o),
					.I3_Fifo_Valid_i		(w_I6_Fifo_Valid_o),
					.I3_Fifo_Dout_i		(w_I6_Fifo_Dout_o),
					.I4_Temp_i				(w_I3_Temp_o),
					.I7_Txrdy_i				(w_I6_Txrdy_o),
					.I1_Clk_sel_i			(w_I1_Clk_sel_o),
					.I3_version_Status   (w_I6_version_Status),
					.I3_Fl_Cf1_o			(w_I3_Fl_Cf1_o),
					.I8_Flash_Suc_i		(w_I8_Flash_Suc_o),
					// Outputs
					.I3_Fifo_Rd_o			(w_I3_Fifo_Rd_o),
					.I3_Fifo_Rst_o			(w_I3_Fifo_Rst_o),
					.I7_Prl_data_o			(w_I7_Prl_data_o),
					.I7_Wr_en_o				(w_I7_Wr_en_o),
					.I4_Adc_Trig_o   		(w_I4_Adc_Trig_o)
					);
					
TX_UART			#	(
					.Baud_cnt				(CNT_BAUD)
					)
			Inst_7	
					(
					// Inputs
					.GLBL_Clk_i				(w_GLBL_Clk_o),		
					.GLBL_Reset_b_i		(w_GLBL_Reset_b_o),						
					.I6_Prl_data_i			(w_I7_Prl_data_o),		
					.I6_Wr_en_i				(w_I7_Wr_en_o),		
					
					// Outputs;
					.TM_Sdo_o				(SDO_o_test),		
					.I6_Txrdy_o				(w_I6_Txrdy_o),
					.clk_1M					(CLOCK_1M),
					.ADC_Clk                (ADC_Clk)
					);
					
MISC		Inst_8	(
					// Inputs
					.GLBL_Clk_i				(w_GLBL_Clk_o),		
					.GLBL_Reset_b_i		(w_GLBL_Reset_b_o),		
					.I0_Busy_i				(w_I1_Lock_o),
					.I2_Busy_i				(w_I8_Busy_o),
					.I2_Chksum_Err_i		(w_I8_Chksum_Err_o),
					.I2_Invalid_Data_i	(w_I8_Invalid_Data_o),
					.I4_Excess_Temp_i		(w_I8_Excess_Temp_o),
					.I5_Flash_Suc_i		(w_I8_Flash_Suc_o),
					.I5_Flash_Fail_i		(w_I8_Flash_Fail_o),
					.I6_Excess_Duty_i		(w_I6_Excess_Duty_o),
					
					// Outputs
					.TM_Led_Busy_o			(BUSY_LED_o),
					.TM_Led_Error_o		(ERROR_LED_o),
					.TM_Led_Alert_o		(ALERT_LED_o),
					.TM_Lvds32_En_o		(LVDS32_G_o),
					.TM_Lvds31_En_o		(LVDS31_G_o),
					.TM_xo_en_dis			(TM_xo_en_dis)
					);
					
PULSE_WIDTH_CHECK   INST_PULSE_WIDTH_CHECK (					
	               .RST(w_GLBL_Reset_b_o),
	               .CLK_IN(w_GLBL_Clk_o),	
	               .SIG_IN(TRP_i),
	               .STATUS(PRT_STATUS)
	 );
					

assign RX_CNTRL_1_o = RX_SPDT_o;
assign RX_CNTRL_2_o = RX_SPDT_o;


assign TX_CNTRL_1_o = out_of_limits_detect_output ? 1'b0 : TX_SPDT_o;
assign TX_CNTRL_2_o = out_of_limits_detect_output ? 1'b0 : TX_SPDT_o;


//assign PRF_OUT_o = PRT_STATUS  ? 1'b0 : TRP_i;
assign PRF_OUT_o = PRT_STATUS  ? 1'b0 : TX_SPDT_o;

assign SDO_o = SDO_o_test & SDO_ADC_Test & SDO_Parallel_ADC_Test;

assign out_of_limits_detect = PRT_STATUS;


assign ATTN_o = ATTN_o_wire;
assign ATTN_o_spare = ATTN_o_wire[1];

assign PHASE_o = PHASE_o_wire;

						
endmodule  
