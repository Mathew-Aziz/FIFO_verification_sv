package fifo_scoreboard_pkg;
  import fifo_transaction_pkg::*;
  import fifo_shared_pkg::*;

  class FIFO_scoreboard #(parameter int FIFO_WIDTH = 16, parameter int FIFO_DEPTH = 8);
    bit [FIFO_WIDTH-1:0] data_out_ref;
    bit full_ref, empty_ref, almostfull_ref, almostempty_ref;
    bit wr_ack_ref, overflow_ref, underflow_ref;

    bit [FIFO_WIDTH-1:0] fifo_model[$];

    function void reference_model(FIFO_transaction F_txn);
      // Reset behavior
      if (!F_txn.rst_n) begin
        fifo_model.delete();
        data_out_ref   = '0;
        full_ref       = 0;
        empty_ref      = 1;
        almostfull_ref = 0;
        almostempty_ref= 1;
        wr_ack_ref     = 0;
        overflow_ref   = 0;
        underflow_ref  = 0;
        return;
      end

      // Default values
      wr_ack_ref    = 0;
      overflow_ref  = 0;
      underflow_ref = 0;

      // Handle simultaneous read/write
      if (F_txn.wr_en && F_txn.rd_en) begin
        if (fifo_model.size() == 0) begin
          // Case: FIFO empty → only write
          fifo_model.push_back(F_txn.data_in);
          wr_ack_ref = 1;
        end
        else if (fifo_model.size() == FIFO_DEPTH) begin
          // Case: FIFO full → only read
          data_out_ref = fifo_model.pop_front();
        end
        else begin
          // Normal simultaneous read/write → both happen
          data_out_ref = fifo_model.pop_front();
          fifo_model.push_back(F_txn.data_in);
          wr_ack_ref = 1;
        end
      end
      else if (F_txn.wr_en && !F_txn.rd_en) begin
        // Write only
        if (fifo_model.size() < FIFO_DEPTH) begin
          fifo_model.push_back(F_txn.data_in);
          wr_ack_ref = 1;
        end
        else begin
          overflow_ref = 1;
        end
      end
      else if (!F_txn.wr_en && F_txn.rd_en) begin
        // Read only
        if (fifo_model.size() > 0) begin
          data_out_ref = fifo_model.pop_front();
        end
        else begin
          underflow_ref = 1;
        end
      end

      // Update flags
      full_ref        = (fifo_model.size() == FIFO_DEPTH);
      almostfull_ref  = (fifo_model.size() == FIFO_DEPTH - 1);
      empty_ref       = (fifo_model.size() == 0);
      almostempty_ref = (fifo_model.size() == 1);
    endfunction : reference_model


    function void check_data(FIFO_transaction F_txn);
      // Step 1: Run reference model to compute expected values
      reference_model(F_txn);

      // Step 2: Ignore comparison during reset
      if (!F_txn.rst_n)
        return;

      // Step 3: Only verify data_out correctness (flags handled by assertions)
      if (F_txn.rd_en && !F_txn.empty) begin
        if (F_txn.data_out === data_out_ref) begin
          correct_count++;
          $display("[SCOREBOARD] ✅ Data match at time %0t | Data: %0h", $time, F_txn.data_out);
        end
        else begin
          error_count++;
          $display("[SCOREBOARD] ❌ Data mismatch at time %0t | Expected: %0h, Got: %0h",
                   $time, data_out_ref, F_txn.data_out);
        end
      end
    endfunction : check_data

  endclass : FIFO_scoreboard
endpackage : fifo_scoreboard_pkg
