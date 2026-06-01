`timescale 1ns / 1ps

module ADC	(
			// Inputs
			GLBL_Clk_i,
			ADC_Clk_i,
			GLBL_Reset_b_i,
			TM_Adc_Data_i,			
			TM_Prf_i,
			I3_Mon_Prt_o,
			I3_Trigger_i,
			I6_Trigger_i,
			I4_50dbm_thr,
			
			
			// Outputs 
			TM_Clk_o,
			TM_Cs_b_o,
			TM_SEL_o,
			I3_Temp_o,
			I3_power_o,
			I3_Therm_Rng_o,
			I8_Excess_Temp_o,
			Pwr_thr
			);
			
						//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input					GLBL_Clk_i;												// Global clock for all internal logic
input					ADC_Clk_i;	
input					GLBL_Reset_b_i;											// Global reset
input			[7:0]	TM_Adc_Data_i;											// ADC data								
input             TM_Prf_i;											// Conversion start trigger
input             I3_Mon_Prt_o;
input             I3_Trigger_i;											// Conversion start trigger
input					I6_Trigger_i;											// Trigger during 5sec autotransmission

input			[7:0]	I4_50dbm_thr;

//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output								TM_Clk_o;											// ADC conversion start signal
output								TM_Cs_b_o;												// Chip select
output           					TM_SEL_o;												// ADC read
output   reg     		[7:0]		I3_Temp_o;												// Decoded temperature in °C
output                			I8_Excess_Temp_o;										// Excess temperature > 75°C
output	reg			[2:0]		I3_Therm_Rng_o;											// Temperature range decoded from thermister data
output	reg			[7:0]		I3_power_o;	
output	reg						Pwr_thr;

//--------------------------------------------------------------------------------				
// SIGNALS
//--------------------------------------------------------------------------------				
reg 							Prf_dly;
reg 				[8:0]		counter;
reg 				[7:0]		power_buff;
reg 				[7:0]		tempr_buff;
reg 				[7:0]		tempr_conv;
reg				[5:0]		counter_tmp;	
reg				[10:0]	counter_pwr;
reg				[10:0]	counter_div;	
wire				[19:0]	add_sum;	
reg				[19:0]	add_sum_buff;	
reg 							ADC_clk1;
reg 							ADC_clk2;
reg 							pwr_adder_en;
reg 							pwr_div_en;
wire 							rfd;
wire				[19:0]	power_div;
reg 				[7:0]		Add_var1;
reg 				[7:0]		pwr_avr;
wire 				[15:0]	fractional;
wire 				[39:0]	m_axis_dout_tdata;



assign I8_Excess_Temp_o = (GLBL_Reset_b_i)? ( (I3_Temp_o[7:1] > 7'd80)? 1 : 0 ) : 0;
assign TM_Clk_o = ADC_Clk_i;
assign TM_Cs_b_o = 1'b0;
assign TM_SEL_o = TM_Prf_i;	


always@(posedge GLBL_Clk_i)                                                                                                            
begin 
if(!GLBL_Reset_b_i)
		begin
		I3_Temp_o <= {7'd15,1'd0};	
		I3_power_o<=0;
		Pwr_thr<=0;
end			
else if (I3_Trigger_i|I6_Trigger_i)
 begin
	 if (I3_Mon_Prt_o)
	 begin
		 I3_power_o<=power_buff[7:0];
		 I3_Temp_o<=tempr_conv;
		 if (I4_50dbm_thr==8'hFF)
		 begin
			 if (power_buff> 8'd25)
				Pwr_thr<=1;
				else
				Pwr_thr<=0;
			 
		 end
		 else	
			begin	
			if (power_buff> I4_50dbm_thr)
			Pwr_thr<=1;
			else
			Pwr_thr<=0;
		end
	 end
	 else
	 begin
	 I3_power_o<=8'b0;
	 I3_Temp_o<=tempr_conv;
	 Pwr_thr<=0;
	 end
 end 
end

always@(negedge GLBL_Clk_i)                                                                                                            
begin 
  ADC_clk1<=ADC_Clk_i;
  ADC_clk2<=ADC_clk1;
end

adder U1 (
  .A(Add_var1), // input [7 : 0] a
  .B(add_sum_buff), // input [19 : 0] b
  .CLK(ADC_Clk_i), // input clk
  .CE(pwr_adder_en), // input ce
  .S(add_sum) // output [19 : 0] s
);

divide_pwr_temp U2 (
	.aclk(GLBL_Clk_i), // input clk
	.s_axis_divisor_tvalid(pwr_div_en), // input ce
	.s_axis_dividend_tvalid(pwr_div_en), // input ce
	.m_axis_dout_tvalid(rfd), // ouput rfd
	.s_axis_dividend_tdata({4'b0,add_sum_buff[19:0]}), // input [19 : 0] dividend
	.s_axis_divisor_tdata({5'b0,counter_div[10:0]}), // input [10 : 0] divisor
	.m_axis_dout_tdata(m_axis_dout_tdata));
//	.quotient(power_div), // ouput [19 : 0] quotient
//	.fractional(fractional)); // ouput [10 : 0] fractional

assign power_div = m_axis_dout_tdata[35:16];
assign fractional = m_axis_dout_tdata[15:0];

//--------------------------------------------------------------------------------				
// LUT TO STORE THERMISTER DATA DECODED AS °C TEMPERATURE (10°C to 100°C)
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)                                                                                                            
begin                                                                                                                                  
		if(!GLBL_Reset_b_i)
		begin
		counter<=0;
		Prf_dly<=0;
		end 
		else if(TM_Prf_i)
				if (counter<300)
					begin
						counter<=counter+1;
						Prf_dly<=0;
					end
				else
					Prf_dly<=TM_Prf_i;
			 
			else 
			begin
				Prf_dly<=0;
				counter<=0;
			end
end		
//--------------------------------------------------------------------------------				
// TEMPERATURE DECODING                                                                                                                
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)                                                                                                            
begin                                                                                                                                  
		if(!GLBL_Reset_b_i)
		begin
															// +25.0°C
				power_buff<=8'b0;
				counter_pwr<=0;
				counter_tmp<=0;
				Add_var1<=8'b0;				
				pwr_avr<=8'b0;
				add_sum_buff<=20'b0;
				pwr_adder_en<=0;
				tempr_conv<=0;
				tempr_buff<=0;				
				pwr_div_en<=0;
				tempr_conv<=0;
				counter_div<=11'b0;
		end
		else if(!TM_Prf_i && !Prf_dly && !ADC_clk1 && ADC_clk2)
			begin
								if ( counter_pwr>0)
								begin
											if (counter_tmp==0)
											begin
											pwr_div_en<=1;
											add_sum_buff<=add_sum;											
											counter_tmp<=counter_tmp+1;
											counter_div<=counter_pwr;
											end
											else if(counter_tmp==1)
											begin
											Add_var1<=8'b0;
											add_sum_buff<=20'b0;
											pwr_adder_en<=1;											
											power_buff<=power_div[7:0];
											counter_tmp<=counter_tmp+1;
											end
											
											else if(counter_tmp==2)
											begin
												counter_pwr<=0;
												counter_tmp<=0;
												pwr_adder_en<=0;
												pwr_div_en<=0;
												
												
											end
											end	
								
								else
								begin
								
											if (counter_tmp<50)
											begin
												pwr_adder_en<=1;
												Add_var1<=TM_Adc_Data_i;												
												add_sum_buff<=add_sum;
												counter_tmp<=counter_tmp+1;
											end
											else if (counter_tmp==50)
											begin
												pwr_div_en<=1;
												counter_div<=counter_tmp-1;
												counter_tmp<=counter_tmp+1;
											end
											else if (counter_tmp==51)
											begin
												Add_var1<=8'b0;
												add_sum_buff<=20'b0;
												pwr_adder_en<=1;
												tempr_buff<=power_div[7:0];
												counter_tmp<=counter_tmp+1;
												pwr_div_en<=0;
												
											end
											else if (counter_tmp==52)
											begin
												Add_var1<=8'b0;
												add_sum_buff<=20'b0;
												pwr_adder_en<=1;												
												counter_tmp<=counter_tmp+1;
												pwr_div_en<=0;
												
											end
											else if (counter_tmp==53)
											begin
											counter_tmp<=0;
											pwr_adder_en<=0;
											
															case (tempr_buff) 									
																	8'b11100011:tempr_conv<={7'd0,1'd0};
																	8'b11100010:tempr_conv<={7'd1,1'd0};
																	8'b11100001:tempr_conv<={7'd1,1'd1};
																	8'b11100000:tempr_conv<={7'd2,1'd0};
																	8'b11011111:tempr_conv<={7'd3,1'd0};
																	8'b11011110:tempr_conv<={7'd4,1'd0};
																	8'b11011101:tempr_conv<={7'd4,1'd1};
																	8'b11011100:tempr_conv<={7'd5,1'd0};
																	8'b11011011:tempr_conv<={7'd5,1'd1};
																	8'b11011010:tempr_conv<={7'd6,1'd0};
																	8'b11011001:tempr_conv<={7'd7,1'd0};
																	8'b11011000:tempr_conv<={7'd8,1'd0};
																	8'b11010111:tempr_conv<={7'd8,1'd1};
																	8'b11010110:tempr_conv<={7'd9,1'd0};
																	8'b11010101:tempr_conv<={7'd9,1'd1};
																	8'b11010100:tempr_conv<={7'd10,1'd0};
																	8'b11010011:tempr_conv<={7'd10,1'd1};
																	8'b11010010:tempr_conv<={7'd11,1'd0};
																	8'b11010001:tempr_conv<={7'd11,1'd1};
																	8'b11010000:tempr_conv<={7'd12,1'd0};
																	8'b11001111:tempr_conv<={7'd13,1'd0};
																	8'b11001110:tempr_conv<={7'd13,1'd1};
																	8'b11001101:tempr_conv<={7'd14,1'd0};
																	8'b11001100:tempr_conv<={7'd14,1'd1};
																	8'b11001011:tempr_conv<={7'd15,1'd0};
																	8'b11001010:tempr_conv<={7'd15,1'd1};
																	8'b11001001:tempr_conv<={7'd16,1'd0};
																	8'b11001000:tempr_conv<={7'd17,1'd0};
																	8'b11000111:tempr_conv<={7'd17,1'd1};
																	8'b11000110:tempr_conv<={7'd18,1'd0};
																	8'b11000101:tempr_conv<={7'd18,1'd1};
																	8'b11000100:tempr_conv<={7'd18,1'd1};
																	8'b11000011:tempr_conv<={7'd19,1'd0};
																	8'b11000010:tempr_conv<={7'd19,1'd1};
																	8'b11000001:tempr_conv<={7'd19,1'd1};
																	8'b11000000:tempr_conv<={7'd20,1'd0};
																	8'b10111111:tempr_conv<={7'd21,1'd0};
																	8'b10111110:tempr_conv<={7'd21,1'd1};
																	8'b10111101:tempr_conv<={7'd22,1'd0};
																	8'b10111100:tempr_conv<={7'd22,1'd1};
																	8'b10111011:tempr_conv<={7'd23,1'd0};
																	8'b10111010:tempr_conv<={7'd23,1'd1};
																	8'b10111001:tempr_conv<={7'd24,1'd0};
																	8'b10111000:tempr_conv<={7'd24,1'd1};
																	8'b10110111:tempr_conv<={7'd24,1'd1};
																	8'b10110110:tempr_conv<={7'd25,1'd0};
																	8'b10110101:tempr_conv<={7'd25,1'd1};
																	8'b10110100:tempr_conv<={7'd26,1'd0};
																	8'b10110011:tempr_conv<={7'd26,1'd1};
																	8'b10110010:tempr_conv<={7'd26,1'd1};
																	8'b10110001:tempr_conv<={7'd27,1'd0};
																	8'b10110000:tempr_conv<={7'd27,1'd1};
																	8'b10101111:tempr_conv<={7'd28,1'd0};
																	8'b10101110:tempr_conv<={7'd28,1'd1};
																	8'b10101101:tempr_conv<={7'd29,1'd0};
																	8'b10101100:tempr_conv<={7'd29,1'd1};
																	8'b10101011:tempr_conv<={7'd30,1'd0};
																	8'b10101010:tempr_conv<={7'd30,1'd1};
																	8'b10101001:tempr_conv<={7'd30,1'd1};
																	8'b10101000:tempr_conv<={7'd31,1'd0};
																	8'b10100111:tempr_conv<={7'd31,1'd1};
																	8'b10100110:tempr_conv<={7'd32,1'd0};
																	8'b10100101:tempr_conv<={7'd32,1'd1};
																	8'b10100100:tempr_conv<={7'd32,1'd1};
																	8'b10100011:tempr_conv<={7'd33,1'd0};
																	8'b10100010:tempr_conv<={7'd33,1'd1};
																	8'b10100001:tempr_conv<={7'd33,1'd1};
																	8'b10100000:tempr_conv<={7'd34,1'd0};
																	8'b10011111:tempr_conv<={7'd34,1'd1};
																	8'b10011110:tempr_conv<={7'd35,1'd0};
																	8'b10011101:tempr_conv<={7'd35,1'd1};
																	8'b10011100:tempr_conv<={7'd35,1'd1};
																	8'b10011011:tempr_conv<={7'd36,1'd0};
																	8'b10011010:tempr_conv<={7'd36,1'd1};
																	8'b10011001:tempr_conv<={7'd37,1'd0};
																	8'b10011000:tempr_conv<={7'd37,1'd1};
																	8'b10010111:tempr_conv<={7'd37,1'd1};
																	8'b10010110:tempr_conv<={7'd38,1'd0};
																	8'b10010101:tempr_conv<={7'd38,1'd1};
																	8'b10010100:tempr_conv<={7'd39,1'd0};
																	8'b10010011:tempr_conv<={7'd39,1'd1};
																	8'b10010010:tempr_conv<={7'd39,1'd1};
																	8'b10010001:tempr_conv<={7'd40,1'd0};
																	8'b10010000:tempr_conv<={7'd40,1'd1};
																	8'b10001111:tempr_conv<={7'd41,1'd0};
																	8'b10001110:tempr_conv<={7'd41,1'd1};
																	8'b10001101:tempr_conv<={7'd41,1'd1};
																	8'b10001100:tempr_conv<={7'd42,1'd0};
																	8'b10001011:tempr_conv<={7'd42,1'd1};
																	8'b10001010:tempr_conv<={7'd43,1'd0};
																	8'b10001001:tempr_conv<={7'd43,1'd1};
																	8'b10001000:tempr_conv<={7'd44,1'd0};
																	8'b10000111:tempr_conv<={7'd44,1'd1};
																	8'b10000110:tempr_conv<={7'd45,1'd0};
																	8'b10000101:tempr_conv<={7'd45,1'd1};
																	8'b10000100:tempr_conv<={7'd45,1'd1};
																	8'b10000011:tempr_conv<={7'd46,1'd0};
																	8'b10000010:tempr_conv<={7'd46,1'd1};
																	8'b10000001:tempr_conv<={7'd46,1'd1};
																	8'b10000000:tempr_conv<={7'd47,1'd0};
																	8'b01111111:tempr_conv<={7'd47,1'd1};
																	8'b01111110:tempr_conv<={7'd48,1'd0};
																	8'b01111101:tempr_conv<={7'd48,1'd1};
																	8'b01111100:tempr_conv<={7'd48,1'd1};
																	8'b01111011:tempr_conv<={7'd49,1'd0};
																	8'b01111010:tempr_conv<={7'd49,1'd1};
																	8'b01111001:tempr_conv<={7'd50,1'd0};
																	8'b01111000:tempr_conv<={7'd50,1'd1};
																	8'b01110111:tempr_conv<={7'd50,1'd1};
																	8'b01110110:tempr_conv<={7'd51,1'd0};
																	8'b01110101:tempr_conv<={7'd51,1'd1};
																	8'b01110100:tempr_conv<={7'd52,1'd0};
																	8'b01110011:tempr_conv<={7'd52,1'd1};
																	8'b01110010:tempr_conv<={7'd53,1'd0};
																	8'b01110001:tempr_conv<={7'd53,1'd1};
																	8'b01110000:tempr_conv<={7'd54,1'd0};
																	8'b01101111:tempr_conv<={7'd54,1'd1};
																	8'b01101110:tempr_conv<={7'd54,1'd1};
																	8'b01101101:tempr_conv<={7'd55,1'd0};
																	8'b01101100:tempr_conv<={7'd55,1'd1};
																	8'b01101011:tempr_conv<={7'd56,1'd0};
																	8'b01101010:tempr_conv<={7'd56,1'd1};
																	8'b01101001:tempr_conv<={7'd56,1'd1};
																	8'b01101000:tempr_conv<={7'd57,1'd0};
																	8'b01100111:tempr_conv<={7'd57,1'd1};
																	8'b01100110:tempr_conv<={7'd58,1'd0};
																	8'b01100101:tempr_conv<={7'd58,1'd1};
																	8'b01100100:tempr_conv<={7'd59,1'd0};
																	8'b01100011:tempr_conv<={7'd59,1'd1};
																	8'b01100010:tempr_conv<={7'd60,1'd0};
																	8'b01100001:tempr_conv<={7'd60,1'd1};
																	8'b01100000:tempr_conv<={7'd61,1'd0};
																	8'b01011111:tempr_conv<={7'd61,1'd1};
																	8'b01011110:tempr_conv<={7'd62,1'd0};
																	8'b01011101:tempr_conv<={7'd62,1'd1};
																	8'b01011100:tempr_conv<={7'd62,1'd1};
																	8'b01011011:tempr_conv<={7'd63,1'd0};
																	8'b01011010:tempr_conv<={7'd63,1'd1};
																	8'b01011001:tempr_conv<={7'd64,1'd0};
																	8'b01011000:tempr_conv<={7'd64,1'd1};
																	8'b01010111:tempr_conv<={7'd65,1'd0};
																	8'b01010110:tempr_conv<={7'd65,1'd1};
																	8'b01010101:tempr_conv<={7'd66,1'd0};
																	8'b01010100:tempr_conv<={7'd66,1'd1};
																	8'b01010011:tempr_conv<={7'd67,1'd0};
																	8'b01010010:tempr_conv<={7'd67,1'd1};
																	8'b01010001:tempr_conv<={7'd68,1'd0};
																	8'b01010000:tempr_conv<={7'd68,1'd1};
																	8'b01001111:tempr_conv<={7'd69,1'd0};
																	8'b01001110:tempr_conv<={7'd69,1'd1};
																	8'b01001101:tempr_conv<={7'd70,1'd0};
																	8'b01001100:tempr_conv<={7'd70,1'd1};
																	8'b01001011:tempr_conv<={7'd71,1'd0};
																	8'b01001010:tempr_conv<={7'd71,1'd1};
																	8'b01001001:tempr_conv<={7'd72,1'd0};
																	8'b01001000:tempr_conv<={7'd73,1'd0};
																	8'b01000111:tempr_conv<={7'd74,1'd0};
																	8'b01000110:tempr_conv<={7'd74,1'd1};
																	8'b01000101:tempr_conv<={7'd75,1'd0};
																	8'b01000100:tempr_conv<={7'd75,1'd1};
																	8'b01000011:tempr_conv<={7'd76,1'd0};
																	8'b01000010:tempr_conv<={7'd77,1'd0};
																	8'b01000001:tempr_conv<={7'd77,1'd1};
																	8'b01000000:tempr_conv<={7'd78,1'd0};
																	8'b00111111:tempr_conv<={7'd79,1'd0};
																	8'b00111110:tempr_conv<={7'd79,1'd1};
																	8'b00111101:tempr_conv<={7'd80,1'd0};
																	8'b00111100:tempr_conv<={7'd80,1'd1};
																	8'b00111011:tempr_conv<={7'd81,1'd0};
																	8'b00111010:tempr_conv<={7'd82,1'd0};
																	8'b00111001:tempr_conv<={7'd83,1'd0};
																	8'b00111000:tempr_conv<={7'd84,1'd0};
																	8'b00110111:tempr_conv<={7'd84,1'd1};
																	8'b00110101:tempr_conv<={7'd85,1'd0};
																	8'b00110100:tempr_conv<={7'd86,1'd0};
																	8'b00110100:tempr_conv<={7'd87,1'd0};
																	8'b00110011:tempr_conv<={7'd87,1'd1};
																	8'b00110010:tempr_conv<={7'd88,1'd0};
																	8'b00110001:tempr_conv<={7'd89,1'd0};
																	8'b00110000:tempr_conv<={7'd90,1'd0};
																	8'b00101111:tempr_conv<={7'd91,1'd0};
																	8'b00101110:tempr_conv<={7'd91,1'd1};
																	8'b00101101:tempr_conv<={7'd92,1'd0};
																	8'b00101100:tempr_conv<={7'd93,1'd0};
																	8'b00101011:tempr_conv<={7'd94,1'd0};
																	8'b00101010:tempr_conv<={7'd95,1'd0};
																	8'b00101001:tempr_conv<={7'd96,1'd0};
																	8'b00101000:tempr_conv<={7'd97,1'd0};
																	8'b00100111:tempr_conv<={7'd98,1'd0};
																	8'b00100110:tempr_conv<={7'd99,1'd0};
																	8'b00100101:tempr_conv<={7'd99,1'd1};
																	8'b00100100:tempr_conv<={7'd100,1'd0};
																										
														default:		tempr_conv	<=	8'd0;					
																							
														endcase									
												
										
										end
										end				
		end

		else if ( TM_Prf_i && !Prf_dly && !ADC_clk1 && ADC_clk2 )
		begin
						
								counter_tmp<=0;
								Add_var1<=8'b0;								
								add_sum_buff<=20'b0;
								pwr_adder_en<=1;
							
						
						
		end
		else if ( TM_Prf_i && Prf_dly && !ADC_clk1 && ADC_clk2 )
		begin
							counter_tmp<=0;	
							pwr_adder_en<=1;
							Add_var1<=TM_Adc_Data_i;	
							add_sum_buff<=add_sum;
							counter_pwr<=counter_pwr+1;
							
							
		end 
		
		
	end


//--------------------------------------------------------------------------------				
// TEMPERATURE RANGE DECODING                                                                                                                
//--------------------------------------------------------------------------------				
always@(posedge GLBL_Clk_i)
begin
	if(!GLBL_Reset_b_i)
	I3_Therm_Rng_o <= 3'b000;													// =< 25°C
	else if(I3_Temp_o[7:1] <= 7'd15)
	I3_Therm_Rng_o <= 3'b000;	
	else if(I3_Temp_o[7:1] <= 7'd35)											// =< 35°C
	I3_Therm_Rng_o <= 3'b001;	                                                      
	else if(I3_Temp_o[7:1] <= 7'd45)											// =< 45°C
	I3_Therm_Rng_o <= 3'b010;	                                                      
	else if(I3_Temp_o[7:1] <= 7'd55)											// =< 55°C
	I3_Therm_Rng_o <= 3'b011;	                                                      
	else if(I3_Temp_o[7:1] <= 7'd65)											// =< 65°C
	I3_Therm_Rng_o <= 3'b100;	                                                      
	else if(I3_Temp_o[7:1] <= 7'd75)											// =< 75°C
	I3_Therm_Rng_o <= 3'b101;	                                                      
	else if(I3_Temp_o[7:1] <= 7'd85)											// =< 85°C
	I3_Therm_Rng_o <= 3'b110;	
	else if(I3_Temp_o[7:1] <= 7'd95)											// =< 95°C
	I3_Therm_Rng_o <= 3'b111;	
	else																		// > 95°C
	I3_Therm_Rng_o <= 3'b111;	
	
	
	
end

//always@(negedge ADC_Clk_i)
//begin
//if(!GLBL_Reset_b_i)
//
//else if(Prf_dly)
//
//end 
//end 
endmodule
