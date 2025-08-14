
module multiplier32FP_tb;
    // Sinais do DUT
    logic [31:0] a_i, b_i;
    logic clk, rst_n, start_i;
    logic [31:0] product_o;
    logic nan_o, overflow_o, underflow_o, done_o, infinit_o;
    
    // Instância do DUT
    multiplier32FP dut (
        .a_i(a_i),
        .b_i(b_i),
        .clk(clk),
        .rst_n(rst_n),
        .start_i(start_i),
        .product_o(product_o),
        .nan_o(nan_o),
        .overflow_o(overflow_o),
        .underflow_o(underflow_o),
        .done_o(done_o),
        .infinit_o(infinit_o)
    );
    
    // Geração de clock - período de 3ns
    always #50 clk = ~clk;
    
    // Variáveis para o arquivo de teste
    integer test_file;
    integer scan_result;
    logic [31:0] expected_product;
    integer num_tests;
    integer errors;
    
    // Task para exibir resultados do teste
    task display_test_result;
        input integer test_number;
        begin
            if (product_o !== expected_product) begin
                $display("ERRO - Teste %0d", test_number);
                $display("Entrada A    : %h", a_i);
                $display("Entrada B    : %h", b_i);
                $display("Esperado     : %h", expected_product);
                $display("Obtido       : %h", product_o);
                $display("Flags - NaN: %b, Overflow: %b, Underflow: %b, Infinito: %b", 
                         nan_o, overflow_o, underflow_o, infinit_o);
                $display("----------------------------------------");
                errors = errors + 1;
            end else begin
                $display("PASSOU - Teste %0d", test_number);
                $display("Entrada A    : %h", a_i);
                $display("Entrada B    : %h", b_i);
                $display("Resultado    : %h", product_o);
                $display("----------------------------------------");
            end
        end
    endtask
    
    // Processo principal de teste
    initial begin
        // Inicialização
        clk = 0;
        rst_n = 0;
        start_i = 0;
        errors = 0;
        num_tests = 0;
        
        @(posedge clk)
        #20 rst_n = 1;
        
        // Aguarda 10 ciclos de clock para a multiplicação inicial
        repeat (11) @(posedge clk);
        
        // Abre arquivo de teste
        test_file = $fopen("vetor.txt", "r");
        if (test_file == 0) begin
            $display("ERRO: Não foi possível abrir test_vectors.txt");
            $finish;
        end
        
        $display("\nIniciando testes do multiplicador IEEE 754...\n");
        
        // Loop de teste
        while (!$feof(test_file)) begin
            // Lê uma linha do arquivo
            scan_result = $fscanf(test_file, "%h %h %h\n", a_i, b_i, expected_product);
            
            if (scan_result == 3) begin
                // Inicia multiplicação
                start_i = 1;
                @(posedge clk);
                start_i = 0; // Desativa start_i após um ciclo
                
                // Espera completar
                @(posedge done_o);
                #1; // Pequeno atraso para estabilizar
                
                // Verifica resultado
                display_test_result(num_tests);
                
                num_tests = num_tests + 1;
                
                // Aguarda 2 ciclos de clock após done_o
                repeat (2) @(posedge clk);
            end
        end
        
        // Relatório final
        $display("\nRelatório Final dos Testes");
        $display("Total de testes: %0d", num_tests);
        $display("Total de erros : %0d", errors);
        $display("Taxa de acerto : %0.2f%%\n", 
                 ((num_tests - errors) * 100.0) / num_tests);
        
         
     
        $fclose(test_file);
         //@(posedge clk);
        //#5343;
        //#88750;  
        $finish;
    end
    
endmodule
