module parity_calc #(parameter Data_wd = 8)
(
 input                            clk,  
 input                            rst, 
 input                            PAR_TYP,
 input                            PAR_EN,
 input                            data_valid,
 input                            busy,
 input          [Data_wd-1:0]      P_DATA,                   
 output reg                       par_bit
 );

 reg [Data_wd-1:0] data ;

 always @(posedge clk or negedge rst) begin
 	if (!rst) begin
 		par_bit <= 1'b0;
 		data    <= 8'b0;	
 	end

 	else if (data_valid && !busy ) begin
		data <= P_DATA;
	end

 	else if (PAR_EN) begin
 		case(PAR_TYP)
 	1'b0 : begin
 		par_bit <= ^data;
 	    end
 	1'b1 : begin
 	    par_bit <= ~^data;
 	    end
     endcase
 	end
 end
endmodule