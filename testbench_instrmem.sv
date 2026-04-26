module testbench;
logic clk;

	top processador(.clk(clk));
	
	
	initial begin
		$readmemh("program.hex", processador.instrArray);
		clk = 0;
	end //initial
	
	
	
	always #5 clk = ~clk; //clock de 10ns de periodo
	

endmodule