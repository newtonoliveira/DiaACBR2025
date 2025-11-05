program EmissorNFCe;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  Horse,
  Horse.Jhonson,
  Horse.CORS,
  uNFCeController in 'src\uNFCeController.pas',
  uNFCeModel in 'src\uNFCeModel.pas',
  uACBrManager in 'src\uACBrManager.pas',
  uPDFGenerator in 'src\uPDFGenerator.pas';

var
  App: THorse;

begin
  try
    // Configuração do Horse
    App := THorse.Create;

    // Middlewares
    App.Use(Jhonson());

    // Rotas
    App.Post('/nfce/emitir', TNFCeController.EmitirNFCe);
    App.Get('/nfce/status', TNFCeController.StatusServico);
    
    // Configurações do servidor
    App.Port := 9000;
    
    Writeln('=== EMISSOR NFCe ===');
    Writeln('Servidor iniciado na porta 9000');
    Writeln('Endpoints disponíveis:');
    Writeln('  POST /nfce/emitir - Emitir NFCe');
    Writeln('  GET  /nfce/status - Status do serviço');
    Writeln('Pressione Ctrl+C para parar o servidor');
    Writeln('========================');
    
    // Inicia o servidor
    App.Listen;
    
  except
    on E: Exception do
    begin
      Writeln('Erro ao iniciar servidor: ' + E.Message);
      Readln;
    end;
  end;
end.