unit uNFCeDTO;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Generics.Collections;

type
  // Classe para dados do emitente
  TEmitenteDTO = class
  private
    FCNPJ: string;
    FRazaoSocial: string;
    FNomeFantasia: string;
    FInscricaoEstadual: string;
    FEndereco: string;
    FNumero: string;
    FBairro: string;
    FCidade: string;
    FUF: string;
    FCEP: string;
    FTelefone: string;
    FEmail: string;
  public
    property CNPJ: string read FCNPJ write FCNPJ;
    property RazaoSocial: string read FRazaoSocial write FRazaoSocial;
    property NomeFantasia: string read FNomeFantasia write FNomeFantasia;
    property InscricaoEstadual: string read FInscricaoEstadual
      write FInscricaoEstadual;
    property Endereco: string read FEndereco write FEndereco;
    property Numero: string read FNumero write FNumero;
    property Bairro: string read FBairro write FBairro;
    property Cidade: string read FCidade write FCidade;
    property UF: string read FUF write FUF;
    property CEP: string read FCEP write FCEP;
    property Telefone: string read FTelefone write FTelefone;
    property Email: string read FEmail write FEmail;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TEmitenteDTO;
    procedure Clear;
  end;

  // Classe para dados do destinatário
  TDestinatarioDTO = class
  private
    FCPF: string;
    FNome: string;
    FEmail: string;
  public
    property CPF: string read FCPF write FCPF;
    property Nome: string read FNome write FNome;
    property Email: string read FEmail write FEmail;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TDestinatarioDTO;
    procedure Clear;
  end;

  // Classe para itens da NFCe
  TItemDTO = class
  private
    FCodigo: string;
    FDescricao: string;
    FNCM: string;
    FCFOP: string;
    FUnidade: string;
    FQuantidade: integer;
    FValorUnitario: extended;
    FAliquotaICMS: integer;
  public
    property Codigo: string read FCodigo write FCodigo;
    property Descricao: string read FDescricao write FDescricao;
    property NCM: string read FNCM write FNCM;
    property CFOP: string read FCFOP write FCFOP;
    property Unidade: string read FUnidade write FUnidade;
    property Quantidade: integer read FQuantidade write FQuantidade;
    property ValorUnitario: extended read FValorUnitario write FValorUnitario;
    property AliquotaICMS: integer read FAliquotaICMS write FAliquotaICMS;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TItemDTO;
    procedure Clear;

    // Métodos auxiliares para conversão de tipos
    function GetQuantidadeAsDouble: Double;
    function GetValorUnitarioAsDouble: Double;
    function GetAliquotaICMSAsDouble: Double;
    function GetValorTotal: Double;
  end;

  // Classe para dados do cartão (TEF)
  TCardDTO = class
  private
    FtpIntegra: string; // Tipo de integração (1=Integrado, 2=Não integrado)
    FCNPJ: string;      // CNPJ da credenciadora
    FtBand: string;     // Bandeira do cartão (01=Visa, 02=Master, etc.)
    FcAut: string;      // Código de autorização/NSU
  public
    property tpIntegra: string read FtpIntegra write FtpIntegra;
    property CNPJ: string read FCNPJ write FCNPJ;
    property tBand: string read FtBand write FtBand;
    property cAut: string read FcAut write FcAut;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TCardDTO;
    procedure Clear;
  end;

  // Classe para detalhamento de pagamento
  TDetPagDTO = class
  private
    FtPag: string;      // Tipo de pagamento (01=Dinheiro, 03=Crédito, 04=Débito, etc.)
    FvPag: string;      // Valor do pagamento (string para manter formato)
    FCard: TCardDTO;    // Dados do cartão (quando aplicável)
  public
    constructor Create;
    destructor Destroy; override;

    property tPag: string read FtPag write FtPag;
    property vPag: string read FvPag write FvPag;
    property Card: TCardDTO read FCard write FCard;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TDetPagDTO;
    procedure Clear;
  end;

  // Classe para grupo de pagamentos
  TPagamentoDTO = class
  private
    FDetPag: TObjectList<TDetPagDTO>;
    FvTroco: string;    // Valor do troco (string para manter formato)
  public
    constructor Create;
    destructor Destroy; override;

    property DetPag: TObjectList<TDetPagDTO> read FDetPag;
    property vTroco: string read FvTroco write FvTroco;

    function ToJSON: TJSONObject;
    class function FromJSON(JSON: TJSONObject): TPagamentoDTO;
    procedure Clear;
  end;

  // Classe principal da NFCe
  TNFCeDTO = class
  private
    FNumero: Integer;
    FEmitente: TEmitenteDTO;
    FDestinatario: TDestinatarioDTO;
    FItens: TObjectList<TItemDTO>;
    FPagamento: TPagamentoDTO;
  public
    constructor Create;
    destructor Destroy; override;

    property Numero: Integer read FNumero write FNumero;
    property Emitente: TEmitenteDTO read FEmitente write FEmitente;
    property Destinatario: TDestinatarioDTO read FDestinatario
      write FDestinatario;
    property Itens: TObjectList<TItemDTO> read FItens;
    property Pagamento: TPagamentoDTO read FPagamento write FPagamento;

    function ToJSON: TJSONObject;
    function ToJSONString: string;
    function Danfe: String;
    class function FromJSON(JSON: TJSONObject): TNFCeDTO;
    class function FromJSONString(const JSONString: string): TNFCeDTO;
    procedure Clear;

    // Métodos auxiliares
    function GetValorTotal: Double;
    function GetQuantidadeItens: Integer;
    function IsValid: Boolean;
    function GetValidationErrors: TStringList;
  end;

