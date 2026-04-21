module SYS_TOP 
(
 input   wire                          RST_N,
 input   wire                          UART_CLK,
 input   wire                          REF_CLK,
 input   wire                          UART_RX_IN,
 output  wire                          UART_TX_O,
 output  wire                          parity_error,
 output  wire                          framing_error
);

wire REF_RST_N, UART_RST_N;
wire ALU_CLK_EN, ALU_EN;
wire ALU_CLK, TX_CLK, RX_CLK;

wire [3:0] ALU_FUN;
wire [15:0] ALU_OUT;

wire ALU_OUT_VALID;
wire RdEn, WrEn, RdData_Valid;

wire [3:0] REG_FILE_ADDR;
wire [7:0] RX_P_DATA, SYNC_RX_P_DATA, TX_UNSYNC_DATA, TX_SYNC_DATA ,RdData, WrData;
wire [7:0] A_ALU, B_ALU, UART_CONFIG, TX_DIV_RATIO, RX_DIV_RATIO;

wire RX_VALID, SYNC_RX_VALID;
wire W_INC,TX_V,RD_INC;
wire FIFO_FULL, FIFO_EMPTY;


///********************************************************///
//////////////////// Reset synchronizers /////////////////////
///********************************************************///
RST_SYNC u_rst_uart(
.clk(UART_CLK),  
.rst(RST_N),                 
.SYNC_RST(UART_RST_N)
 );

RST_SYNC u_rst_ref(
.clk(REF_CLK),  
.rst(RST_N),                 
.SYNC_RST(REF_RST_N)
 );
///********************************************************///
///////////////////// Data Synchronizers /////////////////////
///********************************************************///
DATA_SYNC u_data(
.clk(REF_CLK),  
.rst(REF_RST_N),                 
.bus_enable(RX_VALID),
.Unsync_bus(RX_P_DATA),
.enable_pulse(SYNC_RX_VALID),
.sync_bus(SYNC_RX_P_DATA)
 );
///********************************************************///
///////////////////////// Async FIFO /////////////////////////
///********************************************************///
fifo_TOP u_fifodata(
.w_clk(REF_CLK),  
.w_rst_n(REF_RST_N),                 
.w_inc(W_INC),
.r_clk(TX_CLK),
.r_rst_n(UART_RST_N),
.r_inc(RD_INC),
.WR_Data(TX_UNSYNC_DATA),
.Full(FIFO_FULL),
.Empty(FIFO_EMPTY),
.RD_Data(TX_SYNC_DATA)
 );

///********************************************************///
//////////////////////// Pulse Generator /////////////////////
///********************************************************///
pulse_gen u_pulse(
.clk(TX_CLK),  
.rst(UART_RST_N),                 
.LVL_SIG(TX_V),
.PULSE_SIG(RD_INC)
 );
///********************************************************///
//////////// Clock Divider for UART_TX Clock /////////////////
///********************************************************///
ClkDiv u_clk_div_tx(
.i_ref_clk(UART_CLK),  
.i_rst_n(UART_RST_N),                 
.i_clk_en(1'b1),
.i_div_ratio(TX_DIV_RATIO),
.o_div_clk(TX_CLK)
 );
///********************************************************///
/////////////////////// Custom Mux Clock /////////////////////
///********************************************************///
clk_div_mux u_clk_div_mux(
.in(UART_CONFIG[7:2]),  
.out(RX_DIV_RATIO)
 );
///********************************************************///
//////////// Clock Divider for UART_RX Clock /////////////////
///********************************************************///
ClkDiv u_clk_div_rx(
.i_ref_clk(UART_CLK),  
.i_rst_n(UART_RST_N),                 
.i_clk_en(1'b1),
.i_div_ratio(RX_DIV_RATIO),
.o_div_clk(RX_CLK)
 );
///********************************************************///
/////////////////////////// UART /////////////////////////////
///********************************************************///
UART_TOP u_UART(
.TX_CLK(TX_CLK),  
.RX_CLK(RX_CLK),                 
.RST(UART_RST_N),
.prescale(UART_CONFIG[7:2]),
.PAR_EN(UART_CONFIG[0]),
.PAR_TYP(UART_CONFIG[1]),
.TX_IN_P(TX_SYNC_DATA),
.TX_IN_V(!FIFO_EMPTY),
.RX_IN_S(UART_RX_IN),
.TX_OUT_V(TX_V),
.RX_OUT_V(RX_VALID),
.Parity_error(parity_error),
.Framing_error(framing_error),
.RX_OUT_P(RX_P_DATA),
.TX_OUT_S(UART_TX_O)
 );
///********************************************************///
//////////////////// System Controller ///////////////////////
///********************************************************///
SYS_CTRL CONTROL (
	.clk          (REF_CLK),
	.rst          (REF_RST_N),
	.OUT_VALID    (ALU_OUT_VALID),
	.ALU_OUT      (ALU_OUT),
	.RdData_Valid (RdData_Valid),
	.RdData       (RdData),
	.RX_D_VLD     (SYNC_RX_VALID),
	.RX_P_Data    (SYNC_RX_P_DATA),
	.FIFO_FULL    (FIFO_FULL),
	.CLKgate_EN   (ALU_CLK_EN),
	.ALU_EN       (ALU_EN),
	.ALU_FUN      (ALU_FUN),
	.RdEn         (RdEn),
	.WrEn         (WrEn),
	.WrData       (WrData),
	.Address      (REG_FILE_ADDR),
	.TX_D_Valid   (W_INC),
	.TX_P_Data    (TX_UNSYNC_DATA)
);

///********************************************************///
/////////////////////// Register File ////////////////////////
///********************************************************///
 Register_File u_RF(
.WrEn(WrEn),  
.RdEn(RdEn),                 
.clk(REF_CLK),
.rst(REF_RST_N),
.Address(REG_FILE_ADDR),
.WrData(WrData),
.RdData_valid(RdData_Valid),
.RdData(RdData),
.REG0(A_ALU),
.REG1(B_ALU),
.REG2(UART_CONFIG),
.REG3(TX_DIV_RATIO)
 );
///********************************************************///
//////////////////////////// ALU /////////////////////////////
///********************************************************///
 ALU u_alu(                
.clk(ALU_CLK),
.rst(REF_RST_N),
.enable(ALU_EN),
.A(A_ALU),
.B(B_ALU),
.ALU_FUN(ALU_FUN),
.OUT_valid(ALU_OUT_VALID),
.ALU_OUT(ALU_OUT)
 );
///********************************************************///
///////////////////////// Clock Gating ///////////////////////
///********************************************************///
clk_gate u_clk_gate(
.CLK(REF_CLK),  
.CLK_EN(ALU_CLK_EN),                 
.GATED_CLK(ALU_CLK)
 );

endmodule
 
