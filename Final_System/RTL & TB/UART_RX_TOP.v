module UART_RX_TOP
(
 input                       clk,  
 input                       rst, 
 input      [5:0]            prescale,
 input                       PAR_EN,
 input                       PAR_TYP,
 input                       RX_IN, 
 output                      data_valid,
 output                      stp_err,
 output                      par_err,
 output     [7:0]            P_DATA
);

wire    strt_glitch,  edge_bit_enable,dat_samp_en,par_chk_en,
        strt_chk_en,stp_chk_en, sampled_bit, deser_en; 

wire  [3:0] bit_cnt;  
wire  [5:0] edge_cnt;           

stop_check U_STOP (
.clk(clk),
.rst(rst),
.stp_chk_en(stp_chk_en),
.sampled_bit(sampled_bit),
.prescale(prescale),
.edge_cnt(edge_cnt), 
.stp_err(stp_err)       
);


data_sampling U_D_SAMP (
.clk(clk),
.rst(rst),
.dat_samp_en(dat_samp_en),
.RX_IN(RX_IN),
.prescale(prescale),
.edge_cnt(edge_cnt),   
.sampled_bit(sampled_bit)   
);

deserializer U_DES (
.clk(clk),
.rst(rst),
.deser_en(deser_en),
.sampled_bit(sampled_bit),
.prescale(prescale),
.edge_cnt(edge_cnt),
.P_DATA(P_DATA)   
);

edge_bit_counter U_COUNTER (
.clk(clk),
.rst(rst),
.edge_bit_enable(edge_bit_enable),
.prescale(prescale),
.bit_cnt(bit_cnt),
.edge_cnt(edge_cnt)   
);

parity_check U_PARR (
.clk(clk),
.rst(rst),
.PAR_TYP(PAR_TYP),
.par_chk_en(par_chk_en),
.sampled_bit(sampled_bit),
.P_DATA(P_DATA),
.prescale(prescale),
.edge_cnt(edge_cnt), 
.par_err(par_err)   
);

strt_check U_START (
.clk(clk),
.rst(rst),
.strt_chk_en(strt_chk_en),
.sampled_bit(sampled_bit),
.prescale(prescale),
.edge_cnt(edge_cnt), 
.strt_glitch(strt_glitch)   
);

UART_RX_FSM U_FSM (
.clk(clk),
.rst(rst),
.RX_IN(RX_IN),
.PAR_EN(PAR_EN),
.data_valid(data_valid),    
.par_err(par_err),
.stp_err(stp_err),
.strt_glitch(strt_glitch),
.bit_cnt(bit_cnt),
.edge_bit_enable(edge_bit_enable),
.dat_samp_en(dat_samp_en),
.par_chk_en(par_chk_en),
.strt_chk_en(strt_chk_en),  
.stp_chk_en(stp_chk_en), 
.deser_en(deser_en)
);

 
endmodule
