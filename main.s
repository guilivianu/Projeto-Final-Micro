;===================================================================================
; PROJETO FINAL - SINTETIZADOR MUSICAL COM STM32F103
;===================================================================================
; Status: Testado, funcionando teclado e SW12 (toca música Dó Ré Mi Fá)
; TODO: Melhorar a reprodução da melodia
;===================================================================================

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DE ENDEREÇOS DOS REGISTRADORES DE CLOCK (RCC)
;-----------------------------------------------------------------------------------
RCC_APB2ENR 	EQU 0x40021000+0x18	; Registrador para habilitar clock dos periféricos APB2					
RCC_APB1ENR 	EQU 0x40021000+0x1C 	; Registrador para habilitar clock dos periféricos APB1
	
AFIO_MAPR 	EQU 0x40010000+0x04	; Registrador de remapeamento de funções alternativas

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DE ENDEREÇOS DOS REGISTRADORES GPIOA
;-----------------------------------------------------------------------------------
GPIOA_CRL 	EQU 0x40010800		; Configuração dos pinos PA0-PA7 (bits de dados LCD)
GPIOA_CRH 	EQU 0x40010800+0x04	; Configuração dos pinos PA8-PA15 (RS e EN do LCD)
GPIOA_IDR 	EQU 0x40010800+0x08	; Registrador de leitura dos pinos (Input Data Register)
GPIOA_ODR 	EQU 0x40010800+0x0C	; Registrador de escrita nos pinos (Output Data Register)
GPIOA_BSRR 	EQU 0x40010800+0x10	; Registrador para setar bits (Bit Set/Reset Register)
GPIOA_BRR 	EQU 0x40010800+0x14	; Registrador para resetar bits (Bit Reset Register)

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DE ENDEREÇOS DOS REGISTRADORES GPIOB
;-----------------------------------------------------------------------------------
GPIOB_CRL 	EQU 0x40010C00		; Configuração dos pinos PB0-PB7 (PB0=PWM do buzzer)
GPIOB_CRH 	EQU 0x40010C00+0x04	; Configuração dos pinos PB8-PB15 (botões)
GPIOB_IDR 	EQU 0x40010C00+0x08	; Registrador de leitura dos pinos (Input Data Register)
GPIOB_ODR 	EQU 0x40010C00+0x0C	; Registrador de escrita nos pinos (Output Data Register)
GPIOB_BSRR 	EQU 0x40010C00+0x10	; Registrador para setar bits (Bit Set/Reset Register)
GPIOB_BRR 	EQU 0x40010C00+0x14	; Registrador para resetar bits (Bit Reset Register)

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DE ENDEREÇOS DOS REGISTRADORES GPIOC
;-----------------------------------------------------------------------------------
GPIOC_CRL 	EQU 0x40011000		; Configuração dos pinos PC0-PC7
GPIOC_CRH 	EQU 0x40011000+0x04	; Configuração dos pinos PC8-PC15 (botões SW15-SW17)
GPIOC_IDR 	EQU 0x40011000+0x08	; Registrador de leitura dos pinos (Input Data Register)
GPIOC_ODR 	EQU 0x40011000+0x0C	; Registrador de escrita nos pinos (Output Data Register)
GPIOC_BSRR 	EQU 0x40011000+0x10	; Registrador para setar bits (Bit Set/Reset Register)
GPIOC_BRR 	EQU 0x40011000+0x14	; Registrador para resetar bits (Bit Reset Register)

;-----------------------------------------------------------------------------------
; DEFINIÇÕES PARA CONTROLE DO LCD
;-----------------------------------------------------------------------------------
LCD_EN 		EQU 0x1000 		; Pino Enable do LCD (PA12) - bit 12
LCD_RS 		EQU 0x8000 		; Pino Register Select do LCD (PA15) - bit 15

;-----------------------------------------------------------------------------------
; MÁSCARAS PARA HABILITAÇÃO DE PERIFÉRICOS
;-----------------------------------------------------------------------------------
hab_gpio_afio 	EQU 0x1D 		; Habilita GPIOA, GPIOB, GPIOC e AFIO (bits 2,3,4,0)
JTAG_GPIO 	EQU 0x02000000		; Desabilita JTAG para liberar pinos como GPIO 

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DAS CHAVES (BOTÕES) - Máscaras para detecção
;-----------------------------------------------------------------------------------
; Nota: Os valores representam o estado do registrador IDR quando o botão é pressionado
; Cada botão puxa um bit específico para 0 (lógica negativa - pull-up interno)
;-----------------------------------------------------------------------------------
SW1 		EQU 0xEFFF		; Botão 1 - Seleciona Oitava 1 (bit 12=0)
SW2 		EQU 0xDFFF		; Botão 2 - Seleciona Oitava 2 (bit 13=0)
SW3 		EQU 0xBFFF		; Botão 3 - Aumenta timbre (bit 14=0)
SW4 		EQU 0x7FFF		; Botão 4 - Diminui timbre (bit 15=0)
SW5 		EQU 0xFFDF		; Botão 5 - Toca nota musical (bit 5=0)
SW6 		EQU 0xFFEF		; Botão 6 - Toca nota musical (bit 4=0)
SW7 		EQU 0xFFF7		; Botão 7 - Toca nota musical (bit 3=0)
SW8 		EQU 0xFFF7		; Botão 8 - Toca nota musical (bit 3=0)
SW9 		EQU 0xFFEF		; Botão 9 - Toca nota musical (bit 4=0)
SW10 		EQU 0xFEFF		; Botão 10 - Toca nota musical (bit 8=0)
SW11 		EQU 0xFDFF		; Botão 11 - Toca nota musical (bit 9=0)
SW12 		EQU 0xF7FF		; Botão 12 - ESPECIAL: Toca melodia Dó Ré Mi Fá (bit 11=0)
SW13 		EQU 0xFBFF		; Botão 13 - Toca nota musical (bit 10=0)
SW14 		EQU 0xFF7F		; Botão 14 - Toca nota musical (bit 7=0)
SW15 		EQU 0x7FFF		; Botão 15 - Toca nota musical (bit 15=0)
SW16 		EQU 0xBFFF		; Botão 16 - Toca nota musical (bit 14=0)
SW17 		EQU 0xDFFF		; Botão 17 - Toca nota musical (bit 13=0)

