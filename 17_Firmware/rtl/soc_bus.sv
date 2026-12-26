`timescale 1ns/1ps
// Zero wait states. Only aligned LW/SW reach peripheral registers.
module soc_bus(
    input wire clk,rst,valid,store,rx,
    input wire [2:0] funct3,
    input wire [31:0] addr,wdata,gpio_in,
    output wire [31:0] rdata,gpio_out,gpio_oe,
    output wire fault,tx,timer_irq
);
    wire req=valid && !rst;
    wire ram_sel=addr[31:8]==0;
    wire mmio=req && funct3==2 && addr[1:0]==0;
    wire us=mmio && addr[31:8]==1;
    wire gs=mmio && addr[31:8]==2;
    wire ts=mmio && addr[31:8]==3;
    wire [31:0] rd,gd,td;
    wire rf,ge,te,gr,tr,unused_expired;
    dmem u_ram(.clk(clk),.valid(req && ram_sel),.store(store),.funct3(funct3),
        .addr(addr),.wdata(wdata),.rdata(rd),.fault(rf));
    gpio32 gpio(.clk(clk),.rst(rst),.valid(gs),.wr(store),.addr(addr[7:0]),
        .wdata(wdata),.wstrb(4'hf),.ready(gr),.error(ge),.rdata(gd),
        .gpio_in(gpio_in),.gpio_out(gpio_out),.gpio_oe(gpio_oe));
    timer32 timer(.clk(clk),.rst(rst),.valid(ts),.wr(store),.addr(addr[7:0]),
        .wdata(wdata),.wstrb(4'hf),.ready(tr),.error(te),.rdata(td),
        .irq(timer_irq),.expired(unused_expired));

    // UART DATA at +0, STATUS at +4. Single-entry receive mailbox.
    wire ready,rv,fe,unused_busy,unused_done,unused_rb;
    wire [7:0] byte_in;
    reg [7:0] mailbox_data;
    reg full,overrun,framing;
    wire data_port=addr[7:0]==0;
    wire status_port=addr[7:0]==4;
    wire pop=us && data_port && !store && full;
    wire ack=us && status_port && store;
    uart serial(.clk(clk),.rst(rst),.tx_valid(us && data_port && store),
        .tx_data(wdata[7:0]),.tx(tx),.tx_ready(ready),.tx_busy(unused_busy),
        .tx_done(unused_done),.rx(rx),.rx_data(byte_in),.rx_valid(rv),
        .rx_busy(unused_rb),.frame_error(fe));
    always @(posedge clk) begin
        if(rst) begin full<=0; overrun<=0; framing<=0; mailbox_data<=0; end
        else begin
            if(ack && wdata[2]) overrun<=0;
            if(ack && wdata[3]) framing<=0;
            if(fe) framing<=1;
            if(pop) full<=0;
            if(rv) begin
                if(full && !pop) overrun<=1;
                else begin mailbox_data<=byte_in; full<=1; end
            end
        end
    end
    wire [31:0] ud=status_port ? {28'b0,framing,overrun,full,ready} :
                                (full ? {24'b0,mailbox_data} : 0);
    assign fault=req && (ram_sel ? rf : gs ? (ge || !gr) : ts ? (te || !tr) :
        us ? (!status_port && (!data_port || (store && !ready))) : 1'b1);
    assign rdata=(!req || store || fault) ? 0 : ram_sel ? rd : gs ? gd : ts ? td : ud;
endmodule
