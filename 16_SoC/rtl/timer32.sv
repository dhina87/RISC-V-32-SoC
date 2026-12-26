`timescale 1ns/1ps
// Local byte offsets. One transaction per rising edge with valid && ready.
module timer32(
    input wire clk,rst,valid,wr,
    input wire [7:0] addr,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,
    output wire ready,error,
    output reg [31:0] rdata,
    output wire irq,
    output reg expired
);
    localparam [7:0] CTRL=0, PRESCALE=4, COMPARE=8, COUNT=12, STATUS=16;
    reg enable,periodic,irq_en,pending;
    reg [31:0] prescale,compare,count,phase;
    assign ready=!rst;
    wire selected=valid && ready;
    wire config_addr=addr==CTRL || addr==PRESCALE || addr==COMPARE;
    assign error=selected && !(config_addr || addr==STATUS || (addr==COUNT && !wr));
    wire write_ok=selected && wr && !error;
    wire control_write=write_ok && addr==CTRL && wstrb[0];
    wire div_write=write_ok && addr==PRESCALE && (|wstrb);
    wire cmp_write=write_ok && addr==COMPARE && (|wstrb);
    wire clear_pending=write_ok && addr==STATUS && wstrb[0] && wdata[0];
    wire [31:0] mask={{8{wstrb[3]}},{8{wstrb[2]}},{8{wstrb[1]}},{8{wstrb[0]}}};
    wire [31:0] next_count=count+32'd1;
    assign irq=pending && irq_en;

    always @* begin
        rdata=0;
        if(selected && !wr) case(addr)
            CTRL: rdata={29'b0,irq_en,periodic,enable};
            PRESCALE: rdata=prescale;
            COMPARE: rdata=compare;
            COUNT: rdata=count;
            STATUS: rdata={31'b0,pending};
            default: rdata=0;
        endcase
    end

    always @(posedge clk) begin
        expired<=0;
        if(rst) begin
            enable<=0; periodic<=0; irq_en<=0; pending<=0;
            prescale<=0; compare<=1; count<=0; phase<=0;
        end else begin
            if(clear_pending) pending<=0;
            if(control_write) {irq_en,periodic,enable}<=wdata[2:0];
            if(div_write) prescale<=(prescale & ~mask) | (wdata & mask);
            if(cmp_write) compare<=(compare & ~mask) | (wdata & mask);

            // Configuration starts a fresh interval. Status writes never stall time.
            if(control_write || div_write || cmp_write) begin
                phase<=0; count<=0;
            end else if(enable) begin
                if(phase==prescale) begin
                    phase<=0;
                    if(next_count==compare) begin
                        expired<=1;
                        pending<=1; // New event wins over simultaneous acknowledgment.
                        count<=0;
                        if(!periodic) enable<=0;
                    end else count<=next_count;
                end else phase<=phase+32'd1;
            end
        end
    end
endmodule
