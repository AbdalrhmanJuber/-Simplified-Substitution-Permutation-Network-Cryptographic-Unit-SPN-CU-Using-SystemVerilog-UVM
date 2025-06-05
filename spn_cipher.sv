module spn_cipher
(
    input  logic        clk,   
    input  logic        rst,          
    input  logic [1:0]  opcode,      
    input  logic [15:0] data_in,   
    input  logic [31:0] skey,       

    output logic [15:0] data_out,   
    output logic [1:0]  valid        

);

function automatic logic [15:0] key_compute(
    input logic [31:0] skey, 
    input logic [3:0] round   
);
    // Compute the key for the given round
    case(round)
        4'h0: key_compute = {skey[7:0], skey[23:16]};
        4'h1: key_compute = {skey[15:0]};
        4'h2: key_compute = {skey[7:0], skey[31:24]};
        4'h3: key_compute = {skey[15:8], skey[31:24]};
        default: key_compute = 16'h0; // Default case for other round values
    endcase
endfunction


//======================================================================
//  S-BOX helper – chooses forward or inverse based on opcode
//======================================================================

// Hoist the 4-bit S-Box helpers
function automatic logic [3:0] sbox4_fwd(input logic [3:0] x);
    case (x)
        4'h0: sbox4_fwd = 4'hE;
        4'h1: sbox4_fwd = 4'h4;
        4'h2: sbox4_fwd = 4'hD;
        4'h3: sbox4_fwd = 4'h1;
        4'h4: sbox4_fwd = 4'h2;
        4'h5: sbox4_fwd = 4'hF;
        4'h6: sbox4_fwd = 4'hB;
        4'h7: sbox4_fwd = 4'h8;
        4'h8: sbox4_fwd = 4'h3;
        4'h9: sbox4_fwd = 4'hA;
        4'hA: sbox4_fwd = 4'h6;
        4'hB: sbox4_fwd = 4'hC;
        4'hC: sbox4_fwd = 4'h5;
        4'hD: sbox4_fwd = 4'h9;
        4'hE: sbox4_fwd = 4'h0;
        4'hF: sbox4_fwd = 4'h7;
    endcase
endfunction

function automatic logic [3:0] sbox4_inv(input logic [3:0] x);
    case (x)
        4'hE: sbox4_inv = 4'h0;
        4'h4: sbox4_inv = 4'h1;
        4'hD: sbox4_inv = 4'h2;
        4'h1: sbox4_inv = 4'h3;
        4'h2: sbox4_inv = 4'h4;
        4'hF: sbox4_inv = 4'h5;
        4'hB: sbox4_inv = 4'h6;
        4'h8: sbox4_inv = 4'h7;
        4'h3: sbox4_inv = 4'h8;
        4'hA: sbox4_inv = 4'h9;
        4'h6: sbox4_inv = 4'hA;
        4'hC: sbox4_inv = 4'hB;
        4'h5: sbox4_inv = 4'hC;
        4'h9: sbox4_inv = 4'hD;
        4'h0: sbox4_inv = 4'hE;
        4'h7: sbox4_inv = 4'hF;
    endcase
endfunction

function automatic logic [15:0] sbox16_op
(
    input logic [15:0] word_in,
    input logic [1:0]  opcode
);
    logic [15:0] out_word;
    for (int i = 0; i < 4; i++) begin
        logic [3:0] nib = word_in[i*4 +: 4];
        case (opcode)
            2'b01: out_word[i*4 +: 4] = sbox4_fwd(nib);
            2'b10: out_word[i*4 +: 4] = sbox4_inv(nib);
            2'b00: out_word[i*4 +: 4] = nib;
            default: out_word[i*4 +: 4] = 4'hX;
        endcase
    end
    sbox16_op = out_word;
endfunction


//======================================================================
//  P-BOX helper – forward or inverse chosen by opcode
//======================================================================

// Hoist the 16-bit P-Box helpers
function automatic logic [15:0] pbox16_fwd(input logic [15:0] x);
    pbox16_fwd = {x[7:0], x[15:8]};
endfunction

function automatic logic [15:0] pbox16_inv(input logic [15:0] x);
    pbox16_inv = {x[7:0], x[15:8]};
endfunction

function automatic logic [15:0] pbox16_op
(
    input logic [15:0] word_in,
    input logic [1:0]  opcode
);
    case (opcode)
        2'b01: pbox16_op = pbox16_fwd(word_in);
        2'b10: pbox16_op = pbox16_inv(word_in);
        2'b00: pbox16_op = word_in;
        default: pbox16_op = 16'hXXXX;
    endcase
endfunction

//======================================================================
//  SPN Cipher Core
//======================================================================

always_ff @(posedge clk or posedge rst) begin
    logic [15:0] state; // Move declaration to beginning of block
    
    if (rst) begin
        data_out <= 16'h0;
        valid <= 2'b00; // no valid output
    end else begin
        case (opcode)
            2'b01: begin // Encrypt
                state = data_in;
                state = state ^ key_compute(skey, 0);
                for (int round = 1; round < 3; round++) begin
                    state = state ^ key_compute(skey, round); // AddRoundKey
                    state = sbox16_op(state, opcode);         // SubBytes
                    state = pbox16_op(state, opcode);         // ShiftRows
                end
                state = sbox16_op(state, opcode);
                data_out = state ^ key_compute(skey, 3); // Final AddRoundKey
                valid = 2'b01; // ENC done
            end
            2'b10: begin   // Decrypt
            state = data_in;

            state = state ^ key_compute(skey, 3); 
            state = sbox16_op(state, opcode);     

            for (int round = 2; round >= 1; round--) begin
                state = pbox16_op(state, opcode);        
                state = sbox16_op(state, opcode);        
                state = state ^ key_compute(skey, round); 
            end

            data_out = state ^ key_compute(skey, 0);     
            valid    = 2'b10;                             
            end
            2'b00: begin // Idle
                data_out = data_in; // passthrough
                valid = 2'b00; // no valid output
            end
            default: begin // Undefined operation
                data_out = 16'hXXXX; // undefined output
                valid = 2'b11; // internal error or undefined operation
            end
        endcase
    end
end
endmodule