implementation

uses
  System.StrUtils;

{ TEmitenteDTO }

function TEmitenteDTO.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('cnpj', FCNPJ);
  Result.AddPair('razaoSocial', FRazaoSocial);
  Result.AddPair('nomeFantasia', FNomeFantasia);
  Result.AddPair('inscricaoEstadual', FInscricaoEstadual);
  Result.AddPair('endereco', FEndereco);
  Result.AddPair('numero', FNumero);
  Result.AddPair('bairro', FBairro);
  Result.AddPair('cidade', FCidade);
  Result.AddPair('uf', FUF);
  Result.AddPair('cep', FCEP);
  Result.AddPair('telefone', FTelefone);
  Result.AddPair('email', FEmail);
end;

class function TEmitenteDTO.FromJSON(JSON: TJSONObject): TEmitenteDTO;
begin
  Result := TEmitenteDTO.Create;

  if Assigned(JSON.GetValue('cnpj')) then
    Result.FCNPJ := JSON.GetValue('cnpj').Value;
  if Assigned(JSON.GetValue('razaoSocial')) then
    Result.FRazaoSocial := JSON.GetValue('razaoSocial').Value;
  if Assigned(JSON.GetValue('nomeFantasia')) then
    Result.FNomeFantasia := JSON.GetValue('nomeFantasia').Value;
  if Assigned(JSON.GetValue('inscricaoEstadual')) then
    Result.FInscricaoEstadual := JSON.GetValue('inscricaoEstadual').Value;
  if Assigned(JSON.GetValue('endereco')) then
    Result.FEndereco := JSON.GetValue('endereco').Value;
  if Assigned(JSON.GetValue('numero')) then
    Result.FNumero := JSON.GetValue('numero').Value;
  if Assigned(JSON.GetValue('bairro')) then
    Result.FBairro := JSON.GetValue('bairro').Value;
  if Assigned(JSON.GetValue('cidade')) then
    Result.FCidade := JSON.GetValue('cidade').Value;
  if Assigned(JSON.GetValue('uf')) then
    Result.FUF := JSON.GetValue('uf').Value;
  if Assigned(JSON.GetValue('cep')) then
    Result.FCEP := JSON.GetValue('cep').Value;
  if Assigned(JSON.GetValue('telefone')) then
    Result.FTelefone := JSON.GetValue('telefone').Value;
  if Assigned(JSON.GetValue('email')) then
    Result.FEmail := JSON.GetValue('email').Value;
