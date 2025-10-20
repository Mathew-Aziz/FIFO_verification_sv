////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(fifo_if.DUT f_if);
  parameter FIFO_WIDTH = 16;
  parameter FIFO_DEPTH = 8;
  localparam ADDR_WIDTH = $clog2(FIFO_DEPTH);

  logic [FIFO_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
  logic [ADDR_WIDTH-1:0] wr_ptr, rd_ptr;
  logic [ADDR_WIDTH:0]   count; // bug fixed: widened by 1 bit to correctly represent FIFO_DEPTH value

  assign f_if.full        = (count == FIFO_DEPTH);
  assign f_if.empty       = (count == 0);
  assign f_if.almostfull  = (count == (FIFO_DEPTH - 1)); // bug fixed: should assert when one slot left, not two
  assign f_if.almostempty = (count == 1);

  always @(posedge f_if.clk or negedge f_if.rst_n) begin
    if (!f_if.rst_n) begin
      wr_ptr       <= '0;
      f_if.wr_ack   <= 1'b0;
      f_if.overflow <= 1'b0;
    end 
    else begin
      // default deassertions each cycle
      f_if.wr_ack   <= 1'b0;
      f_if.overflow <= 1'b0;

      if (f_if.wr_en) begin
        if (count < FIFO_DEPTH) begin
          mem[wr_ptr] <= f_if.data_in;
          wr_ptr <= wr_ptr + 1;
          f_if.wr_ack <= 1'b1;
        end 
        else begin
          f_if.overflow <= 1'b1; // bug fixed: overflow should be asserted sequentially, not combinationally
        end
      end
    end
  end

  always @(posedge f_if.clk or negedge f_if.rst_n) begin
    if (!f_if.rst_n) begin
      rd_ptr <= '0;
      f_if.underflow <= 1'b0;
      f_if.data_out  <= '0;
    end 
    else begin
      f_if.underflow <= 1'b0; // bug fixed: underflow should be cleared each cycle (sequential flag)
      if (f_if.rd_en) begin
        if (count != 0) begin
          f_if.data_out <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1;
        end 
        else begin
          f_if.underflow <= 1'b1; // bug fixed: underflow now asserted sequentially inside clocked block
        end
      end
    end
  end

  always @(posedge f_if.clk or negedge f_if.rst_n) begin
    if (!f_if.rst_n) begin
      count <= '0;
    end 
    else begin
      // bug fixed: added full simultaneous read/write handling logic per spec
      if (f_if.wr_en && f_if.rd_en) begin
        if (count == 0)
          count <= count + 1; // empty: only write effective
        else if (count == FIFO_DEPTH)
          count <= count - 1; // full: only read effective
        else
          count <= count;     // mid-fill: both effective, net zero
      end 
      else if (f_if.wr_en && !f_if.rd_en) begin
        if (count < FIFO_DEPTH) count <= count + 1;
      end 
      else if (f_if.rd_en && !f_if.wr_en) begin
        if (count > 0) count <= count - 1;
      end 
      else begin
        count <= count; // hold
      end
    end
  end

`ifdef SIM

	//a. Reset Behavior
	always_comb begin
		if(~f_if.rst_n)begin
			assert final (f_if.full == 0);
			cover final (f_if.full == 0);
			
			assert final (f_if.empty == 1);
			cover final (f_if.empty == 1);
			
			assert final (f_if.almostfull == 0);
			cover final (f_if.almostfull == 0);
			
			assert final (f_if.almostempty == 0);
			cover final (f_if.almostempty == 0);
			
			assert final (wr_ptr == 0);
			cover final (wr_ptr == 0);
			
			assert final (rd_ptr == 0);
			cover final (rd_ptr == 0);
			
			assert final (count == 0);
			cover final (count == 0);
			
		end

	end

	//b. Write Acknowledge (wr_ack)
	property p_wr_ack;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (f_if.wr_en && !f_if.full) |=> (f_if.wr_ack);
	endproperty

	//c. Overflow Detection
	property p_overflow;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (f_if.wr_en && f_if.full) |=> (f_if.overflow);
	endproperty

	//d. Underflow Detection
	property p_underflow;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (f_if.rd_en && f_if.empty) |=> (f_if.underflow);
	endproperty

	//e. Empty Flag Assertion
	property p_empty;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (count == 0) |-> (f_if.empty);
	endproperty

	//f. Full Flag Assertion
	property p_full;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (count == f_if.FIFO_DEPTH) |-> (f_if.full);
	endproperty

	//g. Almost Full Condition
	property p_almostfull;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (count == f_if.FIFO_DEPTH -1) |-> (f_if.almostfull);
	endproperty

	//h. Almost Empty Condition
	property p_almostempty;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (count == 1) |-> (f_if.almostempty);
	endproperty

	//i. Pointer Wraparound
	property p_wr_ptr_Wraparound;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (f_if.wr_en && !f_if.full && wr_ptr == f_if.FIFO_DEPTH-1) |=> (wr_ptr == 0);
	endproperty

	property p_rd_ptr_Wraparound;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) (f_if.rd_en && !f_if.empty && rd_ptr == f_if.FIFO_DEPTH-1) |=> (rd_ptr == 0);
	endproperty

	property p_counter_Wraparond;
		@(posedge f_if.clk) disable iff(~f_if.rst_n) 
		(count == f_if.FIFO_DEPTH && f_if.wr_en && !f_if.full && wr_ptr == f_if.FIFO_DEPTH-1) |=> (count == 0);
	endproperty

	//j. Pointer threshold
	property p_wr_ptr_theshold;
		@(posedge f_if.clk) (wr_ptr < f_if.FIFO_DEPTH);
	endproperty
	
	property p_rd_ptr_theshold;
		@(posedge f_if.clk) (rd_ptr < f_if.FIFO_DEPTH);
	endproperty

	property p_count_theshold;
		@(posedge f_if.clk) (count <= f_if.FIFO_DEPTH);
	endproperty

	//============================================================
	// FIFO Assertion Properties & Coverage
	//============================================================

	// b. Write Acknowledge (wr_ack)
	p_wr_ack_assertion              : assert property (p_wr_ack);
	p_wr_ack_coverage               : cover  property (p_wr_ack);

	// c. Overflow Detection
	p_overflow_assertion            : assert property (p_overflow);
	p_overflow_coverage             : cover  property (p_overflow);

	// d. Underflow Detection
	p_underflow_assertion           : assert property (p_underflow);
	p_underflow_coverage            : cover  property (p_underflow);

	// e. Empty Flag Assertion
	p_empty_assertion               : assert property (p_empty);
	p_empty_coverage                : cover  property (p_empty);

	// f. Full Flag Assertion
	p_full_assertion                : assert property (p_full);
	p_full_coverage                 : cover  property (p_full);

	// g. Almost Full Condition
	p_almostfull_assertion          : assert property (p_almostfull);
	p_almostfull_coverage           : cover  property (p_almostfull);

	// h. Almost Empty Condition
	p_almostempty_assertion         : assert property (p_almostempty);
	p_almostempty_coverage          : cover  property (p_almostempty);

	// i. Pointer Wraparound (Write)
	p_wr_ptr_Wraparound_assertion   : assert property (p_wr_ptr_Wraparound);
	p_wr_ptr_Wraparound_coverage    : cover  property (p_wr_ptr_Wraparound);

	// i. Pointer Wraparound (Read)
	p_rd_ptr_Wraparound_assertion   : assert property (p_rd_ptr_Wraparound);
	p_rd_ptr_Wraparound_coverage    : cover  property (p_rd_ptr_Wraparound);

	// j. Pointer Threshold (Write)
	p_wr_ptr_theshold_assertion     : assert property (p_wr_ptr_theshold);
	p_wr_ptr_theshold_coverage      : cover  property (p_wr_ptr_theshold);

	// j. Pointer Threshold (Read)
	p_rd_ptr_theshold_assertion     : assert property (p_rd_ptr_theshold);
	p_rd_ptr_theshold_coverage      : cover  property (p_rd_ptr_theshold);

	// j. Count Threshold
	p_count_theshold_assertion      : assert property (p_count_theshold);
	p_count_theshold_coverage       : cover  property (p_count_theshold);
`endif
endmodule : FIFO

