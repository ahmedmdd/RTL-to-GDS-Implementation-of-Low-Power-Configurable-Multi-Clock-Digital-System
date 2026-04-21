module deserializer #(parameter Data_wd = 8)
(
 input                            clk,    
 input                            rst, 
 input                            deser_en,
 input                            sampled_bit,
 input           [5:0]            prescale,
 input           [5:0]            edge_cnt,
 output reg      [Data_wd-1:0]     P_DATA	
);

wire valid_data;
assign valid_data = (edge_cnt == prescale - 1)? 1'b1 : 1'b0 ;

always @(posedge clk or negedge rst) begin
	if(~rst) begin
		P_DATA <= 'b0;
	end 
	else if (deser_en && valid_data ) begin
		P_DATA <= {sampled_bit,P_DATA[7:1]};
	end
end
endmodule 