end;

procedure TEmitenteDTO.Clear;
begin
  FCNPJ := '';
  FRazaoSocial := '';
  FNomeFantasia := '';
  FInscricaoEstadual := '';
  FEndereco := '';
  FNumero := '';
  FBairro := '';
  FCidade := '';
  FUF := '';
  FCEP := '';
  FTelefone := '';
  FEmail := '';
end;

{ TDestinatarioDTO }

function TDestinatarioDTO.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('cpf', FCPF);
  Result.AddPair('nome', FNome);
  Result.AddPair('email', FEmail);
end;

class function TDestinatarioDTO.FromJSON(JSON: TJSONObject): TDestinatarioDTO;
begin
  Result := TDestinatarioDTO.Create;

  if Assigned(JSON.GetValue('cpf')) then
    Result.FCPF := JSON.GetValue('cpf').Value;
  if Assigned(JSON.GetValue('nome')) then
    Result.FNome := JSON.GetValue('nome').Value;
  if Assigned(JSON.GetValue('email')) then
    Result.FEmail := JSON.GetValue('email').Value;
end;

procedure TDestinatarioDTO.Clear;
begin
  FCPF := '';
  FNome := '';
  FEmail := '';
end;

{ TItemDTO }

function TItemDTO.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('codigo', FCodigo);
  Result.AddPair('descricao', FDescricao);
  Result.AddPair('ncm', FNCM);
  Result.AddPair('cfop', FCFOP);
  Result.AddPair('unidade', FUnidade);
  Result.AddPair('quantidade', FQuantidade);
  Result.AddPair('valorUnitario', FValorUnitario);
  Result.AddPair('aliquotaICMS', FAliquotaICMS);
end;

class function TItemDTO.FromJSON(JSON: TJSONObject): TItemDTO;
begin
  Result := TItemDTO.Create;

  if Assigned(JSON.GetValue('codigo')) then
    Result.FCodigo := JSON.GetValue('codigo').Value;
  if Assigned(JSON.GetValue('descricao')) then
    Result.FDescricao := JSON.GetValue('descricao').Value;
  if Assigned(JSON.GetValue('ncm')) then
    Result.FNCM := JSON.GetValue('ncm').Value;
  if Assigned(JSON.GetValue('cfop')) then
    Result.FCFOP := JSON.GetValue('cfop').Value;
  if Assigned(JSON.GetValue('unidade')) then
    Result.FUnidade := JSON.GetValue('unidade').Value;
  if Assigned(JSON.GetValue('quantidade')) then
    Result.FQuantidade := StrToIntDef(JSON.GetValue('quantidade').Value,0);
  if Assigned(JSON.GetValue('valorUnitario')) then
    Result.FValorUnitario := StrToFloatDef(JSON.GetValue('valorUnitario').Value,0);
  if Assigned(JSON.GetValue('aliquotaICMS')) then
    Result.FAliquotaICMS := StrToIntDef(JSON.GetValue('aliquotaICMS').Value,0);
end;

procedure TItemDTO.Clear;
begin
  FCodigo := '';
  FDescricao := '';
  FNCM := '';
  FCFOP := '';
  FUnidade := '';
  FQuantidade := 0;
  FValorUnitario := 0;
  FAliquotaICMS := 0;
end;

function TItemDTO.GetQuantidadeAsDouble: Double;
var
  QuantidadeStr: string;
begin
  QuantidadeStr := StringReplace(FQuantidade.ToString, '.',
    FormatSettings.DecimalSeparator, []);
  QuantidadeStr := StringReplace(QuantidadeStr, ',',
    FormatSettings.DecimalSeparator, []);
  Result := StrToFloatDef(QuantidadeStr, 0);
end;

function TItemDTO.GetValorUnitarioAsDouble: Double;
var
  ValorStr: string;
begin
  ValorStr := StringReplace(FValorUnitario.ToString, '.',
    FormatSettings.DecimalSeparator, []);
  ValorStr := StringReplace(ValorStr, ',', FormatSettings.DecimalSeparator, []);
  Result := StrToFloatDef(ValorStr, 0);