;-----------------------------------------------------------------------------------
; MÁSCARAS PARA FILTRAR BITS DOS BOTÕES EM CADA GPIO
;-----------------------------------------------------------------------------------
MASKA 		EQU 0x0098		; Máscara GPIOA: bits 3,4,7 (botões SW8, SW9, SW14)
MASKB 		EQU 0xFF38		; Máscara GPIOB: bits 3,4,5,8-15 (maioria dos botões)
MASKC 		EQU 0xE000		; Máscara GPIOC: bits 13,14,15 (botões SW15, SW16, SW17)

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DO TIMER 3 (GERAÇÃO DE PWM PARA O BUZZER)
;-----------------------------------------------------------------------------------
TIM3_BASE   	EQU 0x40000400 		; Endereço base do Timer 3
TIM3_PSC    	EQU TIM3_BASE+0x28	; Prescaler - controla a frequência da nota
TIM3_CCR3   	EQU TIM3_BASE+0x3C	; Capture/Compare Register 3 - controla duty cycle
TIM3_CCER   	EQU TIM3_BASE+0x20	; Capture/Compare Enable Register - habilita saída
TIM3_CCMR2  	EQU TIM3_BASE+0x1C	; Capture/Compare Mode Register 2 - configura modo PWM
TIM3_ARR    	EQU TIM3_BASE+0x2C	; Auto-Reload Register - define período do timer
TIM3_CR1    	EQU TIM3_BASE+0x00	; Control Register 1 - liga/desliga timer

ARR 		EQU 420			; Período fixo do timer = 420 (simplifica cálculo de frequências)
	

;-----------------------------------------------------------------------------------
; DEFINIÇÕES DO CONVERSOR ADC (não utilizado no código atual)
;-----------------------------------------------------------------------------------
ADC1_BASE 	EQU 0x40012400		; Endereço base do ADC1
ADC1_SR 	EQU ADC1_BASE+0x0000	; Status Register - flags de conversão
ADC1_DR		EQU ADC1_BASE+0x004C	; Data Register - resultado da conversão
ADC1_CR2	EQU ADC1_BASE+0x0008	; Control Register 2 - configuração do ADC
ADC1_SMPR2 	EQU ADC1_BASE+0x0010	; Sample Time Register 2 - tempo de amostragem
ADC1_SQR3 	EQU ADC1_BASE+0x0034	; Sequence Register 3 - ordem de conversão
	
;-----------------------------------------------------------------------------------
; MÁSCARAS DOS LEDs (VU METER - INDICADOR DE INTENSIDADE SONORA)
;-----------------------------------------------------------------------------------
; Cada LED está conectado a um bit específico do GPIOA_ODR
;-----------------------------------------------------------------------------------
LED1		EQU 0x0001		; LED 1 - bit 0 (PA0)
LED2		EQU 0x0002		; LED 2 - bit 1 (PA1)
LED3		EQU 0x0004		; LED 3 - bit 2 (PA2)
LED4		EQU 0x8000		; LED 4 - bit 15 (PA15)
LED5		EQU 0x0100		; LED 5 - bit 8 (PA8)
LED6		EQU 0x0040		; LED 6 - bit 6 (PA6)
LED7		EQU 0x0020		; LED 7 - bit 5 (PA5)
LED8		EQU 0x0800		; LED 8 - bit 11 (PA11)
APAGA   	EQU 0x0000		; Apaga todos os LEDs


;===================================================================================
; TABELAS DE DADOS (LOOKUP TABLES)
;===================================================================================

;-----------------------------------------------------------------------------------
; TABELA DOS LEDs - Ordem para acender de acordo com intensidade
;-----------------------------------------------------------------------------------
	AREA l , CODE, READONLY
leds   	DCD LED8, LED7, LED6, LED5, LED4, LED3, LED2, LED1	; 8 LEDs (do mais alto para o mais baixo)

;-----------------------------------------------------------------------------------
; TABELA DE MAPEAMENTO TECLAS -> ÍNDICE DAS NOTAS
;-----------------------------------------------------------------------------------
	AREA t, DATA, READONLY
teclas 	DCD  5, 13, 6, 14, 7, 8, 15, 9, 16, 10, 17, 11, 12, 0	; Mapeia número da tecla para índice na tabela de notas

;-----------------------------------------------------------------------------------
; TABELA DE NOTAS - OITAVA 1 (mais aguda)
;-----------------------------------------------------------------------------------
	AREA O_1, DATA, READONLY
	; Valores PSC calculados para cada nota musical
	; Fórmula: PSC = (Clock_Timer / (Frequência_Nota * ARR)) - 1
notas_1 DCD 0, 164, 165, 145, 138, 130, 123, 116, 109, 103, 97, 92, 87, 0
	
;-----------------------------------------------------------------------------------
; TABELA DE NOTAS - OITAVA 2 (mais grave - frequências são metade da oitava 1)
;-----------------------------------------------------------------------------------
	AREA O_2, DATA, READONLY
	; PSC maiores = frequências menores (notas mais graves)
notas_2 DCD 0, 327, 310, 291, 275, 260, 245, 231, 218, 206, 194, 183, 173, 0
	
