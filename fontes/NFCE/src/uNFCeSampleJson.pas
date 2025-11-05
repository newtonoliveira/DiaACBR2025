unit uNFCeSampleJson;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Generics.Collections;

// Unit de exemplo que espelha o formato de exemplo_nfce.json,
// popula uma instância com dados e gera uma string JSON pronta para envio.

type
  TEmitenteJSON = class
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
  end;

  TDestinatarioJSON = class
  public
    CPF: string;
    Nome: string;
    Email: string;
  end;

  TImpostoICMS = class
  public
    Orig: string;
    CST: string;
    pICMS: string; // percentual como string (ex.: "18.00")
  end;

  TImpostoPIS = class
  public
    pPIS: string;
  end;

  TImpostoCOFINS = class
  public
    pCOFINS: string;
  end;

  TImpostoJSON = class
  public
    ICMS: TImpostoICMS;
    PIS: TImpostoPIS;
    COFINS: TImpostoCOFINS;
    constructor Create;
    destructor Destroy; override;
  end;

  TItemJSON = class
  public
    Codigo: string;
    Descricao: string;
    NCM: string;
    CFOP: string;
    Unidade: string;
    Quantidade: Double;
    ValorUnitario: Double;
    AliquotaICMS: Double;
    Imposto: TImpostoJSON;
    constructor Create;
    destructor Destroy; override;
  end;

  TTotaisJSON = class
  public
    vProd: string;
    vDesc: string;
    vFrete: string;
    vOutro: string;
    vBC: string;
    vICMS: string;
    vNF: string;
  end;

  TCardJSON = class
  public
    tpIntegra: string; // "1" integrado ao TEF
    CNPJ: string;      // CNPJ da credenciadora
    tBand: string;     // 01 Visa, 02 Master, etc.
    cAut: string;      // código de autorização/NSU
  end;

  TDetPagJSON = class
  public
    tPag: string;    // tipo de pagamento (ex.: "03")
    vPag: string;    // valor
    Card: TCardJSON; // opcional (presente para cartão)
    constructor Create;
    destructor Destroy; override;
  end;

  TPagJSON = class
  public
    DetPag: TObjectList<TDetPagJSON>;
    vTroco: string;
    constructor Create;
    destructor Destroy; override;
  end;

  TNFCeExemplo = class
  public
    Numero: Integer;
    Emitente: TEmitenteJSON;
    Destinatario: TDestinatarioJSON;
    Itens: TObjectList<TItemJSON>;
    Totais: TTotaisJSON;
    Pag: TPagJSON;
    constructor Create;
    destructor Destroy; override;

    function ToJSONObject: TJSONObject;
    function AsJSON: string;

    procedure RecalcularTotais;
    procedure ItensNotify(Sender: TObject; const Item: TItemJSON; Action: TCollectionNotification);
    class function BuildSample: TNFCeExemplo; static;
  end;

implementation

{ TImpostoJSON }

constructor TImpostoJSON.Create;
begin
  inherited;
  ICMS := TImpostoICMS.Create;
  PIS := TImpostoPIS.Create;
  COFINS := TImpostoCOFINS.Create;
end;

destructor TImpostoJSON.Destroy;
begin
  ICMS.Free;
  PIS.Free;
  COFINS.Free;
  inherited;
end;

{ TItemJSON }

constructor TItemJSON.Create;
begin
  inherited;
  Imposto := TImpostoJSON.Create;
end;

destructor TItemJSON.Destroy;
begin
  Imposto.Free;
  inherited;
end;

{ TDetPagJSON }

constructor TDetPagJSON.Create;
begin
  inherited;
  Card := nil;
end;

destructor TDetPagJSON.Destroy;
begin
  Card.Free;
  inherited;
end;

{ TPagJSON }

constructor TPagJSON.Create;
begin
  inherited;
  DetPag := TObjectList<TDetPagJSON>.Create(True);
end;

destructor TPagJSON.Destroy;
begin
  DetPag.Free;
  inherited;
