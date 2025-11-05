unit uNFCeModel;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Generics.Collections;

type
  // Classe para dados do emitente
  TEmitente = class
  public
    CNPJ: string;
    RazaoSocial: string;
    NomeFantasia: string;
    InscricaoEstadual: string;
    Endereco: string;
    Numero: string;
    Bairro: string;
    Cidade: string;
    UF: string;
    CEP: string;
    Telefone: string;
    Email: string;
    
    class function FromJSON(JSON: TJSONObject): TEmitente;
  end;

  // Classe para dados do destinatário
  TDestinatario = class
  public
    CPF: string;
    Nome: string;
    Email: string;
    
    class function FromJSON(JSON: TJSONObject): TDestinatario;
  end;

  // Classe para itens da NFCe
  TItemNFCe = class
  public
    Codigo: string;
    Descricao: string;
    NCM: string;
    CFOP: string;
    Unidade: string;
    Quantidade: Double;
    ValorUnitario: Double;
    ValorTotal: Double;
    AliquotaICMS: Double;
    
    class function FromJSON(JSON: TJSONObject): TItemNFCe;
  end;

  // Classe para dados do cartão (TEF)
  TCard = class
  public
    tpIntegra: string;  // Tipo de integração (1=Integrado, 2=Não integrado)
    CNPJ: string;       // CNPJ da credenciadora
    tBand: string;      // Bandeira do cartão (01=Visa, 02=Master, etc.)
    cAut: string;       // Código de autorização/NSU
    
    constructor Create;
    class function FromJSON(JSON: TJSONObject): TCard;
  end;

  // Classe para detalhamento do pagamento
  TDetPag = class
  private
    FCard: TCard;
  public
    tPag: string;       // Tipo de pagamento (01=Dinheiro, 03=Cartão Crédito, 04=Cartão Débito, etc.)
    vPag: Double;       // Valor do pagamento
    
    constructor Create;
    destructor Destroy; override;
    
    property Card: TCard read FCard write FCard;
    
    class function FromJSON(JSON: TJSONObject): TDetPag;
  end;

  // Classe para grupo de pagamentos
  TPagamento = class
  private
    FDetPag: TObjectList<TDetPag>;
  public
    vTroco: Double;     // Valor do troco
    
    constructor Create;
    destructor Destroy; override;
    
    property DetPag: TObjectList<TDetPag> read FDetPag;
    
    class function FromJSON(JSON: TJSONObject): TPagamento;
  end;

  // Classe principal da NFCe
  TNFCeData = class
  private
    FItens: TObjectList<TItemNFCe>;
  public
    Numero: Integer;
    Serie: Integer;
    ChaveAcesso: string;
    DataEmissao: TDateTime;
    Emitente: TEmitente;
    Destinatario: TDestinatario;
    Pagamento: TPagamento;
    Total: Double;
    
    constructor Create;
    destructor Destroy; override;
    
    property Itens: TObjectList<TItemNFCe> read FItens;
    
    class function FromJSON(JSON: TJSONObject): TNFCeData;
    procedure CalcularTotal;
    procedure GerarChaveAcesso;
  end;

implementation

uses
  System.DateUtils;

{ TEmitente }

class function TEmitente.FromJSON(JSON: TJSONObject): TEmitente;
begin
  Result := TEmitente.Create;
  
  if Assigned(JSON.GetValue('cnpj')) then
    Result.CNPJ := JSON.GetValue('cnpj').Value;
  if Assigned(JSON.GetValue('razaoSocial')) then
    Result.RazaoSocial := JSON.GetValue('razaoSocial').Value;
  if Assigned(JSON.GetValue('nomeFantasia')) then
    Result.NomeFantasia := JSON.GetValue('nomeFantasia').Value;
  if Assigned(JSON.GetValue('inscricaoEstadual')) then
    Result.InscricaoEstadual := JSON.GetValue('inscricaoEstadual').Value;
  if Assigned(JSON.GetValue('endereco')) then
    Result.Endereco := JSON.GetValue('endereco').Value;
  if Assigned(JSON.GetValue('numero')) then
    Result.Numero := JSON.GetValue('numero').Value;
  if Assigned(JSON.GetValue('bairro')) then
    Result.Bairro := JSON.GetValue('bairro').Value;
  if Assigned(JSON.GetValue('cidade')) then
    Result.Cidade := JSON.GetValue('cidade').Value;
  if Assigned(JSON.GetValue('uf')) then
    Result.UF := JSON.GetValue('uf').Value;
  if Assigned(JSON.GetValue('cep')) then
    Result.CEP := JSON.GetValue('cep').Value;
  if Assigned(JSON.GetValue('telefone')) then
    Result.Telefone := JSON.GetValue('telefone').Value;
  if Assigned(JSON.GetValue('email')) then
    Result.Email := JSON.GetValue('email').Value;
