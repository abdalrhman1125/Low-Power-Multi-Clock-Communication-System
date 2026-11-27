module SYS_CTRL (

    input  CLK, RST, OUT_Valid, RdData_Valid, RX_D_VLD, FIFO_FULL ,
    input  [15:0] ALU_OUT,
    input  [7:0] RdData, RX_P_DATA ,
    output reg EN, CLK_EN, WrEn, RdEn, TX_D_VLD, clk_div_en, 
    output reg [3:0] ALU_FUN, Address,
    output reg [7:0] WrData, TX_P_DATA

) ; 

//  Internal Signals
reg [3:0] address_reg ; 
reg [3:0] cs , ns ; 

// States 
parameter IDLE  = 0 ;

parameter RF_Wr_CMD  = 1 ;
parameter RF_Wr_Addr  = 2 ;
parameter RF_Wr_Data  = 3 ;

parameter RF_Rd_CMD  = 4 ;
parameter RF_Rd_Addr  = 5 ;
parameter RF_Rd_TX  = 6 ;

parameter ALU_OPER_W_OP_CMD  = 7 ;
parameter OP_A  = 8 ;
parameter OP_B  = 9 ;
parameter ALU_FUN_W_OP  = 10 ;
parameter ALU_TX_W_OP  = 11 ;

parameter ALU_OPER_W_NOP_CMD  = 12 ;
parameter ALU_FUN_W_NOP  = 13 ;
parameter ALU_TX_W_NOP  = 14 ;



//  FSM States
/*typedef enum  { IDLE ,                                                       //  IDLE State
                RF_Wr_CMD , RF_Wr_Addr , RF_Wr_Data ,                        //  First Command
                RF_Rd_CMD , RF_Rd_Addr , RF_Rd_TX ,                            //  Second Command
                ALU_OPER_W_OP_CMD , OP_A , OP_B , ALU_FUN_W_OP, ALU_TX_W_OP ,  //  Third Command
                ALU_OPER_W_NOP_CMD ,ALU_FUN_W_NOP , ALU_TX_W_NOP } state ;   //  Fourth Command

//  States Registers
state  cs , ns ; 
*/


//  CS Transitions 
always @ (posedge CLK or negedge RST) begin
    if (!RST) 
        cs <= IDLE ; 
    else 
        cs <= ns ; 
end 


//  Next State Logic 
always @ (*) begin
    case (cs)
        //  IDLE State
        IDLE : begin
            if (RX_D_VLD) begin
                case (RX_P_DATA) 
                    8'hAA : ns = RF_Wr_CMD ; 
                    8'hBB : ns = RF_Rd_CMD ; 
                    8'hCC : ns = ALU_OPER_W_OP_CMD ; 
                    8'hDD : ns = ALU_OPER_W_NOP_CMD ;
                    default : ns = IDLE ; 
                endcase
            end

            else 
                ns = IDLE ; 
        end

        // Register File Write command 
        RF_Wr_CMD : begin 
           if (RX_D_VLD) 
                ns = RF_Wr_Addr ; 
            else 
                ns = RF_Wr_CMD ;
        end

        RF_Wr_Addr : begin 
           if (RX_D_VLD) 
                ns = RF_Wr_Data ; 
            else 
                ns = RF_Wr_Addr ;
        end

        RF_Wr_Data : begin 
           if (RX_D_VLD) begin 
                 case (RX_P_DATA) 
                    8'hAA : ns = RF_Wr_CMD ; 
                    8'hBB : ns = RF_Rd_CMD ; 
                    8'hCC : ns = ALU_OPER_W_OP_CMD ; 
                    8'hDD : ns = ALU_OPER_W_NOP_CMD ;
                    default : ns = IDLE ; 
                endcase
           end
            else 
                ns = IDLE ;
        end
       

        // Register File Read command 
        RF_Rd_CMD : begin 
           if (RX_D_VLD) 
                ns = RF_Rd_Addr ; 
            else 
                ns = RF_Rd_CMD ;
        end

        RF_Rd_Addr : begin 
            ns = RF_Rd_TX ; 
        end

        RF_Rd_TX : begin 
           if (RX_D_VLD) begin 
                 case (RX_P_DATA) 
                    8'hAA : ns = RF_Wr_CMD ; 
                    8'hBB : ns = RF_Rd_CMD ; 
                    8'hCC : ns = ALU_OPER_W_OP_CMD ; 
                    8'hDD : ns = ALU_OPER_W_NOP_CMD ;
                    default : ns = IDLE ; 
                endcase
           end
            else 
                ns = IDLE ;
        end 

        //  ALU Operation command with operand
        ALU_OPER_W_OP_CMD : begin 
           if (RX_D_VLD) 
                ns = OP_A ; 
            else 
                ns = ALU_OPER_W_OP_CMD ;
        end 

        OP_A : begin 
           if (RX_D_VLD) 
                ns = OP_B ; 
            else 
                ns = OP_A ;
        end 

        OP_B : begin 
           if (RX_D_VLD) 
                ns = ALU_FUN_W_OP ; 
            else 
                ns = OP_B ;
        end 

        ALU_FUN_W_OP : begin 
            ns = ALU_TX_W_OP ; 
        end 

        ALU_TX_W_OP : begin 
          if (RX_D_VLD) begin 
                 case (RX_P_DATA) 
                    8'hAA : ns = RF_Wr_CMD ; 
                    8'hBB : ns = RF_Rd_CMD ; 
                    8'hCC : ns = ALU_OPER_W_OP_CMD ; 
                    8'hDD : ns = ALU_OPER_W_NOP_CMD ;
                    default : ns = IDLE ; 
                endcase
           end
            else 
                ns = IDLE ;
        end 

        //  ALU Operation command with No operand 
        ALU_OPER_W_NOP_CMD : begin 
           if (RX_D_VLD) 
                ns = ALU_FUN_W_NOP ; 
            else 
                ns = ALU_OPER_W_NOP_CMD ;
        end 

        ALU_FUN_W_NOP : begin 
            ns = ALU_TX_W_NOP ; 
        end 

        ALU_TX_W_NOP : begin 
           if (RX_D_VLD) begin 
                 case (RX_P_DATA) 
                    8'hAA : ns = RF_Wr_CMD ; 
                    8'hBB : ns = RF_Rd_CMD ; 
                    8'hCC : ns = ALU_OPER_W_OP_CMD ; 
                    8'hDD : ns = ALU_OPER_W_NOP_CMD ;
                    default : ns = IDLE ; 
                endcase
           end
            else 
                ns = IDLE ;
        end 
        default : ns = IDLE ; 
    endcase
