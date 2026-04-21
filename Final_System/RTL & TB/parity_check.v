module parity_check #(parameter Data_wd = 8)
 (
 input                            clk,  
 input                            rst,
 input                            PAR_TYP, 
 input                            par_chk_en, 
 input                            sampled_bit,
 input         [Data_wd-1:0]       P_DATA,
 input             [5:0]          edge_cnt,
 input             [5:0]          prescale,
 output reg                       par_err
 );

  wire [4:0]      half;
  assign half = prescale >> 1 ;

 always @(posedge clk or negedge rst) begin
     if (!rst) begin
         par_err <= 1'b0;
     end
     else if (par_chk_en && (edge_cnt == half + 2)) begin
         case(PAR_TYP)
             1'b0 : begin
                   if (sampled_bit == ^P_DATA) begin
                       par_err <= 1'b0;
                   end
                   else begin
                       par_err <= 1'b1; 
                   end
                 end
             1'b1 : begin
                    if (sampled_bit == ~^P_DATA) begin
                       par_err <= 1'b0;
                   end
                   else begin
                       par_err <= 1'b1; 
                   end
                 end
           endcase  
        end
 end
endmodule