end;

function TItemDTO.GetAliquotaICMSAsDouble: Double;
var
  AliquotaStr: string;
begin
  AliquotaStr := StringReplace(FAliquotaICMS.ToString, '.',
    FormatSettings.DecimalSeparator, []);
  AliquotaStr := StringReplace(AliquotaStr, ',',
    FormatSettings.DecimalSeparator, []);
  Result := StrToFloatDef(AliquotaStr, 0);
end;

function TItemDTO.GetValorTotal: Double;
begin
  Result := GetQuantidadeAsDouble * GetValorUnitarioAsDouble;
end;

{ TCardDTO }

function TCardDTO.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  if tpIntegra <> '' then Result.AddPair('tpIntegra', FtpIntegra);
  if CNPJ <> '' then Result.AddPair('CNPJ', FCNPJ);
  if tBand <> '' then Result.AddPair('tBand', FtBand);
  if cAut <> '' then Result.AddPair('cAut', FcAut);
end;

class function TCardDTO.FromJSON(JSON: TJSONObject): TCardDTO;
begin
  Result := TCardDTO.Create;
  if Assigned(JSON.GetValue('tpIntegra')) then
    Result.FtpIntegra := JSON.GetValue('tpIntegra').Value;
  if Assigned(JSON.GetValue('CNPJ')) then
    Result.FCNPJ := JSON.GetValue('CNPJ').Value;
  if Assigned(JSON.GetValue('tBand')) then
    Result.FtBand := JSON.GetValue('tBand').Value;
  if Assigned(JSON.GetValue('cAut')) then
    Result.FcAut := JSON.GetValue('cAut').Value;
end;

procedure TCardDTO.Clear;
begin
  FtpIntegra := '';
  FCNPJ := '';
  FtBand := '';
  FcAut := '';
end;

{ TDetPagDTO }

constructor TDetPagDTO.Create;
begin
  inherited;
  FCard := TCardDTO.Create;
  FtPag := '';
  FvPag := '';
end;

destructor TDetPagDTO.Destroy;
begin
  if Assigned(FCard) then
    FCard.Free;
  inherited;
end;

function TDetPagDTO.ToJSON: TJSONObject;
begin
  Result := TJSONObject.Create;
  if tPag <> '' then Result.AddPair('tPag', FtPag);
  if vPag <> '' then Result.AddPair('vPag', FvPag);
  if Assigned(FCard) then
    Result.AddPair('card', FCard.ToJSON);
end;

class function TDetPagDTO.FromJSON(JSON: TJSONObject): TDetPagDTO;
begin
  Result := TDetPagDTO.Create;
  if Assigned(JSON.GetValue('tPag')) then
    Result.FtPag := JSON.GetValue('tPag').Value;
  if Assigned(JSON.GetValue('vPag')) then
    Result.FvPag := JSON.GetValue('vPag').Value;
  if Assigned(JSON.GetValue('card')) then
    Result.FCard := TCardDTO.FromJSON(JSON.GetValue('card') as TJSONObject);
end;

procedure TDetPagDTO.Clear;
begin
  FtPag := '';
  FvPag := '';
  if Assigned(FCard) then FCard.Clear;
end;

{ TPagamentoDTO }

constructor TPagamentoDTO.Create;
begin
  inherited;
  FDetPag := TObjectList<TDetPagDTO>.Create(True);
  FvTroco := '';
end;

destructor TPagamentoDTO.Destroy;
begin
  FDetPag.Free;
  inherited;
end;

function TPagamentoDTO.ToJSON: TJSONObject;
var
  DetArray: TJSONArray;
  Det: TDetPagDTO;
begin
  Result := TJSONObject.Create;
  if vTroco <> '' then Result.AddPair('vTroco', FvTroco);
  DetArray := TJSONArray.Create;
  for Det in FDetPag do
    DetArray.AddElement(Det.ToJSON);
  Result.AddPair('detPag', DetArray);
