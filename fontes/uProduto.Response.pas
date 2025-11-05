unit uProduto.Response;

interface
uses
   System.JSON,
   System.SysUtils;

type
  TProdutoResponse = class
  private
    FAchou: Boolean;
    FBarra: string;
    FRef: string;
    FDescricao: string;
    FUn: string;
    FMarca: string;
    FNcm: string;
    FCest: string;
  public
    function ToJson: string;
    class function FromJson(const AJson: TJSONValue): TProdutoResponse; overload;
    class function FromJson(const AJsonText: string): TProdutoResponse; overload;

    property Achou: Boolean read FAchou write FAchou;
    property Barra: string read FBarra write FBarra;
    property Ref: string read FRef write FRef;
    property Descricao: string read FDescricao write FDescricao;
    property Un: string read FUn write FUn;
    property Marca: string read FMarca write FMarca;
    property Ncm: string read FNcm write FNcm;
    property Cest: string read FCest write FCest;
    // ... existing code ...
  end;

implementation

function TProdutoResponse.ToJson: string;
var
  lResult:TJSONObject;
begin
  try
  lResult := TJSONObject.Create;
  lResult.AddPair('achou', TJSONBool.Create(Achou));
  lResult.AddPair('barra', Barra);
  lResult.AddPair('ref', Ref);
  lResult.AddPair('descricao', Descricao);
  lResult.AddPair('un', Un);
  lResult.AddPair('marca', Marca);
  lResult.AddPair('ncm', Ncm);
  lResult.AddPair('cest', Cest);
  finally
  result := lResult.ToJSON;
  end;
end;

class function TProdutoResponse.FromJson(const AJson: TJSONValue): TProdutoResponse;
var
  Obj: TJSONObject;
begin
  Result := TProdutoResponse.Create;
  if (AJson = nil) then Exit;

  if AJson is TJSONObject then
  begin
    Obj := TJSONObject(AJson);
    // "achou" direto ou derivado de "status = OK"
    Result.Achou := Obj.GetValue<Boolean>('achou', SameText(Obj.GetValue<string>('status', ''), 'OK'));

    // Suporta chaves alternativas
    Result.Descricao := Obj.GetValue<string>('descricao', Obj.GetValue<string>('desc', ''));
    Result.Un        := Obj.GetValue<string>('un', '');
    Result.Barra     := Obj.GetValue<string>('barra', '');
    Result.Marca     := Obj.GetValue<string>('marca', '');
    Result.Ref       := Obj.GetValue<string>('ref', '');
    Result.Ncm       := Obj.GetValue<string>('ncm', '');
    Result.Cest      := Obj.GetValue<string>('cest', '');
  end;
end;

class function TProdutoResponse.FromJson(const AJsonText: string): TProdutoResponse;
var
  Json: TJSONValue;
begin
  Result := TProdutoResponse.Create;
  if AJsonText.Trim = '' then Exit;

  Json := TJSONObject.ParseJSONValue(TEncoding.UTF8.GetBytes(AJsonText), 0);
  try
    if Json <> nil then
      Result := FromJson(Json);
  finally
    Json.Free;
  end;
end;
end.
