# Multiplicador de Ponto Flutuante IEEE 754 (32-bit)

## Visão Geral

Este repositório contém a implementação de um multiplicador de ponto flutuante de 32 bits (formato single-precision) que é baseado no padrão IEEE 754. O design é implementado em SystemVerilog e utiliza uma arquitetura baseada em máquina de estados finitos (FSM).

## Características

- Implementação baseada no padrão IEEE 754 para multiplicação em ponto flutuante
- Tratamento adequado para todos os casos especiais (NaN, infinito, zero, números subnormais)
- Sinalização para overflow, underflow, NaN e infinito
- Arquitetura FSM 
- Interface simples com sinais de controle e status

## Interface do Módulo

  systemverilog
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

## Arquitetura

O multiplicador é implementado usando uma máquina de estados com 7 estados:

1. **IDLE** - Estado de espera por uma nova operação
2. **EXTRACT** - Extração dos componentes (sinal, expoente, mantissa) dos operandos
3. **SPECIAL_CASES** - Tratamento de casos especiais (NaN, infinito, zero)
4. **MULTIPLY** - Multiplicação das mantissas e soma dos expoentes
5. **NORMALIZE** - Normalização do resultado (ajuste da mantissa e expoente)
6. **FINALIZE** - Verificação de overflow/underflow e formatação do resultado final
7. **OUTPUT** - Sinalização da conclusão da operação

## Como Usar

### Integração RTL

systemverilog
// Instanciação do módulo
multiplier32FP (
    .a_i(operand_a),
    .b_i(operand_b),
    .clk(system_clock),
    .rst_n(reset_n),
    .start_i(start_multiplication),
    .product_o(result),
    .nan_o(is_nan),
    .overflow_o(is_overflow),
    .underflow_o(is_underflow),
    .done_o(multiplication_done),
    .infinit_o(is_infinite)
);

// Protocolo de comunicação
// 1. Defina os operandos em a_i e b_i
// 2. Ative start_i por um ciclo
// 3. Aguarde até que done_o seja ativado
// 4. Leia o resultado de product_o e as flags de status

### Temporização

O multiplicador requer 7 ciclos de clock para completar uma operação:

1. Ciclo 1: Aceite os operandos e inicie a operação (IDLE → EXTRACT)
2. Ciclos 2-6: Processamento interno (EXTRACT → SPECIAL_CASES → MULTIPLY → NORMALIZE → FINALIZE)
3. Ciclo 7: Resultado disponível (OUTPUT → IDLE)

### Tratamento de Números Subnormais

O multiplicador detecta e processa corretamente números subnormais (aqueles com expoente = 0 e mantissa ≠ 0). Estes números não possuem o bit implícito '1' à esquerda da mantissa e requerem tratamento especial durante a multiplicação.

## Requisitos de Síntese

Este design foi criado para síntese em ASICs

- Lógica síncrona com reset assíncrono
- Suporte para multiplicação de mantissa
- FSM completamente codificada para síntese
- Lógica de deslocamento para normalização