end;

{ TNFCeExemplo }

constructor TNFCeExemplo.Create;
begin
  inherited;
  Emitente := TEmitenteJSON.Create;
  Destinatario := TDestinatarioJSON.Create;
  Itens := TObjectList<TItemJSON>.Create(True);
  Itens.OnNotify := ItensNotify;
  Totais := TTotaisJSON.Create;
  Pag := TPagJSON.Create;
end;

destructor TNFCeExemplo.Destroy;
begin
  Emitente.Free;
  Destinatario.Free;
  Itens.Free;
  Totais.Free;
  Pag.Free;
  inherited;
end;

procedure TNFCeExemplo.RecalcularTotais;
var
  sumProd, sumDesc, sumFrete, sumOutro, sumICMS, baseICMS, itemTotal, pICMS: Double;
  item: TItemJSON;
begin
  sumProd := 0;
  sumDesc := StrToFloatDef(Totais.vDesc, 0);
  sumFrete := StrToFloatDef(Totais.vFrete, 0);
  sumOutro := StrToFloatDef(Totais.vOutro, 0);
  sumICMS := 0;

  for item in Itens do
  begin
    itemTotal := item.Quantidade * item.ValorUnitario;
    sumProd := sumProd + itemTotal;
    pICMS := StrToFloatDef(item.Imposto.ICMS.pICMS, item.AliquotaICMS);
    sumICMS := sumICMS + (itemTotal * pICMS / 100);
  end;

  baseICMS := sumProd; // simplificação

  Totais.vProd := FormatFloat('0.00', sumProd);
  Totais.vBC := FormatFloat('0.00', baseICMS);
  Totais.vICMS := FormatFloat('0.00', sumICMS);
  Totais.vDesc := FormatFloat('0.00', sumDesc);
  Totais.vFrete := FormatFloat('0.00', sumFrete);
  Totais.vOutro := FormatFloat('0.00', sumOutro);
  Totais.vNF := FormatFloat('0.00', sumProd - sumDesc + sumFrete + sumOutro);
end;

procedure TNFCeExemplo.ItensNotify(Sender: TObject; const Item: TItemJSON; Action: TCollectionNotification);
begin
  if (Action = TCollectionNotification.cnAdded) or (Action = TCollectionNotification.cnRemoved) then
    RecalcularTotais;
end;

function TNFCeExemplo.ToJSONObject: TJSONObject;
var
  Root: TJSONObject;
  ArrItens: TJSONArray;
  It: TItemJSON;
  ObjItem: TJSONObject;
  ObjImposto, ObjICMS, ObjPIS, ObjCOFINS: TJSONObject;
  ObjEmit, ObjDest, ObjTot, ObjPag, ObjDetPag, ObjCard: TJSONObject;
