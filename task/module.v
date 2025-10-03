module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);

wire [63:0] State [10:0];
wire [63:0] Key [10:0];
AddRoundKey x(plaintext,secretKey,State[0]);
assign Key[0] = secretKey;
generate
    genvar i;
    for(i=1; i<=10; i=i+1) begin
        NextKey l(Key[i-1],Key[i]);
        Round r(State[i-1],Key[i],State[i]);
    end
endgenerate
assign ciphertext = State[10];
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);

wire [63:0] SubBytes,Shift;
generate 
    genvar i;
    for (i=0; i<61; i=i+4) begin
        SBox b(currentState[(i+3):i],SubBytes[(i+3):i]) ;
    end
endgenerate

ShiftRows p(SubBytes,Shift) ;
AddRoundKey n(Shift,roundKey,nextState) ;
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);

assign out[0] = ((in[3]&in[2])&in[1]) | (in[2] & (~in[0])) | ((in[3] & in[1])&(~in[0])) | ((in[0] & (~in[3]))&(~in[1])) ;
assign out[1] = ((~in[1])&(~in[2])&in[3]) | ((~in[1]) & (~in[2]) & (~in[3])) | ((~in[1])&in[0]&(~in[3])) | (in[3]&(~in[2])&(~in[0])) | (in[3] & in[0] & (~in[1])) | ((~in[3])&in[2]&in[1]&(~in[0]));
assign out[2] = ((~in[3])&(~in[0])&(~in[1])) | (in[3]&in[2]&(~in[1])) | (in[3]&(~in[2])&in[1]) | ((~in[0])&(~in[3])&in[2]) | (in[0]&in[1]&(~in[2]));
assign out[3] = ((~in[3])&in[2]&(~in[1])&(~in[0])) | ((~in[2])&(~in[0])&(~in[1])&in[3]) | (in[0]&(~in[1])&(~in[2])&(~in[3])) | (~in[3]&in[2]&in[1]) | (in[0]&in[1]&in[3]) | (in[3]&in[2]&in[0]);

endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);

generate 
    genvar i;
    for (i=0; i<64; i=i+1) begin
        assign nextKey[i] = currentKey[(64+i-4)%64]; 
    end
endgenerate   
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);

    assign nextState[3:0] = currentState[3:0] ;
    assign nextState[7:4] = currentState[7:4] ;
    assign nextState[11:8] = currentState[11:8] ;
    assign nextState[15:12] = currentState[15:12] ;

    assign nextState[19:16] = currentState[23:20] ;
    assign nextState[23:20] = currentState[27:24] ;
    assign nextState[27:24] = currentState[31:28] ;
    assign nextState[31:28] = currentState[19:16] ;

    assign nextState[35:32] = currentState[43:40] ;
    assign nextState[39:36] = currentState[47:44] ;
    assign nextState[43:40] = currentState[35:32] ;
    assign nextState[47:44] = currentState[39:36] ;

    assign nextState[51:48] = currentState[63:60] ;
    assign nextState[55:52] = currentState[51:48] ;
    assign nextState[59:56] = currentState[55:52] ;
    assign nextState[63:60] = currentState[59:56] ;

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);

    assign nextState = currentState^roundKey ; 

endmodule
