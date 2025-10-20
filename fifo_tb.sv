import fifo_transaction_pkg::*;
import fifo_shared_pkg::*;

module tb_FIFO(fifo_if.TB f_if);

  FIFO_transaction tr;

  initial begin
    tr = new();

    // FIFO_1
    f_if.rst_n    = 0;
    f_if.wr_en    = 0;
    f_if.rd_en    = 0;
    f_if.data_in  = '0;
    repeat (2) @(negedge f_if.clk);
    f_if.rst_n    = 1;

    //FIFO_2
    f_if.rst_n = 0;
    repeat (2) @(negedge f_if.clk);
    f_if.rst_n = 1;
    @(posedge f_if.clk);

    repeat (4) begin
      f_if.rd_en   = 1;
      f_if.wr_en   = 0;
      f_if.data_in = '0;

      -> fifo_shared_pkg::sample_trigger;

      @(posedge f_if.clk);
    end

    f_if.rd_en = 0;
    f_if.wr_en = 0;



    // FIFO_3
    repeat (100000) begin
      assert(tr.randomize());
      f_if.wr_en   = tr.wr_en;
      f_if.rd_en   = tr.rd_en;
      f_if.data_in = tr.data_in;

      -> sample_trigger;

      @(negedge f_if.clk);
    end

    test_finished = 1;
    -> sample_trigger;

    // optional delay to allow monitor to print summary
    repeat(2) @(negedge f_if.clk);
    $display("TB: Simulation finished driving transactions.");
  end

endmodule