end;

{ TDestinatario }

class function TDestinatario.FromJSON(JSON: TJSONObject): TDestinatario;
begin
  Result := TDestinatario.Create;
  
  if Assigned(JSON.GetValue('cpf')) then
    Result.CPF := JSON.GetValue('cpf').Value;
  if Assigned(JSON.GetValue('nome')) then
    Result.Nome := JSON.GetValue('nome').Value;
  if Assigned(JSON.GetValue('email')) then
    Result.Email := JSON.GetValue('email').Value;
end;

{ TCard }

constructor TCard.Create;
begin
  inherited;
  tpIntegra := '1'; // Padrão: integrado
end;

class function TCard.FromJSON(JSON: TJSONObject): TCard;
begin
  Result := TCard.Create;
  
  if Assigned(JSON.GetValue('tpIntegra')) then
    Result.tpIntegra := JSON.GetValue('tpIntegra').Value;
  if Assigned(JSON.GetValue('CNPJ')) then
    Result.CNPJ := JSON.GetValue('CNPJ').Value;
  if Assigned(JSON.GetValue('tBand')) then
    Result.tBand := JSON.GetValue('tBand').Value;
  if Assigned(JSON.GetValue('cAut')) then
    Result.cAut := JSON.GetValue('cAut').Value;
end;

{ TDetPag }

constructor TDetPag.Create;
begin
  inherited;
  FCard := nil;
  vPag := 0;
end;

destructor TDetPag.Destroy;
begin
  if Assigned(FCard) then
    FCard.Free;
  inherited;
end;

class function TDetPag.FromJSON(JSON: TJSONObject): TDetPag;
begin
  Result := TDetPag.Create;
  
  if Assigned(JSON.GetValue('tPag')) then
    Result.tPag := JSON.GetValue('tPag').Value;
  if Assigned(JSON.GetValue('vPag')) then
    Result.vPag := StrToFloatDef(JSON.GetValue('vPag').Value, 0);
  if Assigned(JSON.GetValue('card')) then
    Result.Card := TCard.FromJSON(JSON.GetValue('card') as TJSONObject);
end;

{ TPagamento }

constructor TPagamento.Create;
begin
  inherited;
  FDetPag := TObjectList<TDetPag>.Create(True);
  vTroco := 0;
end;

destructor TPagamento.Destroy;
begin
  FDetPag.Free;
  inherited;
end;

class function TPagamento.FromJSON(JSON: TJSONObject): TPagamento;
var
  DetPagArray: TJSONArray;
  DetPagJSON: TJSONObject;
  DetPag: TDetPag;
  I: Integer;
begin
  Result := TPagamento.Create;
  
  try
    if Assigned(JSON.GetValue('vTroco')) then
      Result.vTroco := StrToFloatDef(JSON.GetValue('vTroco').Value, 0);
    
    if Assigned(JSON.GetValue('detPag')) then
    begin
      DetPagArray := JSON.GetValue('detPag') as TJSONArray;
      for I := 0 to DetPagArray.Count - 1 do
      begin
        DetPagJSON := DetPagArray.Items[I] as TJSONObject;
        DetPag := TDetPag.FromJSON(DetPagJSON);
        Result.DetPag.Add(DetPag);
      end;
    end;
  except
    Result.Free;
    raise;
  end;
end;

{ TItemNFCe }

class function TItemNFCe.FromJSON(JSON: TJSONObject): TItemNFCe;
begin
  Result := TItemNFCe.Create;
  
  if Assigned(JSON.GetValue('codigo')) then
    Result.Codigo := JSON.GetValue('codigo').Value;
  if Assigned(JSON.GetValue('descricao')) then
    Result.Descricao := JSON.GetValue('descricao').Value;
  if Assigned(JSON.GetValue('ncm')) then
    Result.NCM := JSON.GetValue('ncm').Value;
  if Assigned(JSON.GetValue('cfop')) then
    Result.CFOP := JSON.GetValue('cfop').Value;
  if Assigned(JSON.GetValue('unidade')) then
    Result.Unidade := JSON.GetValue('unidade').Value;
  if Assigned(JSON.GetValue('quantidade')) then
    Result.Quantidade := StrToFloatDef(JSON.GetValue('quantidade').Value, 0);
  if Assigned(JSON.GetValue('valorUnitario')) then
    Result.ValorUnitario := StrToFloatDef(JSON.GetValue('valorUnitario').Value, 0);
  if Assigned(JSON.GetValue('aliquotaICMS')) then
    Result.AliquotaICMS := StrToFloatDef(JSON.GetValue('aliquotaICMS').Value, 0);
    
  Result.ValorTotal := Result.Quantidade * Result.ValorUnitario;
