`timescale 1ns/1ps

module system_TOP_TB ();
  

 reg                       UART_CLK_TB;  
 reg                       RST_N_TB; 
 reg                       REF_CLK_TB;
 reg                       UART_RX_IN_TB;
 wire                      UART_TX_O_TB;
 wire                      parity_error_TB;
 wire                      framing_error_TB;
 
parameter RF_Wr_CMD           = 8'hAA;       
parameter RF_Rd_CMD           = 8'hBB;       
parameter ALU_W_OP_CMD        = 8'hCC;
parameter ALU_W_N_OP_CMD      = 8'hDD;

integer correct_count = 0;
integer wrong_count = 0;
reg [5:0] prescale_tb; 
reg [15:0] loaded_alu_out;
// instantiate Design Unit
SYS_TOP DUT(
  .REF_CLK      (REF_CLK_TB),
  .UART_CLK     (UART_CLK_TB),
  .RST_N        (RST_N_TB),
  .UART_RX_IN   (UART_RX_IN_TB),
  .UART_TX_O    (UART_TX_O_TB),
  .parity_error (parity_error_TB),
  .framing_error(framing_error_TB)
);

//REF_CLK GEN
initial begin
    forever begin
        #10; 
        REF_CLK_TB = ~REF_CLK_TB;
    end
end 

//UART_CLK GEN
initial begin
    forever begin
        #135.634; 
        UART_CLK_TB = ~UART_CLK_TB;
    end
end

initial
 begin
  $dumpfile("SYS_TOP.vcd");
  $dumpvars;
 // Initialization
 initialize() ;

 // Reset
 check_reset() ; 

    prescale_tb = 32;
        ///////////////// write part//////////////////////
    // PRESCALE = 32, PARITY_EN = 1, PARITY TYPE = ODD address = 0x2
    RF_WRITE (8'b1000_00_11 , 8'h02);
    // send RF_WRITE and address = 5
    RF_WRITE (8'b0110_0101 , 8'h05);

       /////////////////////// read part/////////////////
    // reading data from address 5
    RF_READ (8'h05);
    // check read operation
    TX_DATA_R(8'b0110_0101);

      ///////////////// alu part////////////////////////
    // Sending ALU Commands
    ALU_W_OP (50, 60, 4'b0000);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   ADD
    CHECK_ALU_OUT  (50, 60, 4'b0000, loaded_alu_out);

    // Sending ALU Commands
    ALU_W_OP (50, 60, 4'b0001);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   SUB
    CHECK_ALU_OUT  (50, 60, 4'b0001, loaded_alu_out);

    // Sending Commands
    ALU_W_OP (10, 10, 4'b0010);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   A*B
    CHECK_ALU_OUT  (10, 10, 4'b0010, loaded_alu_out);

    // Sending Commands
    ALU_W_OP (40, 10, 4'b0011);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   A/B
    CHECK_ALU_OUT  (40, 10, 4'b0011, loaded_alu_out);

    // Sending Commands
    ALU_W_OP (40, 10, 4'b0100);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   A&B
    CHECK_ALU_OUT  (40, 10, 4'b0100, loaded_alu_out);

    // Sending Commands
    ALU_W_OP (40, 10, 4'b0101);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   A|B
    CHECK_ALU_OUT  (40, 10, 4'b0101, loaded_alu_out);

     // Sending Commands
    ALU_W_OP (40, 10, 4'b0110);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   ~(A/B)
    CHECK_ALU_OUT  (40, 10, 4'b0110, loaded_alu_out);

////////////////////ALU WITH NO OP////////////////
    // Sending ALU Commands
    ALU_W_N_OP (4'b0000);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   ADD
    check_ALU_W_N_OP(loaded_alu_out);

    // Sending ALU Commands
    ALU_W_N_OP (4'b0001);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   SUB
    check_ALU_W_N_OP  (loaded_alu_out);

    // Sending Commands
    ALU_W_N_OP (4'b0010);
    // LOAD FIRST AND SECOUND BYTES
    load_ALU_OUT (loaded_alu_out);
    // CHECK ALU OUTPUT   A*B
    check_ALU_W_N_OP  (loaded_alu_out);

     
    // PRESCALE = 32, PARITY_EN = 1, PARITY TYPE = EVEN address = 0x2
    RF_WRITE (8'b1000_00_01 , 8'h02);
    // send RF_WRITE and address = 5
    RF_WRITE (8'b0111_0111 , 8'h07);

       /////////////////////// read part/////////////////
    // reading data from address 5
    RF_READ (8'h07);
    // check read operation
    TX_DATA_R(8'b0111_0111);  

#2000;
$display(" Correct cases = %d ; Wrong cases = %d", correct_count, wrong_count);
$stop ;

end

task initialize ;
  begin
  UART_CLK_TB       = 1'b0      ;
  REF_CLK_TB        = 1'b0       ;    
  UART_RX_IN_TB     = 1'b0      ;
  end
endtask

task check_reset ;
  begin
  RST_N_TB = 0;
  repeat(4) @(negedge REF_CLK_TB);
  RST_N_TB      = 1;
  end
endtask 


task RX_DATA ;
 input [7:0]        data_in;
  begin
    // Start Bit
    UART_RX_IN_TB = 1'b0;                              // 1'b0 Start Bit
    repeat(prescale_tb) @(negedge UART_CLK_TB);        

    // Input Data 
    for (int i = 0; i < 8; i++) begin
      UART_RX_IN_TB = data_in[i];
      repeat(prescale_tb) @(negedge UART_CLK_TB);
    end

    // Parity bit 
    if (DUT.u_RF.REG2[0]) begin
      if (!DUT.u_RF.REG2[1]) begin
        UART_RX_IN_TB = ^data_in;
      end
      else begin
        UART_RX_IN_TB = ~^data_in;
      end
      repeat(prescale_tb) @(negedge UART_CLK_TB);
    end
    
    // Stop bit
    UART_RX_IN_TB = 1'b1;  // Stop bit
  end
endtask

// check read data
task TX_DATA_R (input [7:0] rd_rx_data);
   reg [7:0]   rd_data;
   reg         par_exp;
  begin
    rd_data = 8'b0;
    @(negedge UART_TX_O_TB);  // Start bit
    @(negedge UART_CLK_TB); 

    repeat(prescale_tb) @(negedge UART_CLK_TB); 

    // DATA SAMPLING
    for (int i = 0; i < 8; i++) begin
      rd_data[i] = UART_TX_O_TB;
      repeat(prescale_tb) @(negedge UART_CLK_TB);
    end
      
      // Check read_data
     if (rd_data != rd_rx_data) begin
      $display("WRONG rd_data");
      wrong_count   = wrong_count + 1;
     end
     else begin
      $display("Correct rd_data");
      correct_count = correct_count + 1;
     end

     // Parity bit 
    if (DUT.u_RF.REG2[0]) begin
      if (!DUT.u_RF.REG2[1]) begin
        par_exp = ^rd_rx_data;
      end
      else begin
        par_exp = ~^rd_rx_data;
      end
    end
    // check parity
      if (par_exp != UART_TX_O_TB) begin
         $display("WRONG parity_bit" );
       wrong_count = wrong_count + 1;
      end
      else begin
       $display("Correct parity_bit " );
       correct_count = correct_count + 1;
      end
  end
endtask

task TX_DATA_alu ;
  output [7:0] alu_rx_data;
  begin
    @(negedge UART_TX_O_TB);  // Start bit
    @(negedge UART_CLK_TB); 

    repeat(prescale_tb) @(negedge UART_CLK_TB); 

   // DATA SAMPLING
    for (int i = 0; i < 8; i++) begin
      alu_rx_data[i] = UART_TX_O_TB;
      repeat(prescale_tb) @(negedge UART_CLK_TB);
    end
  end
endtask

// write part
task  RF_WRITE ;
  input [7:0] Wr_Data;
  input [7:0] Wr_Addr;
  begin
    RX_DATA (RF_Wr_CMD);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (Wr_Addr);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (Wr_Data);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
  end   
endtask

// read part  
task RF_READ  ;
  input [7:0] Rd_Addr;     
  begin
    RX_DATA (RF_Rd_CMD);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (Rd_Addr);
  end
endtask

// ALU WITH OPERANDS
task ALU_W_OP ;
  input [7:0] op_A, op_B;
  input [3:0] FUNc;
  begin
    RX_DATA (ALU_W_OP_CMD);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (op_A);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (op_B);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (FUNc);
  end
endtask

// ALU WITH NO OPER
task ALU_W_N_OP ;
  input [3:0] FUNc_N_OP;
  begin
    RX_DATA (ALU_W_N_OP_CMD);
    repeat(prescale_tb) @(negedge UART_CLK_TB);
    RX_DATA (FUNc_N_OP);
  end
endtask

// Recieving ALU Out
task load_ALU_OUT ;
  output [15:0] ALU_OUT_DATA;
  begin
    TX_DATA_alu(ALU_OUT_DATA[7:0]);
    TX_DATA_alu(ALU_OUT_DATA[15:8]);
  end
endtask

//  CHECK_ALU_OUT with operands A , B
task CHECK_ALU_OUT ;
  input  [7:0] A, B;
  input  [3:0] ALU_FUN;
  input  [15:0] ALU_OUT_RX;
  reg    [15:0] ALU_OUT;

  begin
    case (ALU_FUN)
     4'b0000: begin
                ALU_OUT = A+B; 
            end
      4'b0001: begin
                ALU_OUT = A-B; 

            end    
      4'b0010: begin
               ALU_OUT = A*B;   
            end
      4'b0011: begin
              ALU_OUT = A/B;  
            end
      4'b0100: begin
              ALU_OUT = A&B;  
            end
      4'b0101: begin
              ALU_OUT = A|B; 
            end
      4'b0110: begin
              ALU_OUT = ~(A+B); 
            end
      4'b0111: begin
              ALU_OUT = ~(A|B); 
            end
      4'b1000: begin
              ALU_OUT = A^B; 
            end
      4'b1001: begin
              ALU_OUT = A~^B; 
            end
      4'b1010: begin
              if (A==B) 
              begin
               ALU_OUT = 1;
              end
              else begin
               ALU_OUT = 0;   
              end
            
            end
      4'b1011: begin
              if (A>B) 
              begin
               ALU_OUT = 2;
              end
              else begin
               ALU_OUT = 0;  
              end 
            
            end
      4'b1100: begin
              if (A<B) 
              begin
               ALU_OUT = 3;
              end
              else begin
               ALU_OUT = 0;  
              end 
            
            end
      4'b1101: begin
              ALU_OUT = A >> 1;           
            end
      4'b1110: begin
              ALU_OUT = A << 1 ; 
            end                                  
      default: begin
                ALU_OUT = 'b0;
              end
     endcase
      // CHECK ALU OUTPUT
      if (ALU_OUT != ALU_OUT_RX) begin
       $display("WRONG ALU_OUT" );
       wrong_count = wrong_count + 1;
      end

      else begin
       $display("Correct ALU_OUT" );
       correct_count = correct_count + 1;
      end
  end
endtask

//  CHECK_ALU_OUT with NO operands A , B
task check_ALU_W_N_OP ;
  input [15:0] alu_result_w_n_op;
  begin
    if (DUT.u_alu.ALU_OUT != alu_result_w_n_op) begin
       $display("WRONG ALU_OUT_W_NO_OP" );
       wrong_count = wrong_count + 1;
      end

      else begin
       $display("Correct ALU_OUT_W_NO_OP" );
       correct_count = correct_count + 1;
      end
  end
endtask 


endmodule