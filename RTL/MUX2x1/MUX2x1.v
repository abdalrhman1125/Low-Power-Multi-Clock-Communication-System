module MUX2x1 (
    
    input S1 , S2 , SEL , 
    output OUT 

) ; 

always @(*) begin
    if (SEL) 
        OUT = S2 ; 
    else 
        OUT = S1 ;
end

endmodule