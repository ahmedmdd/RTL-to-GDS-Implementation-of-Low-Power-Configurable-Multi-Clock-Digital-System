module stop_check (
 input                            clk,  
 input                            rst, 
 input                            stp_chk_en, 
 input                            sampled_bit,
 input             [5:0]          edge_cnt,
 input             [5:0]          prescale,
 output reg                       stp_err
 );  

 wire [4:0]      half;
 assign half = prescale >> 1 ;

 always @(posedge clk or negedge rst) begin
     if (!rst) begin
         stp_err <= 1'b0;
     end
     else if (stp_chk_en && (edge_cnt == half + 2)) begin
           stp_err <= !sampled_bit;    
        end
 end
endmodule