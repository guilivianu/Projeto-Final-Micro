# Sintetizador Musical com STM32F103 (Assembly)

Este projeto consiste em um **Sintetizador Musical Monofônico** desenvolvido inteiramente em **Assembly (ARM Cortex-M3)** para o microcontrolador **STM32F103** (Blue Pill). O sistema funciona como um teclado musical capaz de gerar notas em diferentes oitavas, ajustar o timbre (duty cycle) e reproduzir melodias pré-programadas, com feedback visual via LCD e VU Meter de LEDs.

## 🎵 Funcionalidades

- **Teclado Musical:** 13 teclas para execução de notas (Dó a Si, incluindo sustenidos/bemóis implícitos na escala).
- **Geração de Som:** Utiliza o **Timer 3** em modo **PWM** para gerar frequências precisas.
- **Controle de Oitavas:** Alternância entre duas oitavas (Grave e Aguda).
- **Ajuste de Timbre:** Controle digital do _Duty Cycle_ do PWM, alterando a característica sonora e volume percebido.
- **Melodia Automática:** Reprodução automática da música _Dó Ré Mi Fá_ com controle de ritmo e pausas.
- **Interface Visual:**
  - **LCD 16x2:** Exibe a oitava selecionada e a porcentagem do timbre.
  - **VU Meter (8 LEDs):** Barra de LEDs que acende proporcionalmente à intensidade do timbre configurado.

## 🛠️ Hardware Necessário

- 1x Placa de Desenvolvimento **STM32F103C8T6** (Blue Pill).
- 1x Display LCD 16x2 (controlador HD44780 ou compatível).
- 1x Buzzer Passivo ou Alto-falante pequeno (com circuito de driver/transistor).
- 17x Botões (Push-buttons).
- 8x LEDs (para o VU Meter).
- Resistores diversos (para LEDs e botões se necessário, embora o código use pull-ups internos).
- Protoboard e Jumpers.

## 🔌 Pinagem e Conexões

O projeto faz uso intensivo dos portos GPIO. Abaixo está o mapeamento completo baseado no código fonte (`main.s`).

### Saída de Áudio

| Componente         | Pino STM32 | Função                       |
| :----------------- | :--------- | :--------------------------- |
| **Buzzer/Speaker** | **PB0**    | Saída PWM (Timer 3, Canal 3) |

### Controles (Botões)

Os botões utilizam lógica negativa (Pull-up interno ativado).

| Botão    | Pino | Função                          |
| :------- | :--- | :------------------------------ |
| **SW1**  | PB12 | Selecionar Oitava 1 (Aguda)     |
| **SW2**  | PB13 | Selecionar Oitava 2 (Grave)     |
| **SW3**  | PB14 | Aumentar Timbre (+)             |
| **SW4**  | PB15 | Diminuir Timbre (-)             |
| **SW5**  | PB5  | Nota Dó                         |
| **SW6**  | PB4  | Nota Ré                         |
| **SW7**  | PB3  | Nota Mi                         |
| **SW8**  | PA3  | Nota Fá                         |
| **SW9**  | PA4  | Nota Sol                        |
| **SW10** | PB8  | Nota Lá                         |
| **SW11** | PB9  | Nota Si                         |
| **SW12** | PB11 | **Tocar Melodia (Dó Ré Mi Fá)** |
| **SW13** | PB10 | Nota Dó (Alto)                  |
| **SW14** | PA7  | Nota Ré (Alto)                  |
| **SW15** | PC15 | Nota Mi (Alto)                  |
| **SW16** | PC14 | Nota Fá (Alto)                  |
| **SW17** | PC13 | Nota Sol (Alto)                 |

### Display LCD (Modo 4-bits) e LEDs

_Nota: O projeto compartilha pinos entre o barramento de dados do LCD e os LEDs do VU Meter._

| Pino LCD | Pino STM32 | Pino LED (VU Meter) |
| :------- | :--------- | :------------------ |
| **RS**   | PA15       | **LED 4**           |
| **EN**   | PA12       | -                   |
| **D4**   | PA8        | **LED 5**           |
| **D6**   | PA6        | **LED 6**           |
| **D5**   | PA5        | **LED 7**           |
| **D7**   | PA11       | **LED 8**           |
| -        | PA0        | **LED 1**           |
| -        | PA1        | **LED 2**           |
| -        | PA2        | **LED 3**           |

## 💻 Como Compilar e Gravar

Este projeto foi desenvolvido para ser montado utilizando ferramentas padrão para ARM Assembly (como Keil uVision).

1. **Ambiente:** Instale o Keil uVision MDK-ARM.
2. **Projeto:** Crie um novo projeto para o dispositivo `STM32F103C8`.
3. **Arquivos:** Adicione o arquivo `main.s` ao grupo de fontes do projeto.
4. **Configuração:**
   - Certifique-se de que o clock do sistema está configurado corretamente (o código assume clock padrão interno ou configuração via startup padrão).
   - Configure o depurador (ST-Link) nas opções do projeto.
5. **Build:** Compile o projeto (`F7`).
6. **Flash:** Grave na placa (`F8`).

## 🧠 Estrutura do Código

O código é puramente em Assembly e estruturado da seguinte forma:

- **Definições (EQU):** Mapeamento de endereços de memória dos registradores (RCC, GPIO, TIM3).
- **Tabelas (Lookup Tables):**
  - `notas_1` e `notas_2`: Valores de _Prescaler_ (PSC) para gerar as frequências das notas.
  - `melodia_notas` e `melodia_dur`: Sequência de notas e tempos para a música automática.
- **Loop Principal:**
  - Varredura de teclas (Polling).
  - Debounce simples.
  - Atualização do LCD.
  - Gerenciamento de estado (Oitava/Timbre).
- **Subrotinas:**
  - `config_inicial`: Configura periféricos.
  - `toca_nota`: Configura o Timer 3 com o valor da nota pressionada.
  - `som`: Atualiza os LEDs (VU Meter) baseado no Duty Cycle.
  - `lcd_*`: Rotinas de controle do display (inicialização, comando, dados).

## 📝 Licença

Este projeto foi desenvolvido como trabalho final acadêmico para a disciplina de Microcontroladores. Sinta-se livre para estudar e modificar.
