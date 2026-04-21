module clk_div_mux #(parameter width = 8)
(
 input                [5:0]                      in,  
 output  reg          [width-1:0]                 out 
 );

always @(*) begin
   case(in)
   6'b100000 : begin
              out = 1;
            end
   6'b010000 : begin
              out = 2;
            end
   6'b001000 : begin
              out = 4;
            end
    6'b000100 : begin
              out = 8;
              end
    default : begin
              out = 1;          
            end
  endcase 
end




endmodule