;-----------------------------------------------------------------------------------
; TABELA DA MELODIA "DÓ RÉ MI FÁ FÁ FÁ DÓ RÉ DÓ RÉ RÉ RÉ DÓ SOL FÁ MI MI MI DÓ RÉ MI FÁ FÁ FÁ"
;-----------------------------------------------------------------------------------
	AREA MELODIA, DATA, READONLY
	
; Índices das notas na tabela de notas (funciona para ambas oitavas)
; Sequência: Dó Ré Mi | Fá Fá Fá | Dó Ré | Dó Ré Ré Ré | Dó Sol | Fá Mi Mi Mi | Dó Ré Mi | Fá Fá Fá
; Dó=5, Ré=6, Mi=7, Fá=8, Sol=9
melodia_notas DCD 5, 6, 7, 8, 8, 8, 5, 6, 5, 6, 6, 6, 5, 9, 8, 7, 7, 7, 5, 6, 7, 8, 8, 8

; Durações ajustadas para criar ritmo musical (unidades de tempo)
; Estrutura: ascendente curto | tripla igual | binário | tripla igual | binário | tripla igual | ascendente | tripla final
; Valores: 6=semicolcheia, 8=colcheia, 10=colcheia pontuada, 12=semínima, 16=semínima pontuada
melodia_dur DCD 8, 8, 10, 6, 6, 12, 10, 10, 8, 6, 6, 12, 10, 10, 8, 6, 6, 12, 8, 8, 10, 6, 6, 16



;===================================================================================
; PROGRAMA PRINCIPAL
;===================================================================================
	EXPORT __main				; Torna __main visível para o linker
	AREA trabalho, CODE, READONLY		; Define área de código read-only
	
__main
	;-----------------------------------------------------------------------------------
	; INICIALIZAÇÃO DO SISTEMA
	;-----------------------------------------------------------------------------------
	BL config_inicial			; Configura Timer3, GPIOs e LCD

	MOV R10, #1 				; R10 = oitava selecionada (inicia em 1)
	MOV R11, #0 				; R11 = timbre (não usado atualmente)
	
;-----------------------------------------------------------------------------------
; LOOP PRINCIPAL DO PROGRAMA
;-----------------------------------------------------------------------------------
volta
	BL atualiza_lcd				; Atualiza display LCD com oitava e timbre
	
	BL identifica_tecla			; Lê botões e salva em R8 a tecla apertada
	
	CMP R8, R7				; Compara tecla atual com tecla anterior
	MOV R7, R8				; Salva tecla atual em R7
	BEQ volta				; Se for a mesma tecla, volta (debounce)
	
	;-----------------------------------------------------------------------------------
	; DECODIFICAÇÃO DOS BOTÕES DE CONTROLE
	;-----------------------------------------------------------------------------------
	CMP R8, #1				; Tecla 1 pressionada?
	BEQ select_o1				; Sim -> seleciona oitava 1
	CMP R8, #2				; Tecla 2 pressionada?
	BEQ select_o2				; Sim -> seleciona oitava 2
	
	CMP R8, #3				; Tecla 3 pressionada?
	BEQ aumenta_t				; Sim -> aumenta timbre
	CMP R8, #4				; Tecla 4 pressionada?
	BEQ diminui_t				; Sim -> diminui timbre
	
	CMP 	R8, #12          		; Tecla 12 (SW12) pressionada?
	BEQ.W 	chama_melodia    		; Sim -> toca melodia Dó Ré Mi Fá (branch longo)

	;-----------------------------------------------------------------------------------
	; TOCA NOTA MUSICAL NORMAL
	;-----------------------------------------------------------------------------------
	MOV R4, R8				; Copia número da tecla para R4
	BL toca_nota				; Configura frequência da nota no timer
	
	BL som					; Acende LEDs proporcionais ao timbre
 
	B volta					; Retorna ao loop principal
 

;===================================================================================
; SUBROTINAS DE CONTROLE DE OITAVA
;===================================================================================

;-----------------------------------------------------------------------------------
; select_o1 - Seleciona Oitava 1 (mais aguda)
;-----------------------------------------------------------------------------------
select_o1
	MOV R10, #1				; R10 = 1 (oitava 1)
	B	volta				; Retorna ao loop principal
	
;-----------------------------------------------------------------------------------
; select_o2 - Seleciona Oitava 2 (mais grave)
;-----------------------------------------------------------------------------------
select_o2
	MOV R10, #2				; R10 = 2 (oitava 2)
	B	volta				; Retorna ao loop principal

;===================================================================================
; SUBROTINAS DE CONTROLE DE TIMBRE (DUTY CYCLE DO PWM)
;===================================================================================
 
;-----------------------------------------------------------------------------------
; aumenta_t - Aumenta o timbre (duty cycle) em 5%
;-----------------------------------------------------------------------------------
aumenta_t
	PUSH{R5, R6}				; Salva registradores na pilha
	LDR R5,=TIM3_CCR3			; R5 = endereço do registrador CCR3
	LDR R6, [R5]				; R6 = valor atual do duty cycle
	CMP R6, #940 				; Verifica se não é maior que 940 (94% do duty)
	ADDLE R6, R6, #50 			; Se R6 <= 940, soma 50 (incrementa ~5%)
	STR R6, [R5]				; Atualiza o duty cycle no timer
	POP{R6, R5}				; Restaura registradores
	BX LR					; Retorna
 
;-----------------------------------------------------------------------------------
; diminui_t - Diminui o timbre (duty cycle) em 5%
;-----------------------------------------------------------------------------------
diminui_t
	PUSH{R5, R6}				; Salva registradores na pilha
	LDR R5,=TIM3_CCR3			; R5 = endereço do registrador CCR3
	LDR R6, [R5]				; R6 = valor atual do duty cycle
	CMP R6, #90				; Compara com limite mínimo (9% do duty)
	SUBGE R6, R6, #50			; Se R6 >= 90, subtrai 50 (decrementa ~5%)
	STR R6, [R5]				; Atualiza o duty cycle no timer
	POP{R6, R5}				; Restaura registradores
	BX LR					; Retorna
 

	LTORG					; Literal pool (armazena constantes grandes) 
