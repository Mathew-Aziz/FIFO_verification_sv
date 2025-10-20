module top();
bit clk;

initial begin
    clk = 0;
    forever begin
        #5 clk = ~clk;
    end
end

fifo_if f_if(clk);
FIFO DUT(f_if);
tb_FIFO tb(f_if);
fifo_monitor mon(f_if);

endmodule