end;

{ TNFCeData }

constructor TNFCeData.Create;
begin
  inherited;
  FItens := TObjectList<TItemNFCe>.Create(True);
  Pagamento := TPagamento.Create;
  DataEmissao := Now;
  Serie := 1;
end;

destructor TNFCeData.Destroy;
begin
  if Assigned(Emitente) then
    Emitente.Free;
  if Assigned(Destinatario) then
    Destinatario.Free;
  if Assigned(Pagamento) then
    Pagamento.Free;
  FItens.Free;
  inherited;
end;

class function TNFCeData.FromJSON(JSON: TJSONObject): TNFCeData;
var
  ItensArray: TJSONArray;
  ItemJSON: TJSONObject;
  Item: TItemNFCe;
  I: Integer;
begin
  Result := TNFCeData.Create;
  
  try
    // Número da NFCe
    if Assigned(JSON.GetValue('numero')) then
      Result.Numero := StrToIntDef(JSON.GetValue('numero').Value, 1)
    else
      Result.Numero := 1;
    
    // Emitente
    if Assigned(JSON.GetValue('emitente')) then
      Result.Emitente := TEmitente.FromJSON(JSON.GetValue('emitente') as TJSONObject);
    
    // Destinatário
    if Assigned(JSON.GetValue('destinatario')) then
      Result.Destinatario := TDestinatario.FromJSON(JSON.GetValue('destinatario') as TJSONObject);
    
    // Itens
    if Assigned(JSON.GetValue('itens')) then
    begin
      ItensArray := JSON.GetValue('itens') as TJSONArray;
      for I := 0 to ItensArray.Count - 1 do
      begin
        ItemJSON := ItensArray.Items[I] as TJSONObject;
        Item := TItemNFCe.FromJSON(ItemJSON);
        Result.Itens.Add(Item);
      end;
    end;
    
    // Pagamento
    if Assigned(JSON.GetValue('pag')) then
    begin
      Result.Pagamento.Free;
      Result.Pagamento := TPagamento.FromJSON(JSON.GetValue('pag') as TJSONObject);
    end;
    
    // Calcula total e gera chave
    Result.CalcularTotal;
    Result.GerarChaveAcesso;
    
  except
    Result.Free;
    raise;
  end;
end;

procedure TNFCeData.CalcularTotal;
var
  Item: TItemNFCe;
begin
  Total := 0;
  for Item in Itens do
    Total := Total + Item.ValorTotal;
end;

procedure TNFCeData.GerarChaveAcesso;
var
  CodigoUF: string;
  AAMM: string;
  CNPJEmitente: string;
  Modelo: string;
  SerieStr: string;
  NumeroStr: string;
  TipoEmissao: string;
  CodigoNumerico: string;
  DV: string;
begin
  // Simplificação da geração da chave de acesso
  CodigoUF := '35'; // SP
  AAMM := FormatDateTime('yymm', DataEmissao);
  CNPJEmitente := StringReplace(Emitente.CNPJ, '.', '', [rfReplaceAll]);
  CNPJEmitente := StringReplace(CNPJEmitente, '/', '', [rfReplaceAll]);
  CNPJEmitente := StringReplace(CNPJEmitente, '-', '', [rfReplaceAll]);
  Modelo := '65'; // NFCe
  SerieStr := Format('%.3d', [Serie]);
  NumeroStr := Format('%.9d', [Numero]);
  TipoEmissao := '1'; // Normal
  CodigoNumerico := Format('%.8d', [Random(99999999)]);
  
  ChaveAcesso := CodigoUF + AAMM + CNPJEmitente + Modelo + SerieStr + NumeroStr + TipoEmissao + CodigoNumerico;
  
  // Cálculo simplificado do DV (deveria usar módulo 11)
  DV := IntToStr(Random(9) + 1);
  ChaveAcesso := ChaveAcesso + DV;
end;

end.