`timescale 1ns/1ps
module fault_tb;
    reg clk=0,rst=1;
    always #20 clk=~clk;
    wire trap,commit;
    wire [3:0] cause;
    wire [31:0] pc,g;
    rv32i_soc dut(.clk(clk),.rst(rst),.rx(1'b1),.gpio_in(32'b0),
        .trap(trap),.cause(cause),.trap_pc(pc),.gpio_out(g),.store_commit(commit));
    always @(posedge clk) if(commit) $fatal(1,"unexpected side effect");
    task automatic check_fault(input [31:0] ins,input [3:0] why);
        begin
            rst=1; repeat(2) @(negedge clk);
            dut.u_imem.rom[0]=32'h05500093; // addi x1,x0,85
            dut.u_imem.rom[1]=ins;
            dut.u_imem.rom[2]=32'h20102223; // younger sw x1,516(x0)
            rst=0;
            wait(trap); @(negedge clk);
            if(pc!==4 || cause!==why || g!==0 || dut.rf.regs[1]!==85 || dut.instret_count!==1)
                $fatal(1,"fault instruction %h cause %d pc %h",ins,cause,pc);
        end
    endtask
    initial #10000 $fatal(1,"fault timeout");
    initial begin
        check_fault(32'h40002103,5); // unmapped LW
        check_fault(32'h20102023,7); // SW to GPIO PIN
        check_fault(32'h00202103,4); // unaligned RAM LW
        check_fault(32'h00102123,6); // unaligned RAM SW
        check_fault(32'h20400103,5); // unsupported peripheral LB
        $display("PASS CPU: 5 fault cases, older write retired and younger store suppressed");
        $finish;
    end
endmodule
