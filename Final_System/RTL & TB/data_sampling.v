module data_sampling  
(
 input                                  clk,     
 input                                  rst, 
 input                                  dat_samp_en,
 input                                  RX_IN, 
 input                [5:0]             prescale,
 input                [5:0]             edge_cnt,
 output      reg                       sampled_bit
); 

 wire [4:0]      half;
 reg  [1:0]      samples_reg;
 assign half = prescale >> 1 ;

always @(posedge clk or negedge rst) begin
	if(!rst) begin
		sampled_bit <= 1'b0;
        samples_reg <= 'b0;
	  end
	else if(dat_samp_en) begin
	     if (edge_cnt == half - 1) begin
         samples_reg [0] <= RX_IN;
       end
       else if (edge_cnt == half) begin
         samples_reg [1] <= RX_IN;
       end
      else if (edge_cnt == half + 1) begin
         case ({RX_IN, samples_reg})
        3'b111 : begin
               sampled_bit <= 1'b1;
              end

        3'b110 : begin
               sampled_bit <= 1'b1;
              end  

        3'b101 : begin
               sampled_bit <= 1'b1;
              end

        3'b011 : begin
               sampled_bit <= 1'b1;
              end
        default : begin
           sampled_bit <= 1'b0;
              end      
       endcase
       end  
    end
    else begin
      samples_reg <= 'b0;
      sampled_bit <= 1'b0;
    end
 end


endmodule 