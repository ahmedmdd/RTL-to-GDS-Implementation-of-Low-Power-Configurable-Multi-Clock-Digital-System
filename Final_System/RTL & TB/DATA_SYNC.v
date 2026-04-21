module DATA_SYNC #(parameter data_par = 8,  
                   parameter num_stages = 2)
(
 input                             clk,  
 input                             rst,  
 input                             bus_enable,  
 input           [data_par-1:0]     Unsync_bus,              
 output   reg                      enable_pulse,
 output   reg   [data_par-1:0]     sync_bus
 );


reg     [num_stages-1:0]      reg_bus ;
reg                          pulse_gen_reg ; 
wire                         pulse_gen_out ;  
wire    [data_par-1:0]        sync_mux_out;

//multi flip flop
always @(posedge clk or negedge rst) begin
    if (!rst) begin
        reg_bus <= 'b0;
    end
    else  begin
        reg_bus  <= {reg_bus[num_stages-2:0],bus_enable};
    end
end

// pulse generator
always @(posedge clk or negedge rst) begin
    if (!rst) begin
      pulse_gen_reg <= 1'b0;
    end
    else  begin
       pulse_gen_reg <= reg_bus[num_stages-1]; 
    end
end

assign pulse_gen_out = ~pulse_gen_reg & reg_bus[num_stages-1] ;

assign sync_mux_out = (pulse_gen_out)? Unsync_bus : sync_bus ;

//reg outputs
always @(posedge clk or negedge rst) begin
    if (!rst) begin
        sync_bus     <= 'b0;
        enable_pulse <= 1'b0;
    end
    else  begin
        sync_bus     <= sync_mux_out;
        enable_pulse <= pulse_gen_out;
    end
end


endmodule