unit uPDFGenerator;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  uNFCeModel;

type
  TPDFGenerator = class
  private
    procedure AdicionarCabecalho(var PDF: TStringList; NFCeData: TNFCeData);
    procedure AdicionarDadosEmitente(var PDF: TStringList; Emitente: TEmitente);
    procedure AdicionarDadosDestinatario(var PDF: TStringList; Destinatario: TDestinatario);
    procedure AdicionarItens(var PDF: TStringList; Itens: TObjectList<TItemNFCe>);
    procedure AdicionarTotais(var PDF: TStringList; Total: Double);
    procedure AdicionarRodape(var PDF: TStringList; ChaveAcesso: string);
    function GerarQRCode(ChaveAcesso: string): string;
  public
    function GerarDANFE(XMLNFCe: string; NFCeData: TNFCeData): TBytes;
  end;

implementation

uses
  System.NetEncoding;

function TPDFGenerator.GerarDANFE(XMLNFCe: string; NFCeData: TNFCeData): TBytes;
var
  PDF: TStringList;
  PDFContent: string;
  Stream: TStringStream;
begin
  PDF := TStringList.Create;
  try
    // Cabeçalho do PDF (formato simplificado)
    PDF.Add('%PDF-1.4');
    PDF.Add('1 0 obj');
    PDF.Add('<<');
    PDF.Add('/Type /Catalog');
    PDF.Add('/Pages 2 0 R');
    PDF.Add('>>');
    PDF.Add('endobj');
    
    PDF.Add('2 0 obj');
    PDF.Add('<<');
    PDF.Add('/Type /Pages');
    PDF.Add('/Kids [3 0 R]');
    PDF.Add('/Count 1');
    PDF.Add('>>');
    PDF.Add('endobj');
    
    PDF.Add('3 0 obj');
    PDF.Add('<<');
    PDF.Add('/Type /Page');
    PDF.Add('/Parent 2 0 R');
    PDF.Add('/MediaBox [0 0 612 792]');
    PDF.Add('/Contents 4 0 R');
    PDF.Add('/Resources <<');
    PDF.Add('  /Font <<');
    PDF.Add('    /F1 5 0 R');
    PDF.Add('  >>');
    PDF.Add('>>');
    PDF.Add('>>');
    PDF.Add('endobj');
    
    // Conteúdo da página
    AdicionarCabecalho(PDF, NFCeData);
    AdicionarDadosEmitente(PDF, NFCeData.Emitente);
    if Assigned(NFCeData.Destinatario) then
      AdicionarDadosDestinatario(PDF, NFCeData.Destinatario);
    AdicionarItens(PDF, NFCeData.Itens);
    AdicionarTotais(PDF, NFCeData.Total);
    AdicionarRodape(PDF, NFCeData.ChaveAcesso);
    
    // Fonte
    PDF.Add('5 0 obj');
    PDF.Add('<<');
    PDF.Add('/Type /Font');
    PDF.Add('/Subtype /Type1');
    PDF.Add('/BaseFont /Helvetica');
    PDF.Add('>>');
    PDF.Add('endobj');
    
    // Referências cruzadas
    PDF.Add('xref');
    PDF.Add('0 6');
    PDF.Add('0000000000 65535 f ');
    PDF.Add('0000000009 65535 n ');
    PDF.Add('0000000074 65535 n ');
    PDF.Add('0000000120 65535 n ');
    PDF.Add('0000000179 65535 n ');
    PDF.Add('0000000364 65535 n ');
    
    PDF.Add('trailer');
    PDF.Add('<<');
    PDF.Add('/Size 6');
    PDF.Add('/Root 1 0 R');
    PDF.Add('>>');
    PDF.Add('startxref');
    PDF.Add('492');
    PDF.Add('%%EOF');
    
    // Converte para bytes
    PDFContent := PDF.Text;
    Stream := TStringStream.Create(PDFContent, TEncoding.UTF8);
    try
      SetLength(Result, Stream.Size);
      Stream.ReadBuffer(Result[0], Stream.Size);
    finally
      Stream.Free;
    end;
    
  finally
    PDF.Free;
  end;
end;

