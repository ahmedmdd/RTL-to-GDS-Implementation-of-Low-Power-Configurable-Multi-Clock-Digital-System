module RST_SYNC(
 input                            clk,  
 input                            rst,                 
 output wire                      SYNC_RST
 );
  
  reg       D1 , D2; 
always @(posedge clk or negedge rst) begin
    if (!rst) begin
        D1 <= 1'b0;
        D2 <= 1'b0;
    end
    else  begin
      D1 <= 1'b1 ;
      D2 <= D1;
    end
end

assign SYNC_RST = D2 ;


endmodule