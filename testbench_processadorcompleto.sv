module testbench;

logic clk;

top processador(
.clk(clk)


);

	initial begin
		$readmemh("../../loopatecem.hex", processador.instrArray);
		clk = 0;
		processador.pcRst = 1; // reseta pc
		#10 processador.pcRst = 0; // sai do reset
	end //initial

	
	always #5 clk = ~clk; //clock de 10ns de periodo


endmodule