;===================================================================================
; SUBROTINA PARA ATUALIZAR O DISPLAY LCD
;===================================================================================
; Exibe: "o-X t-YY%" onde X=oitava e YY=timbre em percentual
;-----------------------------------------------------------------------------------
atualiza_lcd
	PUSH{LR, R0, R1, R2}			; Salva registradores na pilha
	
	MOV R4, #0x02 				; Comando 0x02 = Clear Display
	BL lcd_command				; Envia comando para LCD
		
	;-----------------------------------------------------------------------------------
	; Escreve "o-X " (oitava)
	;-----------------------------------------------------------------------------------
	MOV R4, #'o'				; Caractere 'o'
	BL lcd_data				; Envia para LCD
	MOV R4, #'-'				; Caractere '-'
	BL lcd_data				; Envia para LCD
	
	MOV R4, R10				; R4 = número da oitava (1 ou 2)
	ADD R4, R10, #'0' 			; Converte número em caractere ASCII
	BL lcd_data				; Envia para LCD
	MOV R4, #' '				; Caractere espaço
	BL lcd_data				; Envia para LCD
	
	;-----------------------------------------------------------------------------------
	; Escreve "t-YY%" (timbre em percentual)
	;-----------------------------------------------------------------------------------
	MOV R4, #'t'				; Caractere 't'
	BL lcd_data				; Envia para LCD
	MOV R4, #'-'				; Caractere '-'
	BL lcd_data				; Envia para LCD

	LDR R0,=TIM3_CCR3			; R0 = endereço do CCR3
	LDR R1, [R0]				; R1 = valor do duty cycle (0-1000)
	MOV R2, #10				; R2 = 10 (para dividir)
	UDIV R1, R1, R2				; R1 = R1/10 (converte para 0-100)
	UDIV R4, R1, R2				; R4 = dezena (primeiro dígito)
	MOV R3, R4				; R3 = cópia da dezena
	ADD R4, #'0'				; Converte dezena em ASCII
	BL lcd_data				; Envia primeiro dígito
	MOV R4, R1				; R4 = valor completo
	MLS R4, R3, R2, R1			; R4 = unidade (R1 - R3*10)
	ADD R4, #'0'				; Converte unidade em ASCII
	BL lcd_data				; Envia segundo dígito
	
	MOV R4, #'%'				; Caractere '%'
	BL lcd_data				; Envia para LCD
	
		
	POP{R2, R1, R0, LR}			; Restaura registradores
	BX LR					; Retorna

;===================================================================================
; SUBROTINA SOM - VU METER (INDICADOR VISUAL DE INTENSIDADE)
;===================================================================================
; Acende LEDs proporcionalmente ao duty cycle (timbre)
; Quanto maior o CCR3, mais LEDs acendem (efeito de bargraph)
;-----------------------------------------------------------------------------------
som
	PUSH{LR, R0, R1, R2, R3, R5, R6, R7}	; Salva registradores na pilha
	LDR R0,= GPIOA_ODR			; R0 = endereço do registrador de saída
	LDR R1,= TIM3_CCR3			; R1 = endereço do duty cycle
	LDR R2, [R1]				; R2 = valor do duty cycle (0-1000)
	
	
	LDR R5,=leds				; R5 = ponteiro para tabela de LEDs
	MOV R3, #0				; R3 = contador de intensidade
	MOV R7, #0				; R7 = máscara final dos LEDs
	
;-----------------------------------------------------------------------------------
; Loop que acende LEDs progressivamente
;-----------------------------------------------------------------------------------
loop
	CMP R2, R3				; Compara duty cycle com contador
	ADDGT R3, R3, #130			; Se R2 > R3, incrementa contador em 130
	LDR R6, [R5]				; R6 = máscara do LED atual
	ADD R5, R5, #4				; Avança para próximo LED na tabela
	ORRGT R7, R7, R6			; Se R2 > R3, ativa este LED (OR)
	BGT loop				; Continua se ainda há intensidade
	
	; Resultado: quanto maior CCR3, mais vezes R2>R3, mais LEDs acendem
	STR R7, [R0]				; Escreve máscara final nos LEDs
	POP{R7, R6, R5, R3, R2, R1, R0, LR}	; Restaura registradores
	BX LR					; Retorna

