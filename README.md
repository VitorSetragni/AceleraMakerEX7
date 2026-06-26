# AceleraMakerEX7

Projeto 7 COBOL - Consulta e Atualização de Clientes com CICS/KICKS e arquivo VSAM.

Este projeto implementa uma transação online para consultar clientes cadastrados em um arquivo VSAM e permitir a atualização dos campos de telefone e cidade.

A transação utilizada é:

```text
CLIE
```

O programa principal é:

```text
CLIPGM
```

## Objetivo

Desenvolver uma aplicação online em COBOL CICS/KICKS para:

- consultar um cliente pelo código;
- exibir os dados cadastrados;
- alterar telefone e cidade;
- salvar as alterações no arquivo VSAM;
- apresentar mensagens de retorno na tela.

## Estrutura do projeto

```text
AceleraMakerEX7/
├── BMS/
│   └── MAPCLI.bms
├── COBOL/
│   └── CLIPGM.cbl
├── DATA/
│   └── CLIENTES.txt
├── JCL/
│   ├── CRIA_VSAM_CLIENTES.jcl
│   ├── GERA_MAPA_CLIENTES.jcl
│   └── COMPILA_CLIPGM.jcl
├── CONFIG_KICKS/
│   └── CONFIGURACAO_KICKS.txt
├── PRINTS/
│   ├── 01_tela_inicial.png
│   ├── 02_cliente_encontrado.png
│   ├── 03_alteracao_gravada.png
│   └── 04_cliente_nao_encontrado.png
└── README.md
```

## Arquivos principais

### COBOL/CLIPGM.cbl

Programa COBOL responsável pela lógica da transação online.

Funções principais:

- receber os dados digitados na tela;
- identificar a tecla pressionada pelo usuário;
- consultar cliente no arquivo VSAM;
- atualizar telefone e cidade;
- retornar mensagens para a tela;
- encerrar a transação com PF3.

### BMS/MAPCLI.bms

Mapa BMS responsável pelo layout da tela utilizada na transação.

Campos da tela:

- código do cliente;
- nome completo;
- telefone;
- cidade;
- mensagem de situação;
- opções PF3, PF5 e PF6.

### JCL/CRIA_VSAM_CLIENTES.jcl

JCL responsável por criar e carregar o arquivo VSAM de clientes.

Arquivo gerado:

```text
HERC01.EX7.CLIENTES.KSDS
```

### JCL/GERA_MAPA_CLIENTES.jcl

JCL utilizado para gerar o mapa BMS da tela.

### JCL/COMPILA_CLIPGM.jcl

JCL utilizado para compilar o programa COBOL CICS/KICKS.

## Layout do arquivo VSAM

O arquivo de clientes utiliza o seguinte layout:

```text
Campo       Tamanho
CODCLI      6
NOME        30
TELEFONE    15
CIDADE      20
```

A chave do arquivo é o código do cliente, com tamanho de 6 posições.

Exemplo de registro:

```text
000321MARIA APARECIDA SOUZA        31 98877-6655  BELO HORIZONTE
```

## Funcionamento da transação

A transação `CLIE` chama o programa `CLIPGM`.

Na tela, o usuário informa o código do cliente e utiliza as teclas de função para executar as operações.

### PF5 - Pesquisar

Consulta o cliente no arquivo VSAM.

Se o código existir, os dados do cliente são exibidos na tela.

Mensagem esperada:

```text
CLIENTE ENCONTRADO.
```

Se o código não existir, os campos são limpos e a tela exibe:

```text
CLIENTE NAO ENCONTRADO.
```

### PF6 - Gravar

Atualiza os campos de telefone e cidade do cliente já consultado.

Mensagem esperada:

```text
ALTERACAO REALIZADA.
```

### PF3 - Encerrar

Finaliza a transação e retorna ao ambiente anterior.

## Datasets utilizados

Bibliotecas do projeto:

```text
HERC01.P7COBOL
HERC01.P7BMS
HERC01.P7JCL
```

Membros utilizados:

```text
HERC01.P7COBOL(CLIPGM)
HERC01.P7BMS(MAPCLI)
HERC01.P7JCL(VSAMCLI)
HERC01.P7JCL(MAPCLI)
HERC01.P7JCL(BLDCLIP)
```

Arquivo VSAM:

```text
HERC01.EX7.CLIENTES.KSDS
```

