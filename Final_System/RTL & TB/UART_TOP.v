module UART_TOP
(
 input                       TX_CLK,  
 input                       RX_CLK,
 input                       RST, 
 input      [5:0]            prescale,
 input                       PAR_EN,
 input                       PAR_TYP,
 input      [7:0]            TX_IN_P, 
 input                       TX_IN_V,
 input                       RX_IN_S,
 output                      TX_OUT_S,
 output                      TX_OUT_V,
 output                      RX_OUT_V,
 output                      Parity_error,
 output                      Framing_error,
 output     [7:0]            RX_OUT_P
);



UART_TX_TOP U_uart_tx (
.clk(TX_CLK),
.rst(RST),
.data_valid(TX_IN_V),
.P_DATA(TX_IN_P),
.PAR_EN(PAR_EN),    
.PAR_TYP(PAR_TYP),
.busy(TX_OUT_V), 
.TX_OUT(TX_OUT_S)
);


UART_RX_TOP U_uart_rx (
.clk(RX_CLK),
.rst(RST),
.RX_IN(RX_IN_S),
.PAR_EN(PAR_EN),    
.PAR_TYP(PAR_TYP),
.data_valid(RX_OUT_V), 
.P_DATA(RX_OUT_P),
.prescale(prescale),
.stp_err(Framing_error),
.par_err(Parity_error)
);

 
endmodule