end

//  OUTPUT LOGIC 
always @(*) begin

    // Default Ouputs 
    EN = 1'b0 ; 
    CLK_EN = 1'b0 ; 
    WrEn = 1'b0 ; 
    RdEn = 1'b0 ; 
    TX_D_VLD = 1'b0 ; 
    clk_div_en = 1'b1 ; 
    ALU_FUN = 4'b1111 ; 
    WrData = 8'b0 ; 
    TX_P_DATA = 8'b0 ; 
    Address = 4'b0 ; 

    case (cs)
        //  IDLE State
        IDLE : begin
            
            //  Deafult Outputs
             
        end
//============================================================================================================================//
        // Register File Write command 
        RF_Wr_CMD :  begin

            //  Deafult Outputs

        end 

        RF_Wr_Addr : begin

            // Address registered in address_reg 

        end

        RF_Wr_Data : begin

            Address = address_reg ; 
            WrData = RX_P_DATA ; 
            WrEn = 1'b1 ;   

        end 
//============================================================================================================================//
        // Register File Read command 
        RF_Rd_CMD : begin

            //  Default Outputs

        end

        RF_Rd_Addr : begin

            RdEn = 1'b1 ; 
            Address = RX_P_DATA ; 

        end

        RF_Rd_TX : begin
            if (RdData_Valid && !FIFO_FULL ) begin
                TX_D_VLD = 1'b1 ; 
                TX_P_DATA = RdData ;    
            end
            else begin
                TX_D_VLD = 1'b0 ; 
                TX_P_DATA = 8'b0 ; 
            end
        end 
//============================================================================================================================//
        //  ALU Operation command with operand
        ALU_OPER_W_OP_CMD : begin

            // Default Outputs

        end 

        OP_A : begin
            
            if (!RX_D_VLD) begin
                WrData = RX_P_DATA ; 
                WrEn = 1'b1 ; 
                Address = 4'b0 ; 
            end
            else begin
                WrData = RX_P_DATA ; 
                WrEn = 1'b0 ; 
                Address = 4'b0 ; 
            end

        end

        OP_B : begin
            
            if (!RX_D_VLD) begin
                WrData = RX_P_DATA ; 
                WrEn = 1'b1 ; 
                Address = 4'b1 ; 
            end
            else begin
                WrData = RX_P_DATA ; 
                WrEn = 1'b0 ; 
                Address = 4'b1 ; 
            end

        end 

        ALU_FUN_W_OP : begin
           
            ALU_FUN = RX_P_DATA ; 
            EN = 1'b1 ; 
            CLK_EN = 1'b1 ; 

        end

        ALU_TX_W_OP : begin

            if (OUT_Valid && !FIFO_FULL ) begin
                TX_D_VLD = 1'b1 ; 
                TX_P_DATA = ALU_OUT ;    
            end
            else begin
                TX_D_VLD = 1'b0 ; 
                TX_P_DATA = 8'b0 ; 
            end         

        end
//============================================================================================================================//
        //  ALU Operation command with No operand 
        ALU_OPER_W_NOP_CMD :  begin

            // Default Outputs

        end 

        ALU_FUN_W_NOP : begin

            ALU_FUN = RX_P_DATA ; 
            EN = 1'b1 ; 
            CLK_EN = 1'b1 ; 

        end
 
        ALU_TX_W_NOP : begin

            if (OUT_Valid && !FIFO_FULL ) begin
                TX_D_VLD = 1'b1 ; 
                TX_P_DATA = ALU_OUT ;    
            end
            else begin
                TX_D_VLD = 1'b0 ; 
                TX_P_DATA = 8'b0 ; 
            end        
        end
//============================================================================================================================//
        default : begin
            EN = 1'b0 ; 
            CLK_EN = 1'b0 ; 
            WrEn = 1'b0 ; 
            RdEn = 1'b0 ; 
            TX_D_VLD = 1'b0 ; 
            clk_div_en = 1'b0 ; 
            ALU_FUN = 4'b1111 ; 
            WrData = 8'b0 ; 
            TX_P_DATA = 8'b0 ; 
            Address = 4'b0 ; 
        end
    endcase
end

//  Registering address for RF_Wr_Addr Command
always @ (posedge CLK or negedge RST ) begin 
    if (!RST) 
        address_reg <= 4'b0 ; 
    else begin
        if (cs == RF_Wr_Addr && !RX_D_VLD )
            address_reg <= RX_P_DATA ; 
    end

end

endmodule