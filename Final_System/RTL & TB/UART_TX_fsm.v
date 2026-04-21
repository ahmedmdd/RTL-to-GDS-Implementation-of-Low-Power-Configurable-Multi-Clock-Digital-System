module FSM(
 input                            clk,  
 input                            rst, 
 input                            ser_done,
 input                            PAR_EN,
 input                            data_valid,                 
 output reg                       busy,
 output reg                       ser_en,
 output reg        [1:0]           mux_sel
 );


parameter [2:0]  IDLE  =  3'b000,
                 START =  3'b001,
                 SER   =  3'b011,
                 PAR   =  3'b010,
                 STOP  =  3'b110;

                     
                     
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
           ser_en = 1'b0 ;
           busy = 1'b0 ;
           mux_sel = 2'b11;
           if (data_valid) begin
              next_state = START;
           end
           else begin
               next_state = IDLE;
           end

           end
    START : begin
           ser_en = 1'b1 ;
           busy = 1'b1 ;
           mux_sel = 2'b00;  
           next_state = SER;        
           end
    SER : begin
           ser_en = 1'b1 ;
           busy = 1'b1 ;
           mux_sel = 2'b01;  
           if (ser_done) begin
              case(PAR_EN)
              1'b1: begin
                    next_state = PAR; 
                   end
              1'b0: begin
                    next_state = STOP; 
                   end
              endcase
             end
             else begin
                next_state = SER;    
             end
           end
    PAR : begin
           ser_en = 1'b0 ;
           busy = 1'b1 ;
           mux_sel = 2'b10; 
           next_state = STOP;
           end
    STOP : begin
           ser_en = 1'b0 ;
           busy = 1'b1 ;
           mux_sel = 2'b11; 
           next_state = IDLE; 
           end       

    default : begin
                ser_en = 1'b0 ;
                busy = 1'b0 ;
                mux_sel = 2'b11; 
                next_state = IDLE ;
              end
      endcase
   end

endmodule