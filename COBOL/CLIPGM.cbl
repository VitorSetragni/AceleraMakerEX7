       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLIPGM.
       AUTHOR. VITOR SETRAGNI.
      ******************************************************************
      * PROJETO 7 - CONSULTA E ATUALIZACAO DE CLIENTES EM CICS/KICKS   *
      * TRANSACAO: CLIE                                                 *
      * MAPSET...: MAPCLI                                               *
      * MAPA.....: TELCLI                                               *
      * ARQUIVO..: CLIENTES                                             *
      ******************************************************************
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-TECLA-PF3              PIC X VALUE X'F3'.
       77  WS-TECLA-PF5              PIC X VALUE X'F5'.
       77  WS-TECLA-PF6              PIC X VALUE X'F6'.
       77  WS-RESPOSTA-CICS          PIC S9(4) COMP VALUE +0.
       77  WS-TAMANHO-REGISTRO       PIC S9(4) COMP VALUE +80.
       77  WS-TAMANHO-COMMAREA       PIC S9(4) COMP VALUE +112.

       01  AREA-CONTROLE-TELA.
           05  CT-CODIGO-CLIENTE     PIC X(06).
           05  CT-NOME-CLIENTE       PIC X(30).
           05  CT-TELEFONE-CLIENTE   PIC X(15).
           05  CT-CIDADE-CLIENTE     PIC X(20).
           05  CT-MENSAGEM-TELA      PIC X(40).
           05  CT-CLIENTE-CARREGADO  PIC X(01).

       01  REGISTRO-CLIENTE.
           05  ARQ-CODIGO-CLIENTE    PIC X(06).
           05  ARQ-NOME-CLIENTE      PIC X(30).
           05  ARQ-TELEFONE-CLIENTE  PIC X(15).
           05  ARQ-CIDADE-CLIENTE    PIC X(20).
           05  ARQ-ESPACO-RESERVADO  PIC X(09).

           COPY MAPCLI.

       PROCEDURE DIVISION.
       ROTINA-PRINCIPAL.
           IF EIBCALEN = ZERO
              GO TO PREPARAR-TELA-INICIAL.

           MOVE DFHCOMMAREA TO AREA-CONTROLE-TELA.
           GO TO RECEBER-TELA.

       PREPARAR-TELA-INICIAL.
           MOVE SPACES TO AREA-CONTROLE-TELA.
           MOVE 'N' TO CT-CLIENTE-CARREGADO.
           MOVE 'DIGITE O CODIGO E PRESSIONE PF5.'
             TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       RECEBER-TELA.
           EXEC KICKS
                RECEIVE MAP('TELCLI')
                        MAPSET('MAPCLI')
                        INTO(TELCLII)
                        NOHANDLE
           END-EXEC.

           MOVE CDCLII TO CT-CODIGO-CLIENTE.
           MOVE TELATI TO CT-TELEFONE-CLIENTE.
           MOVE CIDATI TO CT-CIDADE-CLIENTE.

           IF EIBAID = WS-TECLA-PF3
              GO TO ENCERRAR-TRANSACAO.

           IF EIBAID = WS-TECLA-PF5
              GO TO CONSULTAR-CLIENTE.

           IF EIBAID = WS-TECLA-PF6
              GO TO GRAVAR-ALTERACAO.

           MOVE 'USE PF3, PF5 OU PF6.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       CONSULTAR-CLIENTE.
           IF CT-CODIGO-CLIENTE = SPACES
              GO TO SEM-CODIGO.

           MOVE ZERO TO WS-RESPOSTA-CICS.

           EXEC KICKS
                READ DATASET('CLIENTES')
                     INTO(REGISTRO-CLIENTE)
                     RIDFLD(CT-CODIGO-CLIENTE)
                     RESP(WS-RESPOSTA-CICS)
                     NOHANDLE
           END-EXEC.

           IF WS-RESPOSTA-CICS = ZERO
              GO TO CLIENTE-ENCONTRADO.

           IF WS-RESPOSTA-CICS = 13
              GO TO CLIENTE-NAO-ENCONTRADO.

           MOVE 'ERRO NA CONSULTA DO VSAM.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       GRAVAR-ALTERACAO.
           IF CT-CODIGO-CLIENTE = SPACES
              GO TO SEM-CODIGO.

           MOVE ZERO TO WS-RESPOSTA-CICS.

           EXEC KICKS
                READ DATASET('CLIENTES')
                     INTO(REGISTRO-CLIENTE)
                     RIDFLD(CT-CODIGO-CLIENTE)
                     UPDATE
                     RESP(WS-RESPOSTA-CICS)
                     NOHANDLE
           END-EXEC.

           IF WS-RESPOSTA-CICS = ZERO
              GO TO ATUALIZAR-CLIENTE.

           IF WS-RESPOSTA-CICS = 13
              GO TO CLIENTE-NAO-ENCONTRADO.

           MOVE 'ERRO AO LER CLIENTE PARA UPDATE.'
             TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       SEM-CODIGO.
           MOVE 'INFORME O CODIGO DO CLIENTE.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       CLIENTE-ENCONTRADO.
           MOVE ARQ-CODIGO-CLIENTE   TO CT-CODIGO-CLIENTE.
           MOVE ARQ-NOME-CLIENTE     TO CT-NOME-CLIENTE.
           MOVE ARQ-TELEFONE-CLIENTE TO CT-TELEFONE-CLIENTE.
           MOVE ARQ-CIDADE-CLIENTE   TO CT-CIDADE-CLIENTE.
           MOVE 'S' TO CT-CLIENTE-CARREGADO.
           MOVE 'CLIENTE ENCONTRADO.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       CLIENTE-NAO-ENCONTRADO.
           MOVE SPACES TO CT-NOME-CLIENTE.
           MOVE SPACES TO CT-TELEFONE-CLIENTE.
           MOVE SPACES TO CT-CIDADE-CLIENTE.
           MOVE 'N' TO CT-CLIENTE-CARREGADO.
           MOVE 'CLIENTE NAO ENCONTRADO.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       ATUALIZAR-CLIENTE.
           MOVE CT-TELEFONE-CLIENTE TO ARQ-TELEFONE-CLIENTE.
           MOVE CT-CIDADE-CLIENTE   TO ARQ-CIDADE-CLIENTE.
           MOVE ZERO TO WS-RESPOSTA-CICS.

           EXEC KICKS
                REWRITE DATASET('CLIENTES')
                        FROM(REGISTRO-CLIENTE)
                        LENGTH(WS-TAMANHO-REGISTRO)
                        RESP(WS-RESPOSTA-CICS)
                        NOHANDLE
           END-EXEC.

           IF WS-RESPOSTA-CICS = ZERO
              GO TO ALTERACAO-REALIZADA.

           MOVE 'ERRO AO ATUALIZAR CLIENTE.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       ALTERACAO-REALIZADA.
           MOVE ARQ-NOME-CLIENTE     TO CT-NOME-CLIENTE.
           MOVE ARQ-TELEFONE-CLIENTE TO CT-TELEFONE-CLIENTE.
           MOVE ARQ-CIDADE-CLIENTE   TO CT-CIDADE-CLIENTE.
           MOVE 'S' TO CT-CLIENTE-CARREGADO.
           MOVE 'ALTERACAO REALIZADA.' TO CT-MENSAGEM-TELA.
           GO TO ENVIAR-TELA.

       ENVIAR-TELA.
           MOVE LOW-VALUES TO TELCLIO.

           MOVE 6  TO CDCLIL.
           MOVE CT-CODIGO-CLIENTE   TO CDCLIO.

           MOVE 30 TO NMCLIL.
           MOVE CT-NOME-CLIENTE     TO NMCLIO.

           MOVE 15 TO TELATL.
           MOVE CT-TELEFONE-CLIENTE TO TELATO.

           MOVE 20 TO CIDATL.
           MOVE CT-CIDADE-CLIENTE   TO CIDATO.

           MOVE 40 TO MSGATL.
           MOVE CT-MENSAGEM-TELA    TO MSGATO.

           EXEC KICKS
                SEND MAP('TELCLI')
                     MAPSET('MAPCLI')
                     FROM(TELCLIO)
                     ERASE
                     FREEKB
           END-EXEC.

           EXEC KICKS
                RETURN TRANSID('CLIE')
                       COMMAREA(AREA-CONTROLE-TELA)
                       LENGTH(WS-TAMANHO-COMMAREA)
           END-EXEC.

       ENCERRAR-TRANSACAO.
           EXEC KICKS
                RETURN
           END-EXEC.
