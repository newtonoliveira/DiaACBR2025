unit uNFCeController;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.NetEncoding,
  Horse,
  uNFCeModel,
  uACBrManager,
  uPDFGenerator,
  System.IOUtils;

type
  TNFCeController = class
  public
    class procedure EmitirNFCe(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure StatusServico(Req: THorseRequest; Res: THorseResponse; Next: TProc);
  end;

implementation

class procedure TNFCeController.EmitirNFCe(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  JSONBody: TJSONObject;
  NFCeData: TNFCeData;
  ACBrManager: TACBrManager;
  PDFGenerator: TPDFGenerator;
  XMLNFCe: string;
  PDFBytes: TBytes;
  ResponseJSON: TJSONObject;
  lPathNF,lPathJson,lPathXML:string;
begin
  try
    Writeln('[' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now) + '] Nova requisição de emissão NFCe recebida');

    // Parse do JSON recebido
    JSONBody := TJSONObject.ParseJSONValue(Req.Body) as TJSONObject;
    if not Assigned(JSONBody) then
    begin
      Res.Status(400).Send(TJSONObject.Create.AddPair('erro', 'JSON inválido'));
      Exit;
    end;

    try
      lPathNF := TPath.Combine(TDirectory.GetCurrentDirectory,'NF');
      lPathJson := TPath.Combine(lPathNF,'JSON');
      lPathXML := TPath.Combine(lPathNF,'XML');

      if not TDirectory.Exists( lPathNF) then
         TDirectory.CreateDirectory(lPathNF);

      if not TDirectory.Exists(lPathJson ) then
         TDirectory.CreateDirectory(lPathJson);

      if not TDirectory.Exists(lPathXML) then
         TDirectory.CreateDirectory(lPathXML);

      // Converte JSON para objeto NFCe
      NFCeData := TNFCeData.FromJSON(JSONBody);
      Writeln('Dados da NFCe:');
      Writeln('  Emitente: ' + NFCeData.Emitente.RazaoSocial);
      Writeln('  CNPJ: ' + NFCeData.Emitente.CNPJ);
      Writeln('  Destinatário: ' + NFCeData.Destinatario.Nome);
      Writeln('  CPF: ' + NFCeData.Destinatario.CPF);
      Writeln('  Total de itens: ' + IntToStr(NFCeData.Itens.Count-1));
      Writeln('  Valor total: R$ ' + FormatFloat('#,##0.00', NFCeData.Total));

      TFile.WriteAllText( TPath.Combine(lPathJson,NFCeData.Numero.ToString)+'.JSON',JSONBody.ToJSON);

      // Gera NFCe com ACBr
      ACBrManager := TACBrManager.Create;
      try
        Writeln('Gerando NFCe com ACBr...');
        XMLNFCe := ACBrManager.GerarNFCe(NFCeData);

        TFile.WriteAllText( TPath.Combine(lPathXML,NFCeData.Numero.ToString)+'.XML',XMLNFCe);

        Writeln('NFCe gerada com sucesso!');

        // Prepara resposta
        ResponseJSON := TJSONObject.Create;
        ResponseJSON.AddPair('sucesso', TJSONBool.Create(True));
        ResponseJSON.AddPair('chave', NFCeData.ChaveAcesso);
        ResponseJSON.AddPair('numero', TJSONNumber.Create(NFCeData.Numero));
        ResponseJSON.AddPair('xml', XMLNFCe);
        ResponseJSON.AddPair('pdf_base64', TNetEncoding.Base64.EncodeBytesToString(PDFBytes));
        ResponseJSON.AddPair('pdf_posprinter',ACBrManager.DanfeEscPOS);

        Writeln('Resposta enviada com sucesso!');
        Writeln('Chave de acesso: ' + NFCeData.ChaveAcesso);
        Writeln('================================');

        Res.Status(200).Send(ResponseJSON);

      finally
        ACBrManager.Free;
      end;

    finally
      NFCeData.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('ERRO: ' + E.Message);
      ResponseJSON := TJSONObject.Create;
      ResponseJSON.AddPair('sucesso', TJSONBool.Create(False));
      ResponseJSON.AddPair('erro', E.Message);
      Res.Status(500).Send(ResponseJSON);
    end;
  end;
end;

class procedure TNFCeController.StatusServico(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  ResponseJSON: TJSONObject;
begin
  Writeln('[' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now) + '] Consulta de status do serviço');
  
  ResponseJSON := TJSONObject.Create;
  ResponseJSON.AddPair('status', 'online');
  ResponseJSON.AddPair('servico', 'Emissor NFCe');
  ResponseJSON.AddPair('versao', '1.0.0');
  ResponseJSON.AddPair('timestamp', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now));
  
  Res.Status(200).Send(ResponseJSON);
end;

end.