end;

class function TPagamentoDTO.FromJSON(JSON: TJSONObject): TPagamentoDTO;
var
  DetPagArray: TJSONArray;
  DetPagJSON: TJSONObject;
  Det: TDetPagDTO;
  I: Integer;
begin
  Result := TPagamentoDTO.Create;
  if Assigned(JSON.GetValue('vTroco')) then
    Result.FvTroco := JSON.GetValue('vTroco').Value;
  if Assigned(JSON.GetValue('detPag')) then
  begin
    DetPagArray := JSON.GetValue('detPag') as TJSONArray;
    for I := 0 to DetPagArray.Count - 1 do
    begin
      DetPagJSON := DetPagArray.Items[I] as TJSONObject;
      Det := TDetPagDTO.FromJSON(DetPagJSON);
      Result.FDetPag.Add(Det);
    end;
  end;
end;

procedure TPagamentoDTO.Clear;
begin
  FvTroco := '';
  FDetPag.Clear;
end;

{ TNFCeDTO }

constructor TNFCeDTO.Create;
begin
  inherited;
  FEmitente := TEmitenteDTO.Create;
  FDestinatario := TDestinatarioDTO.Create;
  FItens := TObjectList<TItemDTO>.Create(True);
  FPagamento := TPagamentoDTO.Create;
  FNumero := 0;
end;

function TNFCeDTO.Danfe: string;
var
  i: Integer;
  lResult: TStringList;
begin
//  lResult := TStringList.Create;
//  lResult.LineBreak := '\n';
//  lResult.Add(Emitente.CNPJ);
//  lResult.Add(Emitente.FRazaoSocial);
//  lResult.Add(Emitente.Endereco);
//  lResult.Add(Emitente.Bairro + '' + Emitente.Cidade + ' ' + Emitente.UF);
//  lResult.Add('Documento Auxiliar da Nota Fiscal de Consumidor');
//  lResult.Add('EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL');
//  lResult.Add('');
//  lResult.Add('# Codigo Descricao Qtde   Un Valor unit. Valor tot');
//  for i := 0 to FItens.Count - 1 do
//    lResult.Add(formatfloat('00', (FItens.Count + 1)) + ' ' +
//      FItens[i].Codigo.PadLeft(6) + '  ' + FItens[i].FDescricao.PadRight(10) +
//      ' ' + FItens[i].Quantidade.PadLeft(4) + ' ' + FItens[i].Unidade.PadLeft(2)
//      + ' ' + FItens[i].ValorUnitario.PadLeft(10) + ' ' + formatfloat('##0,.00',
//      FItens[i].GetValorTotal).PadLeft(10));
//  lResult.Add('NFC-e n. 000000001 Serie 001 11/09/2025 15:30:38');
//  lResult.Add('EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL');
//
//  Result := lResult.Text;
end;

destructor TNFCeDTO.Destroy;
begin
  FEmitente.Free;
  FDestinatario.Free;
  FItens.Free;
  FPagamento.Free;
  inherited;
end;

function TNFCeDTO.ToJSON: TJSONObject;
var
  ItensArray: TJSONArray;
  Item: TItemDTO;
begin
  Result := TJSONObject.Create;

  Result.AddPair('numero', TJSONNumber.Create(FNumero));
  Result.AddPair('emitente', FEmitente.ToJSON);
  Result.AddPair('destinatario', FDestinatario.ToJSON);

  ItensArray := TJSONArray.Create;
  for Item in FItens do
    ItensArray.AddElement(Item.ToJSON);
  Result.AddPair('itens', ItensArray);

  // Pagamentos
  if Assigned(FPagamento) then
    Result.AddPair('pag', FPagamento.ToJSON);
end;

function TNFCeDTO.ToJSONString: string;
var
  JSONObj: TJSONObject;
begin
  JSONObj := ToJSON;
  try
    Result := JSONObj.ToJSON;
  finally
    JSONObj.Free;
  end;
end;

