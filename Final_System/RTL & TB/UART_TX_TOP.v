module UART_TX_TOP #(parameter WIDTH_TOP = 8)
(
 input                       clk,  
 input                       rst, 
 input      [WIDTH_TOP-1:0]    P_DATA,
 input                       data_valid,
 input                       PAR_EN,
 input                       PAR_TYP, 
 output                      busy,
 output                      TX_OUT
);

wire    par_bit,ser_data, ser_en, ser_done; 
wire  [1:0] mux_sel;            

mux U_mux (
.TX_OUT(TX_OUT),
.par_bit(par_bit),
.ser_data(ser_data),
.mux_sel(mux_sel)       
);


parity_calc U_parity (
.clk(clk),
.rst(rst),
.PAR_TYP(PAR_TYP),
.PAR_EN(PAR_EN),
.data_valid(data_valid),
.P_DATA(P_DATA),
.busy(busy),    
.par_bit(par_bit)   
);

serializer U_serializer (
.clk(clk),
.rst(rst),
.ser_en(ser_en),
.data_valid(data_valid),
.P_DATA(P_DATA),    
.ser_data(ser_data),
.busy(busy),
.ser_done(ser_done)    
);

FSM U_FSM (
.clk(clk),
.rst(rst),
.ser_en(ser_en),
.PAR_EN(PAR_EN),
.data_valid(data_valid),    
.ser_done(ser_done),
.busy(busy),
.mux_sel(mux_sel)       
);

 
endmodule