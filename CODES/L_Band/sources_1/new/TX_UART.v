`timescale 1ns / 1ps
// Baud_cnt 217	-> 115200, 98 -> 256000, 25 -> 1Mbps

module 	TX_UART	#
				(
				parameter [12:0] Baud_cnt = 24  //CHNGED TO 24 FROM 25
				)
				(
				// Inputs
				GLBL_Clk_i,		
				GLBL_Reset_b_i,						
				I6_Prl_data_i,		
				I6_Wr_en_i,		
				
				// Outputs;
				TM_Sdo_o,		
				I6_Txrdy_o,
				clk_1M,
				ADC_Clk
				);

//--------------------------------------------------------------------------------				
// INPUTS
//--------------------------------------------------------------------------------				
input				GLBL_Clk_i;		
input				GLBL_Reset_b_i;
input		[7:0] I6_Prl_data_i;	
input				I6_Wr_en_i;	

//--------------------------------------------------------------------------------				
// OUTPUTS
//--------------------------------------------------------------------------------				
output				TM_Sdo_o;
output          	I6_Txrdy_o;
output      reg   clk_1M;
output      reg   ADC_Clk;
//--------------------------------------------------------------------------------				
// OUTPUTS REGISTERED
//--------------------------------------------------------------------------------				
reg					TM_Sdo_o;
reg             	I6_Txrdy_o;

//--------------------------------------------------------------------------------				
// SIGNALS
//--------------------------------------------------------------------------------				
reg					state;
reg            	wr_en;
reg   		[3:0]	shift_cnt;
reg   		[7:0]	tsr;
reg   		[7:0]	thr;
reg         		state1;
reg         		state2;
reg			[12:0]count;
reg			[12:0]count1;
reg					Baud_Clk;	
reg					ADC_Clk1;	

//--------------------------------------------------------------------------------				
// PARAMETERS DECLARATION
//--------------------------------------------------------------------------------				
parameter	[0:0]	start	= 0;
parameter	[0:0]	buffer= 1;

//--------------------------------------------------------------------------------				
// GENERATION OF BAUD CLOCK
//--------------------------------------------------------------------------------		
//tapping  50mhz
always@(posedge GLBL_Clk_i )
begin
    if(!GLBL_Reset_b_i)
	begin
	    count    <= 0;
		Baud_Clk <= 0;
	end
	 
	else if(count < 24)
    begin
	    count    <= count + 1'b1;
		Baud_Clk <= Baud_Clk;
	end
	 
	else
	begin
	    count    <= 0;
	    Baud_Clk <= ~Baud_Clk;
		 clk_1M  <=Baud_Clk;	
	
	end
end


always@(posedge GLBL_Clk_i )
begin
    if(!GLBL_Reset_b_i)
	begin
	    count1    <= 0;
		ADC_Clk1 <= 0;
	end
	 
	else if(count1 < 4)
    begin
	    count1    <= count1 + 1'b1;
		ADC_Clk1 <= ADC_Clk1;
	end
	 
	else
	begin
	    count1    <= 0;
	    ADC_Clk1 <= ~ADC_Clk1;
		ADC_Clk  <=ADC_Clk1;	
	
	end
end


always@(posedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
	    state1 <= 0;
	    state2 <= 0;
    end
	  
	else 
    begin
        state1 <= state;
	    state2 <= state1;
	end
end

//--------------------------------------------------------------------------------				
// Capturing the Write interrupt
//--------------------------------------------------------------------------------				
always@(negedge GLBL_Clk_i)
begin
    if(!GLBL_Reset_b_i)
	begin
	    thr   <= 0;
	    wr_en <= 0;
	end
	 
	else if(I6_Wr_en_i)
	begin
	    thr   <= I6_Prl_data_i;
		wr_en <= 1;
	end
	 
	else if(!state1 && state2)
	wr_en <= 0;
	 
//	else
//	wr_en <= wr_en;
end

//--------------------------------------------------------------------------------				
// TRANSMITTER STATE MACHINE
//--------------------------------------------------------------------------------				
always@(posedge Baud_Clk)
begin
    if(!GLBL_Reset_b_i)
	begin
	   I6_Txrdy_o = 1;
		state      = 0;
		tsr        = 0;
      shift_cnt  = 0;	 
		TM_Sdo_o   = 1;
	
	end
	 
	 else 
	 begin
	     case(state)
				start 	: 	if(wr_en)
							begin
								TM_Sdo_o   = 1'b0;								// Start bit.
								shift_cnt  = 0;
								state      = buffer;
								tsr        = thr;
								I6_Txrdy_o = 0;
							end
						  
							else
							begin
								TM_Sdo_o   = 1'b1;
								shift_cnt  = 0;
								state      = start;
								tsr        = 0;
								I6_Txrdy_o = 1;
							end
						  
				buffer 	: 	if(wr_en)
								begin
								if(shift_cnt < 8)				// Data transfer.
								begin
								    TM_Sdo_o  = tsr[shift_cnt];
									shift_cnt = shift_cnt + 1'b1;
									state     = buffer;
								end
								
								else
								begin
									shift_cnt  = 0;
									tsr        = 0;
									TM_Sdo_o   = 1'b1;		// Stop bit.
									I6_Txrdy_o = 0;
								    state      = start;
								end
							end
						  
				default : 	begin
								state = start;
								shift_cnt = 0;
								tsr = 0;
								TM_Sdo_o = 1;
								I6_Txrdy_o = 1;
							end
								
		  endcase
	 end
end						  
	 

endmodule