;===================================================================================
; SUBROTINA IDENTIFICA_TECLA - Detecta qual botão foi pressionado
;===================================================================================
; Retorna em R8 o número da tecla pressionada (0 = nenhuma)
;-----------------------------------------------------------------------------------
identifica_tecla
	PUSH{R1, R2, R3, R5, R11}		; Salva registradores na pilha
	
	;-----------------------------------------------------------------------------------
	; Lê o estado de todas as GPIOs (com máscaras para filtrar apenas botões)
	;-----------------------------------------------------------------------------------
	LDR R1,=GPIOB_IDR			; R1 = endereço do registrador de leitura GPIOB
	LDR R2,[R1] 				; R2 = estado atual dos pinos GPIOB
	MOV R5, #MASKB				; R5 = máscara para filtrar apenas bits dos botões
	AND R2, R5, R2				; R2 = somente os bits relevantes (botões)
 
	LDR R1,=GPIOA_IDR			; R1 = endereço do registrador de leitura GPIOA
	LDR R0,[R1]				; R0 = estado atual dos pinos GPIOA
	MOV R5, #MASKA				; R5 = máscara para filtrar apenas bits dos botões
	AND R0, R5, R0				; R0 = somente os bits relevantes (botões)
 
	LDR R1,=GPIOC_IDR			; R1 = endereço do registrador de leitura GPIOC
	LDR R11,[R1]				; R11 = estado atual dos pinos GPIOC
	MOV R5, #MASKC				; R5 = máscara para filtrar apenas bits dos botões
	AND R11, R5, R11			; R11 = somente os bits relevantes (botões)

	MOV R8, #0				; R8 = número da tecla (0 = nenhuma)
	
	;Testa se SW1 est� pressionada (B)
	MOV R3, #SW1			; Carrega o padrão de bits do botão SW1
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #1			; Se forem iguais (EQ), define R8 = 1 (código da tecla SW1)
 
 ;Testa se SW2 est� pressionada (B)
	MOV R3, #SW2			; Carrega o padrão de bits do botão SW2
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #2			; Se forem iguais (EQ), define R8 = 2 (código da tecla SW2)
 
 ;Testa se SW3 est� pressionada (B)
	MOV R3, #SW3			; Carrega o padrão de bits do botão SW3
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #3			; Se forem iguais (EQ), define R8 = 3 (código da tecla SW3)
 
 ;Testa se SW4 est� pressionada (B)
	MOV R3, #SW4			; Carrega o padrão de bits do botão SW4
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #4			; Se forem iguais (EQ), define R8 = 4 (código da tecla SW4)
	
 ;Testa se SW5 est� pressionada (B)
	MOV R3, #SW5			; Carrega o padrão de bits do botão SW5
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #5			; Se forem iguais (EQ), define R8 = 5 (código da tecla SW5)
	
 ;Testa se SW6 est� pressionada (B)
	MOV R3, #SW6			; Carrega o padrão de bits do botão SW6
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #6			; Se forem iguais (EQ), define R8 = 6 (código da tecla SW6)
 
 ;Testa se SW7 est� pressionada (B)
	MOV R3, #SW7			; Carrega o padrão de bits do botão SW7
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #7			; Se forem iguais (EQ), define R8 = 7 (código da tecla SW7)
 
 ;Testa se SW8 est� pressionada (A)
	MOV R3, #SW8			; Carrega o padrão de bits do botão SW8
	MOV R5, #MASKA			; Carrega a máscara para limpar bits irrelevantes do Porto A
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R0,R3			; Compara a leitura atual do Porto A (R0) com o padrão do botão (R3)
	MOVEQ R8, #8			; Se forem iguais (EQ), define R8 = 8 (código da tecla SW8)
 
 ;Testa se SW9 est� pressionada (A)
	MOV R3, #SW9			; Carrega o padrão de bits do botão SW9
	MOV R5, #MASKA			; Carrega a máscara para limpar bits irrelevantes do Porto A
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R0,R3			; Compara a leitura atual do Porto A (R0) com o padrão do botão (R3)
	MOVEQ R8, #9			; Se forem iguais (EQ), define R8 = 9 (código da tecla SW9)
 
 ;Testa se SW10 est� pressionada (B)
	MOV R3, #SW10			; Carrega o padrão de bits do botão SW10
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #10			; Se forem iguais (EQ), define R8 = 10 (código da tecla SW10)
 
 ;Testa se SW11 est� pressionada (B)
	MOV R3, #SW11			; Carrega o padrão de bits do botão SW11
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #11			; Se forem iguais (EQ), define R8 = 11 (código da tecla SW11)
	
;Testa se SW12 est� pressionada (B)
	MOV R3, #SW12			; Carrega o padrão de bits do botão SW12
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #12			; Se forem iguais (EQ), define R8 = 12 (código da tecla SW12)
 
 ;Testa se SW13 est� pressionada (B)
	MOV R3, #SW13			; Carrega o padrão de bits do botão SW13
	MOV R5, #MASKB			; Carrega a máscara para limpar bits irrelevantes do Porto B
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R2,R3			; Compara a leitura atual do Porto B (R2) com o padrão do botão (R3)
	MOVEQ R8, #13			; Se forem iguais (EQ), define R8 = 13 (código da tecla SW13)
 
 ;Testa se SW14 est� pressionada (A)
	MOV R3, #SW14			; Carrega o padrão de bits do botão SW14
	MOV R5, #MASKA			; Carrega a máscara para limpar bits irrelevantes do Porto A
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R0,R3			; Compara a leitura atual do Porto A (R0) com o padrão do botão (R3)
	MOVEQ R8, #14			; Se forem iguais (EQ), define R8 = 14 (código da tecla SW14)
	
;Testa se SW15 est� pressionada (C)
	MOV R3, #SW15			; Carrega o padrão de bits do botão SW15
	MOV R5, #MASKC			; Carrega a máscara para limpar bits irrelevantes do Porto C
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R11,R3			; Compara a leitura atual do Porto C (R11) com o padrão do botão (R3)
	MOVEQ R8, #15			; Se forem iguais (EQ), define R8 = 15 (código da tecla SW15)

;Testa se SW16 est� pressionada (C)
	MOV R3, #SW16			; Carrega o padrão de bits do botão SW16
	MOV R5, #MASKC			; Carrega a máscara para limpar bits irrelevantes do Porto C
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R11,R3			; Compara a leitura atual do Porto C (R11) com o padrão do botão (R3)
	MOVEQ R8, #16			; Se forem iguais (EQ), define R8 = 16 (código da tecla SW16)
	
