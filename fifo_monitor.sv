module fifo_monitor(fifo_if.MON f_if);
  import fifo_transaction_pkg::*;
  import fifo_scoreboard_pkg::*;
  import fifo_coverage_pkg::*;
  import fifo_shared_pkg::*;

  FIFO_transaction F_txn;
  FIFO_scoreboard  F_sb;
  FIFO_coverage    F_cov;

  initial begin
    F_txn = new();
    F_sb  = new();
    F_cov = new();

    forever begin

            // Wait for event safely and sample on next negedge
      wait(sample_trigger.triggered);
      @(negedge f_if.clk);
    
      F_txn.rst_n        = f_if.rst_n;
      F_txn.wr_en        = f_if.wr_en;
      F_txn.rd_en        = f_if.rd_en;
      F_txn.data_in      = f_if.data_in;
      F_txn.data_out     = f_if.data_out;
      F_txn.full         = f_if.full;
      F_txn.empty        = f_if.empty;
      F_txn.almostfull   = f_if.almostfull;
      F_txn.almostempty  = f_if.almostempty;
      F_txn.wr_ack       = f_if.wr_ack;
      F_txn.overflow     = f_if.overflow;
      F_txn.underflow    = f_if.underflow;

      
      fork
            begin
            F_cov.sample_data(F_txn);
            end
            begin
            F_sb.check_data(F_txn);
            end
      join

      
      if (test_finished) begin
        $display("\nSimulation finished: Correct = %0d, Errors = %0d", correct_count, error_count);
        $stop;
      end
    end
  end
endmodule : fifo_monitor