begin
  RecalcularTotais;
  Root := TJSONObject.Create;
  Root.AddPair('numero', TJSONNumber.Create(Numero));

  // Emitente
  EmitenteObj := TJSONObject.Create;
  EmitenteObj.AddPair('cnpj', Emitente.CNPJ);
  EmitenteObj.AddPair('razaoSocial', Emitente.RazaoSocial);
  EmitenteObj.AddPair('nomeFantasia', Emitente.NomeFantasia);
  EmitenteObj.AddPair('inscricaoEstadual', Emitente.InscricaoEstadual);
  EmitenteObj.AddPair('endereco', Emitente.Endereco);
  EmitenteObj.AddPair('numero', Emitente.Numero);
  EmitenteObj.AddPair('bairro', Emitente.Bairro);
  EmitenteObj.AddPair('cidade', Emitente.Cidade);
  EmitenteObj.AddPair('uf', Emitente.UF);
  EmitenteObj.AddPair('cep', Emitente.CEP);
  EmitenteObj.AddPair('telefone', Emitente.Telefone);
  EmitenteObj.AddPair('email', Emitente.Email);
  Root.AddPair('emitente', EmitenteObj);

  // Destinatario
  DestObj := TJSONObject.Create;
  DestObj.AddPair('cpf', Destinatario.CPF);
  DestObj.AddPair('nome', Destinatario.Nome);
  DestObj.AddPair('email', Destinatario.Email);
  Root.AddPair('destinatario', DestObj);

  // Itens
  ItensArray := TJSONArray.Create;
  for Item in Itens do
  begin
    ItemObj := TJSONObject.Create;
    ItemObj.AddPair('codigo', Item.Codigo);
    ItemObj.AddPair('descricao', Item.Descricao);
    ItemObj.AddPair('ncm', Item.NCM);
    ItemObj.AddPair('cfop', Item.CFOP);
    ItemObj.AddPair('unidade', Item.Unidade);
    ItemObj.AddPair('quantidade', FormatFloat('0.##', Item.Quantidade));
    ItemObj.AddPair('valorUnitario', FormatFloat('0.00', Item.ValorUnitario));
    ItemObj.AddPair('aliquotaICMS', FormatFloat('0.##', Item.AliquotaICMS));

    // imposto
    ImpostoObj := TJSONObject.Create;
    ICMSObj := TJSONObject.Create;
    ICMSObj.AddPair('orig', Item.Imposto.ICMS.Orig);
    ICMSObj.AddPair('cst', Item.Imposto.ICMS.CST);
    ICMSObj.AddPair('pICMS', Item.Imposto.ICMS.pICMS);
    ImpostoObj.AddPair('icms', ICMSObj);

    PISObj := TJSONObject.Create;
    PISObj.AddPair('pPIS', Item.Imposto.PIS.pPIS);
    ImpostoObj.AddPair('pis', PISObj);

    COFINSObj := TJSONObject.Create;
    COFINSObj.AddPair('pCOFINS', Item.Imposto.COFINS.pCOFINS);
    ImpostoObj.AddPair('cofins', COFINSObj);

    ItemObj.AddPair('imposto', ImpostoObj);

    ItensArray.Add(ItemObj);
  end;
  Root.AddPair('itens', ItensArray);

  // Totais
  TotaisObj := TJSONObject.Create;
  TotaisObj.AddPair('vProd', Totais.vProd);
  TotaisObj.AddPair('vDesc', Totais.vDesc);
  TotaisObj.AddPair('vFrete', Totais.vFrete);
  TotaisObj.AddPair('vOutro', Totais.vOutro);
  TotaisObj.AddPair('vBC', Totais.vBC);
  TotaisObj.AddPair('vICMS', Totais.vICMS);
  TotaisObj.AddPair('vNF', Totais.vNF);
  Root.AddPair('totais', TotaisObj);

  // Pagamentos
  PagObj := TJSONObject.Create;
  PagObj.AddPair('vTroco', Pag.vTroco);

  var DetArray := TJSONArray.Create;
  for Det in Pag.DetPag do
  begin
    DetObj := TJSONObject.Create;
    DetObj.AddPair('tPag', Det.tPag);
    DetObj.AddPair('vPag', Det.vPag);
    if Assigned(Det.Card) then
    begin
      CardObj := TJSONObject.Create;
      CardObj.AddPair('tpIntegra', Det.Card.tpIntegra);
      CardObj.AddPair('CNPJ', Det.Card.CNPJ);
      CardObj.AddPair('tBand', Det.Card.tBand);
      CardObj.AddPair('cAut', Det.Card.cAut);
      DetObj.AddPair('card', CardObj);
    end;
    DetArray.Add(DetObj);
  end;
  PagObj.AddPair('detPag', DetArray);
  Root.AddPair('pag', PagObj);

  Result := Root;
end;

function TNFCeExemplo.AsJSON: string;
var
  Obj: TJSONObject;
begin
  Obj := ToJSONObject;
  try
    // Retorna o JSON formatado (pretty)
    {$IF DECLARED(TJSON.Format)}
    Result := TJSON.Format(Obj);
    {$ELSE}
    Result := Obj.ToString;
    {$IFEND}
  finally
    Obj.Free;
  end;
