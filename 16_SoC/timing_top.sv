module timing_top(input wire clk, rst, input wire rx, input wire [31:0] gpio_in, output wire [31:0] gpio_out,gpio_oe,output wire tx,timer_irq,output reg signature);
    wire [63:0] c,i,s,f,b,t,l,w,a;
    wire [31:0] data,pc,addr,store;
    wire trap,commit;
    rv32i_soc core(.rx(rx),.tx(tx),.gpio_in(gpio_in),.gpio_oe(gpio_oe),.gpio_out(gpio_out),.timer_irq(timer_irq),.clk(clk),.rst(rst),.cycles_count(c),.instret_count(i),
        .stall_count(s),.flush_count(f),.branch_count(b),.taken_count(t),
        .load_count(l),.store_count(w),.forward_count(a),.wb_data(data),
        .pc_wb(pc),.store_addr(addr),.store_data(store),.store_commit(commit),.trap(trap));
    // Registered observation tree keeps counters visible with just one output pin.
    reg [12:0] probes;
    always @(posedge clk) begin
        probes <= {^c,^i,^s,^f,^b,^t,^l,^w,^a,^data,^pc,^addr,^store};
        signature <= ^{probes,trap,commit};
    end
endmodule
