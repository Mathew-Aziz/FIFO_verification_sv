interface fifo_if(clk);

parameter FIFO_WIDTH =16;
parameter FIFO_DEPTH = 8;

  input bit clk;
  logic rst_n;
  logic wr_en;
  logic rd_en;
  logic [FIFO_WIDTH-1:0] data_in;
  logic [FIFO_WIDTH-1:0] data_out;
  logic full;
  logic empty;
  logic almostfull;
  logic almostempty;
  logic overflow;
  logic underflow;
  logic wr_ack;

  // modports
  // DUT
  modport DUT (input clk,rst_n,wr_en,rd_en,data_in,
        output data_out, full, empty, almostfull, almostempty, overflow, underflow, wr_ack);

  // TB
  modport TB  (output rst_n, wr_en, rd_en, data_in,
        input clk, data_out, full, empty, almostfull, almostempty, overflow, underflow, wr_ack);

  // MON
  modport MON (input clk, rst_n, wr_en, rd_en, data_in,
         data_out, full, empty, almostfull, almostempty, overflow, underflow, wr_ack);
    
endinterface