

`timescale 1ns/1ps 
module multiplier32FP(
    input logic [31:0] a_i,        // Operando 1 (IEEE 754)
    input logic [31:0] b_i,        // Operando 2 (IEEE 754)
    input logic clk,               // Clock
    input logic rst_n,             // Reset assíncrono
    input logic start_i,           // Sinal de início
    output logic [31:0] product_o, // Resultado (IEEE 754)
    output logic nan_o,            // Flag para NaN
    output logic overflow_o,       // Flag para Overflow
    output logic underflow_o,      // Flag para Underflow
    output logic done_o,           // Sinal de conclusão
    output logic infinit_o         // Flag para Infinito
);

    // Definição dos estados da FSM
    typedef enum logic [2:0] {
        IDLE,
        EXTRACT,
        SPECIAL_CASES,
        MULTIPLY,
        NORMALIZE,
        FINALIZE,
        OUTPUT
    } state_t;

    state_t current_state, next_state;

    // Registradores internos
    logic [31:0] product_o_ff;
    logic done_o_ff;
    
    // Variáveis intermediárias
    logic sign_a, sign_b, sign_result, sign_a_current, sign_b_current,sign_result_current; 
    logic [7:0] exp_a, exp_b, exp_a_current, exp_b_current; 
    logic signed [9:0]exp_result, exp_result_current; 
    logic [23:0] mant_a, mant_b, mant_result, mant_a_current, mant_b_current; 
    logic [22:0] mant_result_current;
    logic [47:0] mant_mult, mant_mult_current;

    // Flags para casos especiais
    logic is_nan_a, is_nan_b, is_inf_a, is_inf_b, is_zero_a, is_zero_b,is_nan_a_current, is_nan_b_current,is_inf_a_current, is_inf_b_current, is_zero_a_current, is_zero_b_current,
    is_subn_a_b, is_subn_a_b_current, nan_o_current, overflow_o_current, underflow_o_current, infinit_o_current; 
  
    // Estado inicial e transições síncronas
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= IDLE;
            product_o <= 32'd0;
            done_o <= 1'b0;
            sign_a_current <= 1'b0;;
            sign_b_current <= 1'b0;; 
            exp_a_current <= 8'b0;  
            exp_b_current <= 8'b0;
            mant_a_current<= 24'b0;; 
            mant_b_current<= 24'b0;; 
            mant_mult_current <= 48'b0;
            exp_result_current <= 10'b0;
            sign_result_current <= 1'b0;
            mant_result_current <= 23'b0;
            is_subn_a_b_current <= 1'b0; 
            is_nan_a_current <= 1'b0;
            is_nan_b_current <= 1'b0;
            is_inf_a_current <= 1'b0; 
            is_inf_b_current <= 1'b0; 
            is_zero_a_current <= 1'b0; 
            is_zero_b_current <= 1'b0;
            nan_o_current <= 1'b0;
            overflow_o_current <= 1'b0;
            underflow_o_current<= 1'b0;
            infinit_o_current <=  1'b0;
  
        end else begin
            current_state <= next_state;
            product_o <= product_o_ff;
            done_o <= done_o_ff;
            sign_a_current <= sign_a;
            sign_b_current <= sign_b; 
            exp_a_current <= exp_a;  
            exp_b_current <= exp_b;
            mant_a_current<= mant_a; 
            mant_b_current<= mant_b; 
            mant_mult_current <= mant_mult ;
            exp_result_current <= exp_result;
            sign_result_current <= sign_result;
            mant_result_current <= mant_result ;
            is_subn_a_b_current <= is_subn_a_b;
            is_nan_a_current <= is_nan_a ;
            is_nan_b_current <= is_nan_b ;
            is_inf_a_current <= is_inf_a ; 
            is_inf_b_current <= is_inf_b; 
            is_zero_a_current <= is_zero_a ; 
            is_zero_b_current <= is_zero_b;
            nan_o_current <= nan_o;
            overflow_o_current <= overflow_o;
            underflow_o_current<= underflow_o;
            infinit_o_current <=  infinit_o;
  
        end
    end

    // Transições da FSM
    always_comb begin
        // Valor default para next_state
        next_state = current_state;
        
        case (current_state)
            IDLE: begin
                if (start_i) next_state = EXTRACT;
            end
            EXTRACT: begin
                next_state = SPECIAL_CASES;
            end
            SPECIAL_CASES: begin
                if (is_nan_a || is_nan_b || is_inf_a || is_inf_b || is_zero_a || is_zero_b)
                    next_state = OUTPUT;
                else
                    next_state = MULTIPLY;
            end
            MULTIPLY: begin
    
                next_state = NORMALIZE;
            end
            NORMALIZE: begin
              
            next_state = FINALIZE;
            end
            FINALIZE: begin
                next_state = OUTPUT;
            end
            OUTPUT: begin
                next_state = IDLE;
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end

    // Lógica combinacional para processamento
    always_comb begin
        // Valores default
        product_o_ff = product_o;
        done_o_ff = 1'b0;
        nan_o = nan_o_current;
        overflow_o = overflow_o_current;
        underflow_o = underflow_o_current;
        infinit_o = infinit_o_current;
        sign_a = sign_a_current;
        sign_b = sign_b_current;
        exp_a =  exp_a_current;         
        exp_b =  exp_b_current; 
        mant_a =  mant_a_current; 
        mant_b  = mant_b_current;
        is_nan_a =  is_nan_a_current;
        is_nan_b =  is_nan_b_current;
        is_inf_a =  is_inf_a_current; 
        is_inf_b =  is_inf_b_current; 
        is_zero_a =  is_zero_a_current; 
        is_zero_b =  is_zero_b_current; 
        mant_mult =  mant_mult_current;
        exp_result =  exp_result_current;
        sign_result = sign_result_current; 
        mant_result =  mant_result_current;
        is_subn_a_b =  is_subn_a_b_current; 

        case (current_state)
            IDLE: begin 

            product_o_ff = product_o;
            done_o_ff = 1'b0;
            nan_o = 1'b0;
            overflow_o = 1'b0;
            underflow_o = 1'b0;
            infinit_o = 1'b0;
               
            end

            EXTRACT: begin
                // Extração dos componentes dos operandos IEEE 754
                sign_a = a_i[31];
                sign_b = b_i[31];
                exp_a =  a_i[30:23]; 
                exp_b =  b_i[30:23]; 
                mant_a = (exp_a == 8'b0) ? {1'b0, a_i[22:0]} : {1'b1, a_i[22:0]};
                mant_b = (exp_b == 8'b0) ? {1'b0, b_i[22:0]} : {1'b1, b_i[22:0]};

            end

            SPECIAL_CASES: begin

                // Identificação de casos especiais
                is_nan_a = (exp_a == 8'hFF) && (a_i[22:0] != 23'b0);
                is_nan_b = (exp_b == 8'hFF) && (b_i[22:0] != 23'b0);
                is_inf_a = (exp_a == 8'hFF) && (a_i[22:0] == 23'b0);
                is_inf_b = (exp_b == 8'hFF) && (b_i[22:0] == 23'b0);
                is_zero_a = (exp_a == 8'b0) && (a_i[22:0] == 23'b0);
                is_zero_b = (exp_b == 8'b0) && (b_i[22:0] == 23'b0);
                is_subn_a_b = (a_i[30:23] == 8'h00 && mant_a [22:0]!= 0) || (b_i[30:23] == 8'h00 &&  mant_b [22:0] !=0); 

                if (is_nan_a || is_nan_b) begin
                    nan_o = 1'b1;
                    product_o_ff = 32'h00000000; // QNaN value
                end else if ((is_inf_a && is_zero_b) || (is_zero_a && is_inf_b)) begin
                    nan_o = 1'b1;
                    product_o_ff = 32'h00000000; // NaN (inf * 0)
                end else if (is_inf_a || is_inf_b) begin
                    infinit_o = 1'b1;
                    product_o_ff = {sign_a ^ sign_b, 8'hFF, 23'h7FFFFF};
                end else if (is_zero_a || is_zero_b) begin
                     product_o_ff = {sign_a ^ sign_b, 31'b0};
                end
               
                   
            end

            MULTIPLY: begin
                // Multiplicação das mantissa

                mant_mult = mant_a * mant_b;
                exp_result = exp_a + exp_b -127 + is_subn_a_b; // quando subnormal será somado + 1 ao expoente 
                sign_result = sign_a ^ sign_b;
            
              end

            NORMALIZE: begin
                // Normalização do resultado

                if (mant_mult[47]) begin
                    mant_mult = mant_mult>>1;
                    exp_result = exp_result + 1; 
                end 
                if (mant_mult[47:46] == 2'b00 && exp_result > 0) begin 
                    for (int i = 0; i < 25; i = i + 1) begin
                        if (mant_mult[45-i] == 1'b1) begin 
                            mant_mult = mant_mult << (i+1);  // Desloca apenas i, pois i já conta o primeiro '1'
                            exp_result = exp_result -(i+1);
                            break;  // Corrigido com ';'
                end 
                end
                end  
                if (exp_result >= -22 && exp_result <= 0) begin
                        mant_mult = mant_mult >> (-exp_result + 1);
                        exp_result = 0;
                end
                
                mant_result = mant_mult[45:23];

            end 

            FINALIZE: begin
                // Tratamento de Overflow e Underflo

                if (exp_result > 254) begin
                    overflow_o = 1'b1; 
                    product_o_ff = {sign_result, 8'hFF, 23'h7FFFFF}; // Infinito
                end else if(exp_result < -22||(exp_result == 0 && mant_mult[22:0]!=0 && mant_result == 0)) begin
                    underflow_o = 1'b1;
                    product_o_ff = {'0, 8'h00, 23'b0}; // Zero
                end else begin
                    product_o_ff = {sign_result, exp_result[7:0], mant_result[22:0]};
                    end 

            end

            OUTPUT: begin

                done_o_ff = 1'b1;
            end

            default: begin

           product_o_ff = product_o;
           done_o_ff = 1'b0;
           nan_o = 1'b0;
           overflow_o = 1'b0;
           underflow_o = 1'b0;
           infinit_o = 1'b0;
               
            end
        endcase
    end

endmodule