end;

class function TNFCeExemplo.BuildSample: TNFCeExemplo;
begin
  Result := TNFCeExemplo.Create;
  Result.Numero := 1;
  Result.Serie := 1;
  Result.DataHora := Now;
  Result.NaturezaOperacao := 'Venda ao consumidor';
  Result.Finalidade := '1'; // normal
  Result.TpEmis := '1'; // emissão normal
  Result.IdToken := '000001';
  Result.CSC := 'AAABBBCCCDDDEEEFFF000111222333444555666777';

  // Emitente
  Result.Emitente.CNPJ := '12345678000199';
  Result.Emitente.IE := '1234567890';
  Result.Emitente.XNome := 'Empresa Exemplo Ltda';
  Result.Emitente.XFant := 'Exemplo';
  Result.Emitente.CRT := 3;
  Result.Emitente.Endereco.Logradouro := 'Rua Exemplo';
  Result.Emitente.Endereco.Numero := '100';
  Result.Emitente.Endereco.Bairro := 'Centro';
  Result.Emitente.Endereco.Municipio := 'Porto Alegre';
  Result.Emitente.Endereco.CUF := 43;
  Result.Emitente.Endereco.CMun := 4314902;
  Result.Emitente.Endereco.CEP := '90000000';

  // Destinatário
  Result.Destinatario.CPF := '12345678909';
  Result.Destinatario.XNome := 'Cliente Exemplo';
  Result.Destinatario.Email := 'cliente@exemplo.com';

  // Itens
  var I1 := TItemJSON.Create('001', 'Coca Cola Lata 350ml', '22021000', '5102', 'UN', 2, 6.50, 12);
  I1.Imposto.ICMS.CST := '00';
  I1.Imposto.ICMS.orig := 0;
  I1.Imposto.ICMS.pICMS := '12.00';
  I1.Imposto.PIS.CST := '01';
  I1.Imposto.PIS.pPIS := '1.65';
  I1.Imposto.COFINS.CST := '01';
  I1.Imposto.COFINS.pCOFINS := '7.60';
  Result.Itens.Add(I1);

  var I2 := TItemJSON.Create('002', 'Chocolate Barra 100g', '18069000', '5102', 'UN', 1, 5.00, 12);
  I2.Imposto.ICMS.CST := '00';
  I2.Imposto.ICMS.orig := 0;
  I2.Imposto.ICMS.pICMS := '12.00';
  I2.Imposto.PIS.CST := '01';
  I2.Imposto.PIS.pPIS := '1.65';
  I2.Imposto.COFINS.CST := '01';
  I2.Imposto.COFINS.pCOFINS := '7.60';
  Result.Itens.Add(I2);

  var I3 := TItemJSON.Create('003', 'Guaraná Lata 350ml', '22021000', '5102', 'UN', 1, 7.00, 12);
  I3.Imposto.ICMS.CST := '00';
  I3.Imposto.ICMS.orig := 0;
  I3.Imposto.ICMS.pICMS := '12.00';
  I3.Imposto.PIS.CST := '01';
  I3.Imposto.PIS.pPIS := '1.65';
  I3.Imposto.COFINS.CST := '01';
  I3.Imposto.COFINS.pCOFINS := '7.60';
  Result.Itens.Add(I3);

  // Totais - calculados automaticamente a partir dos itens
  Result.Totais.vDesc := '0.00';
  Result.Totais.vFrete := '0.00';
  Result.Totais.vOutro := '0.00';
  Result.RecalcularTotais;

  // Pagamento (exemplo cartão crédito com TEF)
  Result.Pag.Versao := 1;
  var DP := TDetPagJSON.Create;
  DP.tPag := '03';
  DP.vPag := Result.Totais.vNF;
  DP.Card.tpIntegra := 1;
  DP.Card.CNPJ := '11111111000191';
  DP.Card.tBand := '01';
  DP.Card.cAut := '123456';
  Result.Pag.DetPag := DP;
end;

end.