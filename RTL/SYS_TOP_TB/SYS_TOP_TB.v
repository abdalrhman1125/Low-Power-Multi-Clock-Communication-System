`timescale 1ns/1ps
module SYS_TB () ; 

// Signals Declaration
reg  REF_CLK , UART_CLK , RST_N , UART_RX_IN ;
wire UART_TX_O , parity_error , framing_error;  

reg TX_CLK ; 

// Parameters 
parameter REF_CLK_PERIOD = 20 ;             //  50 MHz 
parameter UART_CLK_PERIOD = 271.2673611 ;   //  3.6864 MHz 
parameter TX_CLK_PERIOD = (271.2673611 * 32) ;   // Sender Clock Period

initial begin

/////////////////////// Testing Write ///////////////////////

    RST_SYS () ; 

$display 
    ("========================================== Testing Write ==========================================" ) ; 

    RF_Wr_CMD ( 8'b00001000, 8'b00000101) ;    
    check_wr ( 4'b1000, 8'b00000101) ;

    RF_Wr_CMD ( 8'b00001001, 8'b00000110) ;    
    check_wr ( 4'b1001, 8'b00000110) ;

    RF_Wr_CMD ( 8'b00001010, 8'b00000110) ;    
    check_wr ( 4'b1010, 8'b00000110) ;
    
    RF_Wr_CMD ( 8'b00001100, 8'b00000110) ;    
    check_wr ( 4'b1100, 8'b00000110) ;

$display
     ("========================================== Testing Read ==========================================" ) ;

    RF_Rd_CMD ( 8'b00001000) ;     
    check_rd (4'b1000) ; 

    RF_Rd_CMD ( 8'b00001001) ;     
    check_rd (4'b1001) ; 

    RF_Rd_CMD ( 8'b00001010) ;     
    check_rd (4'b1010) ; 

    RF_Rd_CMD ( 8'b00001100) ;     
    check_rd (4'b1100) ; 

$display 
    ("========================================== Testing ALU_W_OP ==========================================" ) ;

    ALU_OPER_W_OP_CMD (8'h02 , 8'h01 , 8'h1) ;
    check_alu_w_op (8'h02 , 8'h01 , 8'h1) ; 

    ALU_OPER_W_OP_CMD (8'h02 , 8'h01 , 8'h2) ;
    check_alu_w_op (8'h02 , 8'h01 , 8'h2) ; 

    ALU_OPER_W_OP_CMD (8'h02 , 8'h01 , 8'h3) ;
    check_alu_w_op (8'h02 , 8'h01 , 8'h3) ; 

    ALU_OPER_W_OP_CMD (8'h02 , 8'h01 , 8'h4) ;
    check_alu_w_op (8'h02 , 8'h01 , 8'h4) ;

$display 
    ("========================================== Testing ALU_W_NOP ========================================== ") ; 

    ALU_OPER_W_NOP_CMD ( 8'h01  ) ; 
    check_alu_w_nop ( 8'h01  ) ; 

    ALU_OPER_W_NOP_CMD ( 8'h02  ) ; 
    check_alu_w_nop ( 8'h02  ) ; 

    ALU_OPER_W_NOP_CMD ( 8'h03  ) ; 
    check_alu_w_nop ( 8'h03  ) ; 

    ALU_OPER_W_NOP_CMD ( 8'h04  ) ; 
    check_alu_w_nop ( 8'h04  ) ; 


    $stop ; 

end


// REF_CLK Generation 
initial begin
    REF_CLK = 1'b0 ; 
    forever #(REF_CLK_PERIOD/2) REF_CLK = ~REF_CLK ; 
end

// UART_CLK Generation 
initial begin
    UART_CLK = 1'b0 ; 
    forever #(UART_CLK_PERIOD/2) UART_CLK = ~UART_CLK ; 
end

// TX_CLK_PERIOD Generation 
initial begin
    TX_CLK = 1'b0 ; 
    forever #(TX_CLK_PERIOD/2) TX_CLK = ~TX_CLK ; 
end

//  DUT Instance 
SYS_TOP Sys_Top (
    .REF_CLK (REF_CLK) , 
    .UART_CLK (UART_CLK) , 
    .RST_N (RST_N) , 
    .UART_RX_IN (UART_RX_IN) , 
    .UART_TX_O (UART_TX_O) , 
    .parity_error (parity_error)  , 
    .framing_error (framing_error)   
) ; 

//  RF_Wr_CMD Command Task
task RF_Wr_CMD ; 

input [7:0] address , data ; 

reg [10:0] cmd ; 
integer i;

begin

    // FiRST_N Frame 
    cmd = {1'b1 , ^(8'hAA), 8'hAA , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end

    // Second Frame 
    cmd = {1'b1 , ^address, address , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ; 
        @(negedge TX_CLK ) ;  
    end

    // Third Frame 
    cmd = {1'b1 , ^data, data , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ; 
        @(negedge TX_CLK ) ;  
    end

end
endtask 


// RF_Rd_CMD Command Task
task RF_Rd_CMD ; 

input [7:0] address  ; 

reg [10:0] cmd ; 
integer i;

begin

    // FiRST_N Frame 
    cmd = {1'b1 , ^(8'hBB), 8'hBB , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ; 
        @(negedge TX_CLK ) ;  
    end

    // Second Frame 
    cmd = {1'b1 , ^address, address , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ; 
        @(negedge TX_CLK ) ;  
    end

end
endtask 


// ALU_OPER_W_OP_CMD Command Task
task ALU_OPER_W_OP_CMD ; 

input [7:0] OP_A , OP_B , ALU_FUN  ; 

reg [10:0] cmd ; 
integer i;

begin

    // FiRST_N Frame 
    cmd = {1'b1 , ^(8'hCC), 8'hCC , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ; 
        @(negedge TX_CLK ) ;  
    end

    // Second Frame 
    cmd = {1'b1 , ^OP_A, OP_A , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end
    
    // Third Frame 
    cmd = {1'b1 , ^OP_B, OP_B , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end
    
    // Fourth Frame 
    cmd = {1'b1 , ^ALU_FUN, ALU_FUN , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end

end
endtask 


// ALU_OPER_W_NOP_CMD Command Task
task ALU_OPER_W_NOP_CMD ; 

input [7:0] ALU_FUN  ; 

reg [10:0] cmd ; 
integer i;

begin

    // FiRST_N Frame 
    cmd = {1'b1 , ^(8'hDD), 8'hDD , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end

    // Second Frame 
    cmd = {1'b1 , ^ALU_FUN, ALU_FUN , 1'b0 } ; 
    for (i = 0 ; i<11 ; i=i+1) begin
        UART_RX_IN = cmd [i] ;
        @(negedge TX_CLK ) ;  
    end

end
endtask 


task RST_SYS ; 

begin
    
    RST_N = 1'b0 ; 
    UART_RX_IN = 1'b1 ; 
    repeat (3) @ (negedge TX_CLK) ;     
    RST_N = 1'b1 ; 
    repeat (3) @ (negedge TX_CLK) ;     

end

endtask


task check_wr ; 

input [3:0] address ; 
input [7:0] data ;

begin 

if (Sys_Top.U0_RegFile.regArr [address] == data) 
    $display ("WRITE TEST PASSED ||| Regfile [ %d ] = %d" ,address , Sys_Top.U0_RegFile.regArr [address] ) ; 
else 
    $display ("WRITE TEST FAILED  |||| DATA_IN = %d  ,,  Regfile [%d] = %d " ,data , address , Sys_Top.U0_RegFile.regArr [address]) ; 

end
endtask


task check_rd ; 

input [3:0] address ; 

reg    [10:0]  gener_out ,expec_out;
reg [7:0] DATA ; 
integer i ; 

begin

DATA = Sys_Top.U0_RegFile.regArr [address]  ; 
@(posedge Sys_Top.UART_TX_Busy ) ; 
for(i=0; i<11; i=i+1)
	begin
		@(negedge TX_CLK) gener_out[i] = UART_TX_O ;
	end

expec_out = {1'b1 , ^DATA , DATA , 1'b0} ; 
if (expec_out == gener_out) 
    $display ("READ TEST PASSED  ||| Regfile [ %d ] = %d " ,address , Sys_Top.U0_RegFile.regArr [address]) ; 
else 
    $display ("READ TEST FAILED |||  DATA_OUT = %d  ,,  Regfile [ %d ] = %d  " , gener_out [8:1] , address , Sys_Top.U0_RegFile.regArr [address] ) ; 

end

endtask


task check_alu_w_op ; 

input [7:0] A , B , ALU_FUN  ; 

reg    [10:0]  gener_out ,expec_out;
reg [15:0] DATA ; 
integer i ; 

begin

@(posedge Sys_Top.UART_TX_Busy ) ; 
for(i=0; i<11; i=i+1) begin
	@(negedge TX_CLK) gener_out[i] = UART_TX_O ;
end

case (ALU_FUN) 
     4'b0000: begin
               DATA = A+B;
              end
     4'b0001: begin
               DATA = A-B;
              end
     4'b0010: begin
               DATA = A*B;
              end
     4'b0011: begin
               DATA = A/B;
              end
     4'b0100: begin
               DATA = A & B;
              end
     4'b0101: begin
               DATA = A | B;
              end
     4'b0110: begin
               DATA = ~ (A & B);
              end
     4'b0111: begin
               DATA = ~ (A | B);
              end     
     4'b1000: begin
               DATA =  (A ^ B);
              end
     4'b1001: begin
               DATA = ~ (A ^ B);
              end           
     4'b1010: begin
              if (A==B)
                 DATA = 'b1;
              else
                 DATA = 'b0;
              end
     4'b1011: begin
               if (A>B)
                 DATA = 'b10;
               else
                 DATA = 'b0;
              end 
     4'b1100: begin
               if (A<B)
                 DATA = 'b11;
               else
                 DATA = 'b0;
              end     
     4'b1101: begin
               DATA = A>>1;
              end
     4'b1110: begin 
               DATA = A<<1;
              end
    default: begin
               DATA = 'b0;
             end
    endcase

expec_out = {1'b1 , ^DATA [7:0] ,DATA [7:0] , 1'b0 } ; 

if (expec_out == gener_out) 
    $display ("ALU_w_OP TEST PASSED  ||| A = %d  , B = %d , ALU_FUN = %d , OUT = %d " , A , B , ALU_FUN , gener_out [8:1] ) ; 
else 
    $display ("ALU_w_OP TEST FAILED   ||| A = %d  , B = %d , ALU_FUN = %d , OUT = %d " , A , B , ALU_FUN , gener_out [8:1] ) ; 

end

endtask


task check_alu_w_nop ; 

input [7:0]  ALU_FUN  ; 

reg    [10:0]  gener_out ,expec_out;
reg [7:0] A , B ; 
reg [15:0] DATA ; 
integer i ; 

begin

@(posedge Sys_Top.UART_TX_Busy ) ; 

A = Sys_Top.U0_RegFile.regArr [4'b0]  ; 
B = Sys_Top.U0_RegFile.regArr [4'b1]  ; 

for(i=0; i<11; i=i+1) begin
	@(negedge TX_CLK) gener_out[i] = UART_TX_O ;
end

case (ALU_FUN) 
     4'b0000: begin
               DATA = A+B;
              end
     4'b0001: begin
               DATA = A-B;
              end
     4'b0010: begin
               DATA = A*B;
              end
     4'b0011: begin
               DATA = A/B;
              end
     4'b0100: begin
               DATA = A & B;
              end
     4'b0101: begin
               DATA = A | B;
              end
     4'b0110: begin
               DATA = ~ (A & B);
              end
     4'b0111: begin
               DATA = ~ (A | B);
              end     
     4'b1000: begin
               DATA =  (A ^ B);
              end
     4'b1001: begin
               DATA = ~ (A ^ B);
              end           
     4'b1010: begin
              if (A==B)
                 DATA = 'b1;
              else
                 DATA = 'b0;
              end
     4'b1011: begin
               if (A>B)
                 DATA = 'b10;
               else
                 DATA = 'b0;
              end 
     4'b1100: begin
               if (A<B)
                 DATA = 'b11;
               else
                 DATA = 'b0;
              end     
     4'b1101: begin
               DATA = A>>1;
              end
     4'b1110: begin 
               DATA = A<<1;
              end
    default: begin
               DATA = 'b0;
             end
    endcase

expec_out = {1'b1 , ^DATA [7:0] ,DATA [7:0] , 1'b0 } ; 

if (expec_out == gener_out) 
    $display ("ALU_w_NOP TEST PASSED  ||| A = %d  , B = %d , ALU_FUN = %d , OUT = %d " , Sys_Top.U0_RegFile.regArr [4'b0]
     , Sys_Top.U0_RegFile.regArr [4'b1] , ALU_FUN , gener_out [8:1]) ; 
else 
    $display ("ALU_w_NOP TEST FAILED A = %d  , B = %d , ALU_FUN = %d , OUT = %d " , Sys_Top.U0_RegFile.regArr [4'b0]
     , Sys_Top.U0_RegFile.regArr [4'b1] , ALU_FUN , gener_out [8:1]) ; 

end

endtask






endmodule