## Configuração no KICKS

Para executar a transação, é necessário configurar os seguintes itens no KICKS:

```text
PCT:
  CLIE -> CLIPGM

PPT:
  CLIPGM
  MAPCLI

FCT:
  CLIENTES -> HERC01.EX7.CLIENTES.KSDS
```

O arquivo `CONFIG_KICKS/CONFIGURACAO_KICKS.txt` contém um resumo da configuração utilizada.

## Como executar

### 1. Iniciar o TK5

No terminal do computador, iniciar o TK5 normalmente:

```bash
./mvs
```

### 2. Acessar o terminal 3270

Em outro terminal, conectar ao TK5:

```bash
c3270 127.0.0.1:3270
```

### 3. Entrar no TSO

Usuário:

```text
HERC01
```

Senha:

```text
CUL8TR
```

### 4. Criar as bibliotecas do projeto

Criar as seguintes bibliotecas no ISPF:

```text
HERC01.P7COBOL
HERC01.P7BMS
HERC01.P7JCL
```

Parâmetros utilizados:

```text
RECFM: FB
LRECL: 80
BLKSIZE: 800
DIR BLOCKS: 10
SPACE: TRACKS
PRIMARY: 3
SECONDARY: 2
```

### 5. Copiar os membros

Copiar os arquivos para os respectivos membros:

```text
COBOL/CLIPGM.cbl  -> HERC01.P7COBOL(CLIPGM)
BMS/MAPCLI.bms    -> HERC01.P7BMS(MAPCLI)
```

JCLs:

```text
JCL/CRIA_VSAM_CLIENTES.jcl -> HERC01.P7JCL(VSAMCLI)
JCL/GERA_MAPA_CLIENTES.jcl -> HERC01.P7JCL(MAPCLI)
JCL/COMPILA_CLIPGM.jcl     -> HERC01.P7JCL(BLDCLIP)
```

### 6. Executar os JCLs

Executar os JCLs na seguinte ordem:

```text
1. VSAMCLI
2. MAPCLI
3. BLDCLIP
```

O retorno esperado é `MAXCC=0000` ou `MAXCC=0004`, dependendo da etapa executada.

### 7. Entrar no KICKS

No TSO, executar:

```text
KICKS
```

Em seguida, chamar a transação:

```text
CLIE
```

## Testes realizados

### Teste 1 - Abertura da tela

Ao chamar a transação `CLIE`, o sistema apresenta a tela inicial de consulta e manutenção de clientes.

Arquivo:

```text
PRINTS/01_tela_inicial.png
```

### Teste 2 - Consulta de cliente existente

Código utilizado:

```text
000321
```

Tecla utilizada:

```text
PF5
```

Resultado esperado:

```text
CLIENTE ENCONTRADO.
```

Arquivo:

```text
PRINTS/02_cliente_encontrado.png
```

### Teste 3 - Alteração de telefone e cidade

Cliente utilizado:

```text
000321
```

Novos dados:

```text
Telefone: 31 97711-2244
Cidade: CONTAGEM
```

Tecla utilizada:

```text
PF6
```

Resultado esperado:

```text
ALTERACAO REALIZADA.
```

Arquivo:

```text
PRINTS/03_alteracao_gravada.png
```

### Teste 4 - Consulta de cliente inexistente

Código utilizado:

```text
999999
```

Tecla utilizada:

```text
PF5
```

Resultado esperado:

```text
CLIENTE NAO ENCONTRADO.
```

Arquivo:

```text
PRINTS/04_cliente_nao_encontrado.png
```

## Telas do sistema

### Tela inicial

![Tela inicial](PRINTS/01_tela_inicial.png)

### Cliente encontrado

![Cliente encontrado](PRINTS/02_cliente_encontrado.png)

### Alteração gravada

![Alteração gravada](PRINTS/03_alteracao_gravada.png)

### Cliente não encontrado

![Cliente não encontrado](PRINTS/04_cliente_nao_encontrado.png)

## Observações

O projeto foi desenvolvido para ambiente TK5/MVS 3.8J utilizando KICKS para simular o funcionamento de uma aplicação CICS.

O programa segue o modelo de aplicação online, utilizando mapa BMS para a tela, comandos CICS/KICKS para comunicação com o terminal e arquivo VSAM para armazenamento dos dados dos clientes.
