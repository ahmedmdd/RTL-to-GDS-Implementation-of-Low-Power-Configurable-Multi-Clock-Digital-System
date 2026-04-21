module pulse_gen (
 input                             clk,  
 input                             rst,  
 input                             LVL_SIG, 
 output                            PULSE_SIG 
 );


reg                          reg1_bus ;
reg                          reg2_bus;


// pulse generator
always @(posedge clk or negedge rst) begin
    if (!rst) begin
      reg1_bus <= 1'b0;
      reg2_bus <= 1'b0;
    end
    else  begin
       reg1_bus <= LVL_SIG;
       reg2_bus <= reg1_bus; 
    end
end

assign PULSE_SIG = ~reg2_bus && reg1_bus ;

endmodule