procedure TPDFGenerator.AdicionarCabecalho(var PDF: TStringList; NFCeData: TNFCeData);
var
  Content: TStringList;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 16 Tf');
    Content.Add('50 750 Td');
    Content.Add('(DANFE NFCe - Documento Auxiliar da Nota Fiscal de Consumidor Eletronica) Tj');
    Content.Add('/F1 12 Tf');
    Content.Add('0 -20 Td');
    Content.Add('(Numero: ' + IntToStr(NFCeData.Numero) + ' Serie: ' + IntToStr(NFCeData.Serie) + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(Data de Emissao: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', NFCeData.DataEmissao) + ') Tj');
    Content.Add('ET');
    
    PDF.Add('4 0 obj');
    PDF.Add('<<');
    PDF.Add('/Length ' + IntToStr(Length(Content.Text)));
    PDF.Add('>>');
    PDF.Add('stream');
    PDF.AddStrings(Content);
    PDF.Add('endstream');
    PDF.Add('endobj');
    
  finally
    Content.Free;
  end;
end;

procedure TPDFGenerator.AdicionarDadosEmitente(var PDF: TStringList; Emitente: TEmitente);
var
  Content: TStringList;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 14 Tf');
    Content.Add('50 680 Td');
    Content.Add('(DADOS DO EMITENTE) Tj');
    Content.Add('/F1 10 Tf');
    Content.Add('0 -20 Td');
    Content.Add('(Razao Social: ' + Emitente.RazaoSocial + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(CNPJ: ' + Emitente.CNPJ + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(Endereco: ' + Emitente.Endereco + ', ' + Emitente.Numero + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(Bairro: ' + Emitente.Bairro + ' - ' + Emitente.Cidade + '/' + Emitente.UF + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(CEP: ' + Emitente.CEP + ' Tel: ' + Emitente.Telefone + ') Tj');
    Content.Add('ET');
    
  finally
    Content.Free;
  end;
end;

procedure TPDFGenerator.AdicionarDadosDestinatario(var PDF: TStringList; Destinatario: TDestinatario);
var
  Content: TStringList;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 14 Tf');
    Content.Add('50 580 Td');
    Content.Add('(DADOS DO DESTINATARIO) Tj');
    Content.Add('/F1 10 Tf');
    Content.Add('0 -20 Td');
    Content.Add('(Nome: ' + Destinatario.Nome + ') Tj');
    Content.Add('0 -15 Td');
    Content.Add('(CPF: ' + Destinatario.CPF + ') Tj');
    if Trim(Destinatario.Email) <> '' then
    begin
      Content.Add('0 -15 Td');
      Content.Add('(Email: ' + Destinatario.Email + ') Tj');
    end;
    Content.Add('ET');
    
  finally
    Content.Free;
  end;
end;

procedure TPDFGenerator.AdicionarItens(var PDF: TStringList; Itens: TObjectList<TItemNFCe>);
var
  Content: TStringList;
  Item: TItemNFCe;
  I: Integer;
  Y: Integer;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 14 Tf');
    Content.Add('50 500 Td');
    Content.Add('(ITENS DA NOTA FISCAL) Tj');
    Content.Add('/F1 9 Tf');
    Content.Add('0 -20 Td');
    Content.Add('(Cod | Descricao                    | Qtd  | Vl Unit | Vl Total) Tj');
    
    Y := 0;
    for I := 0 to Itens.Count - 1 do
    begin
      Item := Itens[I];
      Content.Add('0 -12 Td');
      Content.Add('(' + 
        Format('%-4s | %-25s | %4.2f | %7.2f | %8.2f', [
          Item.Codigo,
          Copy(Item.Descricao, 1, 25),
          Item.Quantidade,
          Item.ValorUnitario,
          Item.ValorTotal
        ]) + ') Tj');
      Inc(Y, 12);
    end;
    
    Content.Add('ET');
    
  finally
    Content.Free;
  end;
end;

procedure TPDFGenerator.AdicionarTotais(var PDF: TStringList; Total: Double);
var
  Content: TStringList;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 12 Tf');
    Content.Add('50 300 Td');
    Content.Add('(TOTAIS DA NOTA FISCAL) Tj');
    Content.Add('/F1 14 Tf');
    Content.Add('0 -25 Td');
    Content.Add('(VALOR TOTAL: R$ ' + FormatFloat('#,##0.00', Total) + ') Tj');
    Content.Add('ET');
    
  finally
    Content.Free;
  end;
end;

procedure TPDFGenerator.AdicionarRodape(var PDF: TStringList; ChaveAcesso: string);
var
  Content: TStringList;
  QRCode: string;
begin
  Content := TStringList.Create;
  try
    Content.Add('BT');
    Content.Add('/F1 10 Tf');
    Content.Add('50 200 Td');
    Content.Add('(CHAVE DE ACESSO) Tj');
    Content.Add('/F1 8 Tf');
    Content.Add('0 -15 Td');
    Content.Add('(' + ChaveAcesso + ') Tj');
    
    QRCode := GerarQRCode(ChaveAcesso);
    Content.Add('0 -30 Td');
    Content.Add('(QR CODE: ' + QRCode + ') Tj');
    
    Content.Add('0 -30 Td');
    Content.Add('(Consulte pela Chave de Acesso em:) Tj');
    Content.Add('0 -12 Td');
    Content.Add('(https://www.nfce.fazenda.sp.gov.br/NFCeConsultaPublica) Tj');
    
    Content.Add('0 -30 Td');
    Content.Add('(Esta e uma representacao grafica de uma NFCe.) Tj');
    Content.Add('0 -12 Td');
    Content.Add('(Consulte sempre a autenticidade no site da SEFAZ.) Tj');
    
    Content.Add('ET');
    
  finally
    Content.Free;
  end;
end;

function TPDFGenerator.GerarQRCode(ChaveAcesso: string): string;
begin
  // Simplificação do QR Code - em produção usar biblioteca específica
  Result := 'https://www.nfce.fazenda.sp.gov.br/qrcode?p=' + ChaveAcesso;
end;

end.