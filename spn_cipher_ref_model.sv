
`include "uvm_macros.svh"
import uvm_pkg::*;

class spn_cipher_ref_model extends uvm_object;
  `uvm_object_utils(spn_cipher_ref_model)
  
  function new(string name = "spn_cipher_ref_model");
    super.new(name);
  endfunction : new
  
  // Key computation function
  function bit [15:0] key_compute(bit [31:0] skey, int round);
    case(round)
      0: return {skey[7:0], skey[23:16]};
      1: return {skey[15:0]};
      2: return {skey[7:0], skey[31:24]};
      3: return {skey[15:8], skey[31:24]};
      default: return 16'h0;
    endcase
  endfunction
  
  // S-Box functions
  function bit [3:0] sbox4_fwd(bit [3:0] x);
    case (x)
      4'h0: return 4'hE;
      4'h1: return 4'h4;
      4'h2: return 4'hD;
      4'h3: return 4'h1;
      4'h4: return 4'h2;
      4'h5: return 4'hF;
      4'h6: return 4'hB;
      4'h7: return 4'h8;
      4'h8: return 4'h3;
      4'h9: return 4'hA;
      4'hA: return 4'h6;
      4'hB: return 4'hC;
      4'hC: return 4'h5;
      4'hD: return 4'h9;
      4'hE: return 4'h0;
      4'hF: return 4'h7;
    endcase
  endfunction
  
  function bit [3:0] sbox4_inv(bit [3:0] x);
    case (x)
      4'hE: return 4'h0;
      4'h4: return 4'h1;
      4'hD: return 4'h2;
      4'h1: return 4'h3;
      4'h2: return 4'h4;
      4'hF: return 4'h5;
      4'hB: return 4'h6;
      4'h8: return 4'h7;
      4'h3: return 4'h8;
      4'hA: return 4'h9;
      4'h6: return 4'hA;
      4'hC: return 4'hB;
      4'h5: return 4'hC;
      4'h9: return 4'hD;
      4'h0: return 4'hE;
      4'h7: return 4'hF;
    endcase
  endfunction
  
  function bit [15:0] sbox16_op(bit [15:0] word_in, bit [1:0] opcode);
    bit [15:0] out_word;
    for (int i = 0; i < 4; i++) begin
      bit [3:0] nib = word_in[i*4 +: 4];
      case (opcode)
        2'b01: out_word[i*4 +: 4] = sbox4_fwd(nib);
        2'b10: out_word[i*4 +: 4] = sbox4_inv(nib);
        2'b00: out_word[i*4 +: 4] = nib;
        default: out_word[i*4 +: 4] = 4'hX;
      endcase
    end
    return out_word;
  endfunction
  
  // P-Box functions
  function bit [15:0] pbox16_fwd(bit [15:0] x);
    return {x[7:0], x[15:8]};
  endfunction
  
  function bit [15:0] pbox16_inv(bit [15:0] x);
    return {x[7:0], x[15:8]};
  endfunction
  
  function bit [15:0] pbox16_op(bit [15:0] word_in, bit [1:0] opcode);
    case (opcode)
      2'b01: return pbox16_fwd(word_in);
      2'b10: return pbox16_inv(word_in);
      2'b00: return word_in;
      default: return 16'hXXXX;
    endcase
  endfunction
  
  // Encryption function
  function bit [15:0] encrypt(bit [15:0] data_in, bit [31:0] skey);
    bit [15:0] state;
    state = data_in;
    
    state = state ^ key_compute(skey, 0);
    for (int round = 1; round < 3; round++) begin
      state = state ^ key_compute(skey, round);
      state = sbox16_op(state, 2'b01);
      state = pbox16_op(state, 2'b01);
    end
    state = sbox16_op(state, 2'b01);
    return state ^ key_compute(skey, 3);
  endfunction
  
  // Decryption function
  function bit [15:0] decrypt(bit [15:0] data_in, bit [31:0] skey);
    bit [15:0] state;
    state = data_in;
    
    state = state ^ key_compute(skey, 3);
    state = sbox16_op(state, 2'b10);
    
    for (int round = 2; round >= 1; round--) begin
      state = pbox16_op(state, 2'b10);
      state = sbox16_op(state, 2'b10);
      state = state ^ key_compute(skey, round);
    end
    
    return state ^ key_compute(skey, 0);
  endfunction
  
endclass