;Testa se SW17 est� pressionada (C)
	MOV R3, #SW17			; Carrega o padrão de bits do botão SW17
	MOV R5, #MASKC			; Carrega a máscara para limpar bits irrelevantes do Porto C
	AND R3, R3, R5			; Aplica a máscara ao padrão do botão
	CMP R11,R3			; Compara a leitura atual do Porto C (R11) com o padrão do botão (R3)
	MOVEQ R8, #17			; Se forem iguais (EQ), define R8 = 17 (código da tecla SW17)
	
	POP{R11, R5, R3, R2, R1}
	
	BX LR


	LTORG

chama_melodia
    PUSH {LR, R1, R2, R3, R4, R6, R7, R8}

    LDR R1, =melodia_notas   ; tabela de teclas (5=Dó, 6=Ré, 7=Mi, 8=Fá, 9=Sol)
    LDR R2, =melodia_dur     ; tabela de durações
    MOV R3, #24              ; número de notas no vetor (24 notas na melodia)
    MOV R6, #0               ; índice
    MOV R7, #0               ; R7 = tecla anterior (inicia com 0)

loop_melodia
    CMP R6, R3
    BEQ fim_melodia

    ; --- pega a tecla/nota ---
    LDR R4, [R1, R6, LSL #2] ; Número da tecla (5=SW5/Dó, 6=SW6/Ré, etc)
    MOV R8, R4               ; R8 = salva tecla atual para comparação
    
    ; Chama toca_nota_melodia (usa mesma lógica de toca_nota)
    BL toca_nota_melodia     ; configura o PSC baseado na tecla e oitava

    ; --- pega a duração ---
    LDR R4, [R2, R6, LSL #2] ; duração da nota
    
    ; se a nota é 0, não toca som
    CMP R4, #0
    BEQ apenas_delay

    BL som                   ; toca nota atual
apenas_delay
    BL delay_musical         ; espera proporcional à duração

    ; --- Pausa entre notas para separá-las ---
    LDR R0, =TIM3_PSC        ; R0 = endereço do PSC
    MOV R4, #0               ; Zera o PSC (silêncio)
    STR R4, [R0]             ; Desliga o som
    
    ; Verifica se a próxima nota é igual à atual
    CMP R8, R7               ; Compara tecla atual com tecla anterior
    MOVEQ R4, #4             ; Se igual, pausa maior (4 unidades)
    MOVNE R4, #2             ; Se diferente, pausa normal (2 unidades)
    BL delay_musical         ; Delay entre notas
    
    MOV R7, R8               ; Salva tecla atual como tecla anterior

    ADD R6, R6, #1
    B loop_melodia

fim_melodia
    POP {R8, R7, R6, R4, R3, R2, R1, LR}
    B volta

toca_nota_melodia
	; Versão de toca_nota que retorna (sem B volta)
	; R4 = número da tecla (5, 6, 7, 8, 9, etc)
	PUSH {LR, R0, R1, R2, R3, R5, R6}
	
	CMP R10, #2    ; Verifica a oitava selecionada
	BEQ usa_notas2_melodia
	
	LDR R1,=notas_1+4  ; Seleciona tabela da oitava 1
	B seleciona_nota_melodia
	
usa_notas2_melodia
	LDR R1,=notas_2+4  ; Seleciona tabela da oitava 2
	
seleciona_nota_melodia
	LDR R0,=TIM3_PSC  ; Carrega o endereço do registrador PSC
	LDR R2,=teclas    ; Carrega o endereço da tabela de teclas
	MOV R3, #0        ; Inicializa contador
	MOV R5, #0        ; Inicializa valor da tecla
loop_tecla_melodia
	LDR R5, [R2, R3, LSL #2] ; Carrega a tecla correspondente
	CMP R5, R4               ; Compara a tecla com a nota
	ADDNE R3, R3, #1         ; Se não for a tecla, soma 1 ao contador
	BNE loop_tecla_melodia   ; Continua procurando
	
	LDR R6, [R1, R3, LSL #2] ; Carrega o valor do PSC correspondente
	STR R6, [R0]             ; Configura o PSC
	
	POP {R6, R5, R3, R2, R1, R0, LR}
	BX LR                    ; Retorna para quem chamou

toca_nota
		PUSH {LR, R0, R1, R2, R3, R4, R5, R6}
		
		CMP R10, #2    ; Verifica a oitava selecionada
		BEQ usa_notas2
		
		LDR R1,=notas_1+4  ; Seleciona tabela da segunda oitava
		B seleciona_nota
		
usa_notas2
		LDR R1,=notas_2+4  ; Seleciona tabela da primeira oitava
		
seleciona_nota
		LDR R0,=TIM3_PSC  ; Carrega o endere�o do registrador PSC
		LDR R2,=teclas    ; Carrega o endere�o da tabela de teclas
		MOV R3, #0        ; Inicializa contador
		MOV R5, #0        ; Inicializa valor da tecla
loop_tecla
		LDR R5, [R2, R3, LSL #2] ; Carrega a tecla correspondente
		CMP R5, R4               ; Compara a tecla com a nota
		ADDNE R3, R3, #1         ; Se n�o for a tecla, soma 1 ao contador
		BNE loop_tecla           ; Continua procurando
		
		LDR R6, [R1, R3, LSL #2] ; Carrega o valor do PSC correspondente
		STR R6, [R0]             ; Configura o PSC
		
		POP {R6, R5, R3, R2, R1, R0, LR}
		B volta
		BX LR

config_inicial
	PUSH{LR}
	
	; Habilita clock para TIM2 e TIM3
	LDR R0,=RCC_APB1ENR
	LDR R1,[R0]
	ORR R1,R1,#0x03			; Bit 0 (TIM2) e Bit 1 (TIM3) = 1
	STR R1,[R0]         

	; Configura período do Timer 3
	LDR R0,=TIM3_ARR    
	LDR R1,=ARR   			; Carrega valor de Auto-Reload (420)
	STR R1,[R0]         

	; Configura modo PWM no canal 3
	LDR R0,=TIM3_CCMR2  
	LDR R1,=0x0068      	; PWM Mode 1, Preload Enable
	STR R1,[R0]         

	; Habilita saída do canal 3
	LDR R0,=TIM3_CCER   
	LDR R1,=0x0100     		; CC3E = 1 (Capture/Compare 3 Output Enable)
	STR R1,[R0]         

	; Define Duty Cycle inicial
	LDR R0,=TIM3_CCR3   
	MOV R1,#50				; Duty cycle inicial (~12%)
	STR R1,[R0]         

	; Habilita contagem do Timer 3
	LDR R0,=TIM3_CR1    
	MOV R1,#0x01        	; CEN = 1 (Counter Enable)
	STR R1,[R0]         
	
	; Habilita clock para GPIOs e AFIO
	LDR R1,=RCC_APB2ENR
	LDR R0,[R1]
	ORR R0,R0, #hab_gpio_afio 	; Habilita GPIOA, GPIOB, GPIOC e AFIO
	STR R0,[R1] 

	; Desabilita JTAG para liberar pinos PB3, PB4, PA15
	LDR R1,=AFIO_MAPR 
	LDR R0,=JTAG_GPIO 		; SWJ_CFG = 010 (JTAG-DP Disabled and SW-DP Enabled)
	STR R0,[R1] 

	; Configura GPIOA (LCD e Botões)
	LDR R1,=GPIOA_CRL
	LDR R0,=0x43344333		; Configura pinos PA0-PA7
	STR R0,[R1]
	LDR R1,=GPIOA_CRH
	LDR R0,=0x34433443 		; Configura pinos PA8-PA15
	STR R0,[R1]

	; Configura GPIOB (PWM e Botões)
	LDR R1,=GPIOB_CRL
	LDR R0,=0x4444444B 		; PB0 = Alt Func Push-Pull (PWM), outros Input
	STR R0,[R1]
	LDR R1,=GPIOB_CRH
	LDR R0,=0x44444444 		; PB8-PB15 = Input Floating
	STR R0,[R1]
 
	; Configura GPIOC (Botões)
	LDR R1,=GPIOC_CRL
	LDR R0,=0x44444444 		; PC0-PC7 = Input Floating
	STR R0,[R1]
	LDR R1,=GPIOC_CRH
	LDR R0,=0x44444444 		; PC8-PC15 = Input Floating
	STR R0,[R1]
	
	; Inicializa LCD
	MOV R4, #0x01   		; Comando Clear Display
	BL lcd_command  
	BL lcd_init				; Sequência de inicialização do LCD

	POP{LR}
	BX LR
	
	
lcd_command
	; Envia um comando de 8 bits para o LCD em modo 4 bits
	; R4 = Comando a ser enviado
	PUSH {LR,R4,R5,R7,R8,R10,R11}
	
	; --- Envia Nibble Mais Significativo (Bits 7-4) ---
	AND R5,R4,#0xF0 		; Isola o nibble superior
	LSR R5,R5,#4			; Desloca para a posição 0-3
	
	; Mapeamento dos bits para os pinos do GPIOA (Layout específico da placa)
	; Bit 3 (Original D7) -> PA11
	AND R7,R5,#0x08 		; Isola bit 3 (D7)
	LSL R10,R7,#8			; Desloca para posição 11 (PA11)
	
	; Bit 2 (Original D6) -> PA5
	AND R7,R5,#0x04 		; Isola bit 2 (D6)
	LSL R7,R7,#3			; Desloca para posição 5 (PA5)
	ORR R10,R10,R7			; Combina com resultado anterior
	
	; Bit 1 (Original D5) -> PA6
	AND R7,R5,#0x02 		; Isola bit 1 (D5)
	LSL R7,R7,#5			; Desloca para posição 6 (PA6)
	ORR R10,R10,R7			; Combina
	
	; Bit 0 (Original D4) -> PA8
	AND R7,R5,#0x01 		; Isola bit 0 (D4)
	LSL R7,R7,#8			; Desloca para posição 8 (PA8)
	ORR R10,R10,R7			; Combina (R10 agora tem os bits nos lugares certos para ODR)
 
	LDR R11,=LCD_RS			; Carrega bit do RS
	BIC R10,R10,R11			; RS = 0 (Modo Comando)
	BIC R10, R10, #LCD_EN		; EN = 0 (Garante Enable baixo)
	LDR R8,=GPIOA_ODR		; Endereço do ODR
	STR R10,[R8] 			; Escreve dados e controle nos pinos
	BL delay 				; Espera estabilizar
	
	ORR R10,R10, #LCD_EN 	; EN = 1 (Pulso de Enable - Subida)
	STR R10,[R8]			; Efetiva EN=1
	BL delay 				; Espera tempo mínimo do Enable
	
	BIC R10,R10,#LCD_EN		; EN = 0 (Pulso de Enable - Descida)
	STR R10,[R8] 			; Efetiva EN=0 (LCD lê os dados na descida)
	BL delay 				; Espera tempo de hold
 
 ; --- Envia Nibble Menos Significativo (Bits 3-0) ---
	AND R5,R4,#0x0F			; Isola o nibble inferior
	
	; Mapeamento dos bits (mesma lógica anterior)
	; Bit 3 (Original D3) -> PA11
	AND R7,R5,#0x08 		; Isola bit 3
	LSL R10,R7,#8			; Desloca para PA11
	
	; Bit 2 (Original D2) -> PA5
	AND R7,R5,#0x04 		; Isola bit 2
	LSL R7,R7,#3			; Desloca para PA5
	ORR R10,R10,R7
	
	; Bit 1 (Original D1) -> PA6
	AND R7,R5,#0x02 		; Isola bit 1
	LSL R7,R7,#5			; Desloca para PA6
	ORR R10,R10,R7
	
	; Bit 0 (Original D0) -> PA8
	AND R7,R5,#0x01 		; Isola bit 0
	LSL R7,R7,#8			; Desloca para PA8
	ORR R10,R10,R7
 
 	LDR R11,=LCD_RS
	BIC R10,R10,R11        	; RS=0 para comando
	BIC R10, R10, #LCD_EN
	LDR R9,=GPIOA_ODR
	STR R10,[R8]           	; EN=0, RS=0, RW=0
	BL delay 				; Espera minimo 40ns
	BIC R10, R10, R11
	STR R10,[R8]
	BL delay 				; Espera minimo 40ns
	ORR R10,R10, #LCD_EN 	; EN=1, RS=0, RW=0
	STR R10,[R8]
	BL delay 				; Espera minimo 230ns
	BIC R10,R10,#LCD_EN
	STR R10,[R8]
	BL delay 				; Espera minimo 10ns
	POP {R11,R10,R8,R7,R5,R4,LR}
	BX LR
lcd_data
	; Envia dados (caracteres ASCII) para o LCD
	; R4 = Código ASCII do caractere a ser enviado
	PUSH {LR,R4,R5,R7,R8,R10,R11}
	
	; --- Envia Nibble Mais Significativo (Bits 7-4) ---
	AND R5,R4,#0xF0 		; Isola o nibble superior
	LSR R5,R5,#4			; Desloca para a posição 0-3
	
	; Mapeamento dos bits para GPIOA
	AND R7,R5,#0x08 		; Isola bit 7
	LSL R10,R7,#8			; Desloca para PA11
	
	AND R7,R5,#0x04 		; Isola bit 6
	LSL R7,R7,#3			; Desloca para PA5
	ORR R10,R10,R7
	
	AND R7,R5,#0x02 		; Isola bit 5
	LSL R7,R7,#5			; Desloca para PA6
	ORR R10,R10,R7
	
	AND R7,R5,#0x01 		; Isola bit 4
	LSL R7,R7,#8			; Desloca para PA8
	ORR R10,R10,R7

	LDR R11,=LCD_RS
	ORR R10, R10, R11		; RS = 1 (Modo Dados)
	BIC R10, R10, #LCD_EN	; EN = 0
	LDR R8,=GPIOA_ODR
	STR R10,[R8] 			; Escreve dados e controle
	BL delay 				; Espera estabilizar
	
	ORR R10,R10, #LCD_EN 	; EN = 1 (Pulso de Enable - Subida)
	STR R10,[R8]
	BL delay 				; Espera tempo mínimo
	
	BIC R10,R10,#LCD_EN		; EN = 0 (Pulso de Enable - Descida)
	STR R10,[R8]
	BL delay 				; Espera tempo de hold

	; --- Envia Nibble Menos Significativo (Bits 3-0) ---
	AND R5,R4,#0x0F			; Isola o nibble inferior
	
	; Mapeamento dos bits para GPIOA
	AND R7,R5,#0x08 		; Isola bit 3
	LSL R10,R7,#8			; Desloca para PA11
	
	AND R7,R5,#0x04 		; Isola bit 2
	LSL R7,R7,#3			; Desloca para PA5
	ORR R10,R10,R7
	
	AND R7,R5,#0x02 		; Isola bit 1
	LSL R7,R7,#5			; Desloca para PA6
	ORR R10,R10,R7
	
	AND R7,R5,#0x01 		; Isola bit 0
	LSL R7,R7,#8			; Desloca para PA8
	ORR R10,R10,R7
 
	ORR R10, R10, R11		; RS = 1 (Modo Dados)
	BIC R10, R10, #LCD_EN	; EN = 0
	LDR R8,=GPIOA_ODR
	STR R10,[R8] 			; Escreve dados e controle
	BL delay 				; Espera estabilizar
	
	ORR R10,R10, #LCD_EN 	; EN = 1 (Pulso de Enable - Subida)
	STR R10,[R8]
	BL delay 				; Espera tempo mínimo
	
	BIC R10,R10,#LCD_EN		; EN = 0 (Pulso de Enable - Descida)
	STR R10,[R8]
	BL delay 				; Espera tempo de hold
	
	POP {R11,R10,R8,R7,R5,R4,LR}
	BX LR

lcd_init
	PUSH {LR,R4}
	MOV R4,#0x33
	BL lcd_command
	MOV R4,#0x32
	BL lcd_command
	MOV R4,#0x20
	BL lcd_command
	MOV R4,#0x0E
	BL lcd_command
	MOV R4,#0x01
	BL lcd_command
	BL delay
	MOV R4,#0x06
	BL lcd_command
	POP {R4,LR}
	BX LR

delay_musical
    PUSH {R0,R1,R2,LR}
    ; R4 cont�m a dura��o da nota (quantas unidades de tempo esperar)
    MOV R0, R4

dml_outer
    MOV R1, #200        	; Ajuste fino do tempo externo (aumentado para notas mais lentas)
dml_mid
    MOV R2, #2000      		; Ajuste grosso do tempo interno (aumentado para mais delay)
dml_inner
    SUBS R2, R2, #1
    BNE dml_inner

    SUBS R1, R1, #1
    BNE dml_mid

    SUBS R0, R0, #1
    BNE dml_outer

    POP {R0,R1,R2,LR}
    BX LR

    
delay
	PUSH {LR,R0,R1}
	LDR R0,= 1          		; R0 = 1, modifica para diferentes delays
d_L1 
	LDR R1,= 10000      		; R1 = contagem do loop interno
d_L2 
	SUBS R1,R1,#1 
	BNE d_L2 
	SUBS R0,R0,#1
	BNE d_L1
	POP {R1,R0,LR}
	BX LR

	END
