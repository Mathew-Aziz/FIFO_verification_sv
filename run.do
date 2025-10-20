vlib work
vlog shared_pkg.sv
vlog FIFO.sv  top.sv fifo_if.sv fifo_transaction.sv fifo_scoreboard.sv fifo_coverage.sv fifo_monitor.sv fifo_tb.sv +cover -covercells +define+SIM
vsim -voptargs=+acc work.top -cover
run 0
add wave *
add wave -position insertpoint  \
sim:/top/mon/F_txn \
sim:/top/mon/F_txn.rst_n \
sim:/top/mon/F_txn.wr_en \
sim:/top/mon/F_txn.rd_en \
sim:/top/mon/F_txn.data_in \
sim:/top/mon/F_txn.full \
sim:/top/mon/F_txn.empty \
sim:/top/mon/F_txn.almostfull \
sim:/top/mon/F_txn.almostempty \
sim:/top/mon/F_txn.overflow \
sim:/top/mon/F_txn.underflow \
sim:/top/mon/F_txn.wr_ack \
sim:/top/mon/F_txn.data_out \
sim:/top/mon/F_sb \
sim:/top/mon/F_sb.data_out_ref \
sim:/top/mon/F_sb.full_ref \
sim:/top/mon/F_sb.empty_ref \
sim:/top/mon/F_sb.almostfull_ref \
sim:/top/mon/F_sb.almostempty_ref \
sim:/top/mon/F_sb.wr_ack_ref \
sim:/top/mon/F_sb.overflow_ref \
sim:/top/mon/F_sb.underflow_ref \
sim:/top/mon/F_sb.fifo_model
coverage save tb_FIFO.ucdb -onexit -du work.FIFO
run -all
#vcover report tb_FIFO.ucdb -details -annotate -all -output coverage_report.txt
#quit -sim