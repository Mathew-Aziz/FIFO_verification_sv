package fifo_transaction_pkg;
class FIFO_transaction #(parameter int FIFO_WIDTH = 16);
  rand logic rst_n;
  rand logic wr_en;
  rand logic rd_en;
  rand logic [FIFO_WIDTH-1:0] data_in;
  logic full;
  logic empty;
  logic almostfull;
  logic almostempty;
  logic overflow;
  logic underflow;
  logic wr_ack;
  logic [FIFO_WIDTH-1:0] data_out;

  int RD_EN_ON_DIST , WR_EN_ON_DIST;

    function new(int rd_dist = 30, int wr_dist = 70);
        this.RD_EN_ON_DIST = rd_dist;
        this.WR_EN_ON_DIST = wr_dist;
    endfunction

//Constraints

//1.Reset low most of the time
  constraint c_rst_n { rst_n dist{0:/10 ,1:/90};}
//2.Write enable constraint
  constraint c_wr_en { wr_en dist{0:/(100-WR_EN_ON_DIST), 1:/WR_EN_ON_DIST};}
//3.Read enable constraint
  constraint c_rd_en { rd_en dist{0:/(100-RD_EN_ON_DIST), 1:/RD_EN_ON_DIST};}
// Extra constraints



    
endclass
endpackage