class function TNFCeDTO.FromJSON(JSON: TJSONObject): TNFCeDTO;
var
  ItensArray: TJSONArray;
  ItemJSON: TJSONObject;
  Item: TItemDTO;
  i: Integer;
begin
  Result := TNFCeDTO.Create;

  try
    // Número da NFCe
    if Assigned(JSON.GetValue('numero')) then
      Result.FNumero := StrToIntDef(JSON.GetValue('numero').Value, 0);

    // Emitente
    if Assigned(JSON.GetValue('emitente')) then
    begin
      Result.FEmitente.Free;
      Result.FEmitente := TEmitenteDTO.FromJSON(JSON.GetValue('emitente')
        as TJSONObject);
    end;

    // Destinatário
    if Assigned(JSON.GetValue('destinatario')) then
    begin
      Result.FDestinatario.Free;
      Result.FDestinatario := TDestinatarioDTO.FromJSON
        (JSON.GetValue('destinatario') as TJSONObject);
    end;

    // Itens
    if Assigned(JSON.GetValue('itens')) then
    begin
      ItensArray := JSON.GetValue('itens') as TJSONArray;
      Result.FItens.Clear;

      for i := 0 to ItensArray.Count - 1 do
      begin
        ItemJSON := ItensArray.Items[i] as TJSONObject;
        Item := TItemDTO.FromJSON(ItemJSON);
        Result.FItens.Add(Item);
      end;
    end;

    // Pagamentos
    if Assigned(JSON.GetValue('pag')) then
    begin
      Result.FPagamento.Free;
      Result.FPagamento := TPagamentoDTO.FromJSON(JSON.GetValue('pag') as TJSONObject);
    end;

  except
    Result.Free;
    raise;
  end;
end;

class function TNFCeDTO.FromJSONString(const JSONString: string): TNFCeDTO;
var
  JSONObj: TJSONObject;
begin
  JSONObj := TJSONObject.ParseJSONValue(JSONString) as TJSONObject;
  if not Assigned(JSONObj) then
    raise Exception.Create('JSON inválido');

  try
    Result := FromJSON(JSONObj);
  finally
    JSONObj.Free;
  end;
end;

procedure TNFCeDTO.Clear;
begin
  FNumero := 0;
  FEmitente.Clear;
  FDestinatario.Clear;
  FItens.Clear;
  if Assigned(FPagamento) then FPagamento.Clear;
end;

function TNFCeDTO.GetValorTotal: Double;
var
  Item: TItemDTO;
begin
  Result := 0;
  for Item in FItens do
    Result := Result + Item.GetValorTotal;
end;

function TNFCeDTO.GetQuantidadeItens: Integer;
begin
  Result := FItens.Count;
end;

function TNFCeDTO.IsValid: Boolean;
var
  Errors: TStringList;
begin
  Errors := GetValidationErrors;
  try
    Result := Errors.Count = 0;
  finally
    Errors.Free;
  end;
end;

function TNFCeDTO.GetValidationErrors: TStringList;
var
  Item: TItemDTO;
begin
  Result := TStringList.Create;

  // Validações básicas
  if FNumero <= 0 then
    Result.Add('Número da NFCe deve ser maior que zero');

  if Trim(FEmitente.CNPJ) = '' then
    Result.Add('CNPJ do emitente é obrigatório');

  if Trim(FEmitente.RazaoSocial) = '' then
    Result.Add('Razão social do emitente é obrigatória');

  if FItens.Count = 0 then
    Result.Add('Deve haver pelo menos um item na NFCe');

  // Validações dos itens
  for Item in FItens do
  begin
    if Trim(Item.Codigo) = '' then
      Result.Add('Código do item é obrigatório');

    if Trim(Item.Descricao) = '' then
      Result.Add('Descrição do item é obrigatória');

    if Item.GetQuantidadeAsDouble <= 0 then
      Result.Add('Quantidade do item deve ser maior que zero');

    if Item.GetValorUnitarioAsDouble <= 0 then
      Result.Add('Valor unitário do item deve ser maior que zero');
  end;
end;

end.
