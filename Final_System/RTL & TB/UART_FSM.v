module UART_RX_FSM(
 input                            clk,  
 input                            rst, 
 input                            RX_IN,
 input                            PAR_EN, 
 input                            par_err,
 input                            stp_err,
 input                            strt_glitch,
 input        [3:0]               bit_cnt,

 output reg                       edge_bit_enable,
 output reg                       dat_samp_en,
 output reg                       par_chk_en,
 output reg                       strt_chk_en,
 output reg                       stp_chk_en,
 output reg                       deser_en,
 output reg                       data_valid
 
 );

parameter [2:0]  IDLE  =  3'b000,
                 START =  3'b001,
                 SER   =  3'b011,
                 PAR   =  3'b010,
                 STOP  =  3'b110,
                 DATA_CHK = 3'b111;
            
reg [2:0]  current_state, next_state ;

 always @(posedge clk or negedge rst)
 begin
  if(!rst)
   begin
     current_state <= IDLE ;
   end
  else
   begin
     current_state <= next_state ;
   end
 end

always @(*) 
   begin
    case(current_state)
    IDLE : begin
           if (RX_IN == 1'b0) begin
              next_state = START;
           end
           else begin
               next_state = IDLE;
           end

           end
    START : begin
            if (bit_cnt == 1) begin
            if (!strt_glitch) begin
                next_state = SER;
            end
            else begin
                next_state = IDLE;
            end 
        end
            else begin
                next_state = START;
            end
          end

    SER : begin
           if (bit_cnt == 9 ) begin
           if (PAR_EN) begin
               next_state = PAR;
           end
           else  begin
              next_state = STOP;
           end
         end

           else begin
               next_state = SER;
           end
         end

    PAR : begin
          if (bit_cnt == 10) begin
             next_state = STOP;
          end
          else begin
             next_state = PAR; 
          end
        end 

    STOP : begin
           if (((bit_cnt == 10) && !PAR_EN) || bit_cnt == 11 ) begin 
               next_state = DATA_CHK;
           end
           else begin
               next_state = STOP;
           end
        end       

    DATA_CHK : begin
          if (RX_IN == 1'b0) begin
             next_state = START;
          end
          else begin
             next_state = IDLE; 
          end
        end 

    default : begin 
                next_state = IDLE ;
              end
      endcase
   end


 always @(*) 
   begin
     edge_bit_enable = 1'b0; dat_samp_en = 1'b0; par_chk_en = 1'b0;
     strt_chk_en = 1'b0; stp_chk_en = 1'b0; deser_en= 1'b0; 
     data_valid = 1'b0;

    case(current_state)
    IDLE : begin
           if (RX_IN == 1'b0) begin
             edge_bit_enable = 1'b1; dat_samp_en = 1'b1; 
             par_chk_en = 1'b0; strt_chk_en = 1'b1; 
             stp_chk_en = 1'b0; deser_en= 1'b0; 
           end
           else begin
             edge_bit_enable = 1'b0; dat_samp_en = 1'b0; 
             par_chk_en = 1'b0; strt_chk_en = 1'b0; 
             stp_chk_en = 1'b0; deser_en= 1'b0;  
           end
         end

    START : begin
             edge_bit_enable = 1'b1; dat_samp_en = 1'b1; 
             par_chk_en = 1'b0; strt_chk_en = 1'b1; 
             stp_chk_en = 1'b0; deser_en= 1'b0; 
          end

    SER : begin
             edge_bit_enable = 1'b1; dat_samp_en = 1'b1; 
             par_chk_en = 1'b0; strt_chk_en = 1'b0; 
             stp_chk_en = 1'b0; deser_en= 1'b1; 
         end 

    PAR : begin
             edge_bit_enable = 1'b1; dat_samp_en = 1'b1; 
             par_chk_en = 1'b1; strt_chk_en = 1'b0; 
             stp_chk_en = 1'b0; deser_en= 1'b0; 
        end 

    STOP : begin
             edge_bit_enable = 1'b1; dat_samp_en = 1'b1; 
             par_chk_en = 1'b0; strt_chk_en = 1'b0; 
             stp_chk_en = 1'b1; deser_en= 1'b0; 
           end     

    DATA_CHK : begin
             edge_bit_enable = 1'b0; dat_samp_en = 1'b1; 
             par_chk_en = 1'b0; strt_chk_en = 1'b0; 
             stp_chk_en = 1'b0; deser_en= 1'b0; 

             if (!stp_err && !par_err) begin
                 data_valid = 1'b1;
             end
             else begin
                 data_valid = 1'b0;
             end
         end 

    default : begin 
              edge_bit_enable = 1'b0; dat_samp_en = 1'b0;
              par_chk_en = 1'b0;   strt_chk_en = 1'b0; 
              stp_chk_en = 1'b0;   deser_en= 1'b0; 
              data_valid = 1'b0;
              end
      endcase
   end

endmodule
