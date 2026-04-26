module top(
input logic clk
);

// comecando pelo pc
logic [31:0] pc = 32'h00001000; // estado inicial do pc segundo david money harris
logic [31:0] pcNext; 
logic pcRst = 0;


	always_ff @(posedge clk) begin


			if(pcRst) begin
				pc <= 32'd0;
			end //if reset
				else
					pc <= pcNext;

	end//pc

	
	//PC next 
logic [31:0] immExt;
logic pcSrc;

	always_comb begin
	if(pcSrc)
		pcNext = pc + immExt;
			else
				pcNext = pc + 4;
	end// pcNext
	

	
	
	
	
	
// instruction memory
//entrada -> pc
logic [31:0] instr;


logic[31:0] instrArray [127:0];

always_comb begin

instr = instrArray[pc >> 2]; //divide por 4

end//instruct memory


	

	


//register file
logic [31:0] regFile [31:0]; //32 registradores de 32 bits

//entradas

logic regWrite;
logic fileRst;
logic [4:0] A1; // 5 bits de endereco para os 32 registradores
logic [4:0] A2;
logic [4:0] A3;

assign A1 = instr[19:15];
assign A2 = instr[24:20];
assign A3 = instr[11:7];

logic [31:0] WD3;
logic [31:0] srcA;
logic [31:0] srcB;

logic aluSrc; //controle

	always_comb begin
		//verifica, se for o x0, coloca 0, se nao coloca o valor que esta no registrador
		srcA = (A1 == 5'b0) ? 32'b0 : regFile[A1];


			if(!aluSrc) srcB = (A2 == 5'b0) ? 32'b0 : regFile[A2];
				else
					srcB = immExt;
	end


logic [31:0] result;
assign WD3 = result;

	always_ff @(posedge clk)begin

	
		if(regWrite && A3 != 5'b0) begin 
			regFile[A3] <= WD3;
		end //if write enable
		
		

	end//register file

	
	
	

//IMMEDIATE EXTEND

logic [1:0] immSrc;

	always_comb begin
		case (immSrc)
			2'b00 : // tipo I
				immExt = {{20{instr[31]}}, instr[31:20]};
			2'b10 : //tipo B
				immExt = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
			default: 
				immExt = 32'hxxxxxxxx; //so pra indicar erro
		endcase
	end //immediate extend


	
//ALU

logic [31:0] aluResult;
logic [2:0] aluControl; // controle
logic zero;
assign zero = (aluResult == 32'b0);

	always_comb begin
		case (aluControl)
			3'b 000 : //add
				aluResult = srcA + srcB;
			3'b 001 : //sub
				aluResult = srcA - srcB;
			3'b 010 :  //and
				aluResult = 32'bxxxxxxx; // nao fiz ainda
			3'b 011 : // or
				aluResult = 32'bxxxxxxx; // nao fiz ainda
			3'b 101 : //slt
				aluResult = 32'bxxxxxxx; // nao fiz ainda
			default: 
				aluResult = 32'bxxxxxxx; // so pra deixar claro que houve erro
		endcase
	end //alu
	

//data memory

logic [31:0] dataMemory [63:0];

logic [31:0] readData;
logic memWrite; // controle
logic [31:0] A;
logic [31:0] WD;

assign WD = regFile[A2];
assign A = aluResult;

	always_ff @(posedge clk) begin
		if(memWrite)
			dataMemory[A >> 2] <= WD;
	end //data mem

assign readData = dataMemory[A >> 2];

logic resultSrc;

	always_comb begin
		if(resultSrc)
			result = readData;
			else
				result = aluResult;
	end // mux data mem



//control unit 




	always_comb begin
			pcSrc      = 0;
    		resultSrc  = 0;
			memWrite   = 0;
			aluControl = 3'b000;
			aluSrc     = 0;
			immSrc     = 2'b00;
			regWrite   = 0;

		case (instr[6:0])	
			7'b0010011 : begin // addi
				pcSrc = 0;
				resultSrc = 0;
				memWrite = 0;
				aluControl = 3'b 000; // 000 soma
				aluSrc = 1; // vai vir da propria instruncao pois eh um addi
				immSrc = 2'b 00; // tipo I
				regWrite = 1;
			end // addi
		        7'b1100011 : begin // bne
				pcSrc = ~zero;
				resultSrc = 0;
				memWrite = 0;
				aluControl = 3'b 001; 
				aluSrc = 0; 
				immSrc = 2'b 10; 
				regWrite = 0;
	        end //bne


        default: 
;
    	endcase
	end // control unit
















endmodule