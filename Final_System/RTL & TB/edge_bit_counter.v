module edge_bit_counter  
(
 input                                  clk,     
 input                                  rst, 
 input                                  edge_bit_enable,  
 input                [5:0]             prescale,
 output      reg      [3:0]             bit_cnt,
 output      reg      [5:0]             edge_cnt
); 

always @(posedge clk or negedge rst) begin
	if(!rst) begin
		bit_cnt <= 'b0;
		edge_cnt <= 'b1;
	end
	else if(edge_bit_enable) begin
        if (edge_cnt == prescale - 1) begin
        	bit_cnt <= bit_cnt + 1'b1;
        	edge_cnt <= 'b0;
        end
        else begin
          edge_cnt <= edge_cnt + 1'b1;
        end
      end
        
        else begin
        	edge_cnt <= 'b1;
        	bit_cnt  <= 'b0;
        end
 end


endmodule 