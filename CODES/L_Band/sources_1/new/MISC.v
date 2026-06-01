`timescale 1ns / 1ps

module	MISC	(
				// Inputs
				GLBL_Clk_i,			
				GLBL_Reset_b_i,	
				I0_Busy_i,
				I2_Busy_i,
				I2_Chksum_Err_i,
				I2_Invalid_Data_i,
				I4_Excess_Temp_i,	
				I5_Flash_Suc_i,		
				I5_Flash_Fail_i,
				I6_Excess_Duty_i,				
				
				// Outputs
				TM_Led_Busy_o,		
				TM_Led_Error_o,		
	         TM_Led_Alert_o,		
	         TM_Lvds32_En_o,		
	         TM_Lvds31_En_o,	
				TM_xo_en_dis					
				);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input			GLBL_Clk_i;	
input			GLBL_Reset_b_i;	
input			I0_Busy_i;
input       I2_Busy_i;
input			I2_Chksum_Err_i;
input			I2_Invalid_Data_i;
input			I4_Excess_Temp_i;
input			I5_Flash_Suc_i;
input			I5_Flash_Fail_i;
input			I6_Excess_Duty_i;

//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output	reg		TM_Led_Busy_o;
output	reg		TM_Led_Error_o;
output				TM_Led_Alert_o;
output				TM_Lvds32_En_o;
output				TM_Lvds31_En_o;
output				TM_xo_en_dis;
//--------------------------------------------------------------------------------				
// 	SIGNALS
//--------------------------------------------------------------------------------				
reg				St_led;
reg		[24:0]	Cnt_Busy;

(* MARK_DEBUG = "TRUE" *) wire I5_Flash_Fail_i,I2_Chksum_Err_i,I6_Excess_Duty_i,I2_Invalid_Data_i,GLBL_Reset_b_i,I4_Excess_Temp_i;

//--------------------------------------------------------------------------------				
// CONTINUOUS ASSIGNMENTS
//--------------------------------------------------------------------------------		
assign TM_xo_en_dis 	 = 1;		
assign TM_Lvds32_En_o = 1;
assign TM_Lvds31_En_o = 1;
assign TM_Led_Alert_o = (!GLBL_Reset_b_i)? 1'b0 : I4_Excess_Temp_i;

//--------------------------------------------------------------------------------				
// LOGIC
//--------------------------------------------------------------------------------		
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
		Cnt_Busy      <= 0;
		St_led        <= 0;
		TM_Led_Busy_o <= 0;
	end
	
	else 
	begin
		case(St_led)
		
			0	:	if(!I0_Busy_i | I2_Busy_i)
					begin
						St_led        <= 1;
						Cnt_Busy      <= 0;
						TM_Led_Busy_o <= 0;
					end
					
					else
					begin
						St_led        <= 0;
						Cnt_Busy      <= 0;
						TM_Led_Busy_o <= 0;
					end
					
			1	:	if(Cnt_Busy < 25000000)
					begin
						Cnt_Busy      <= Cnt_Busy + 1'b1;
						TM_Led_Busy_o <= 1;
						St_led        <= 1;
					end
					
					else
					begin
						Cnt_Busy      <= 0;
						TM_Led_Busy_o <= 0;
						St_led        <= 0;
					end
					
			default	:	begin
							Cnt_Busy      <= 0;
							TM_Led_Busy_o <= 0;
							St_led        <= 0;
						end
						
		endcase
	end
end
		
always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	TM_Led_Error_o <= 0;
	
	else if(I5_Flash_Fail_i | I2_Chksum_Err_i | I6_Excess_Duty_i | I2_Invalid_Data_i)
	TM_Led_Error_o <= 1;
	
	else if(I5_Flash_Suc_i | !I6_Excess_Duty_i | !I2_Chksum_Err_i | !I2_Invalid_Data_i)
	TM_Led_Error_o <= 0;
			
	else
	TM_Led_Error_o <= TM_Led_Error_o;
end

endmodule
