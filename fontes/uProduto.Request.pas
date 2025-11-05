unit uProduto.Request;
interface

uses
   System.JSON,
   System.NetEncoding,
   System.SysUtils;

type
  TProdutoRequest = class
  private
    FProduto: string;
    FChave: string;
  public
    constructor Create(const AProduto, AChave: string);
    property Produto: string read FProduto write FProduto;
    property Chave: string read FChave write FChave;
    function ToJson: string;
    class function FromJson(const AJsonValue: TJSONValue): TProdutoRequest; overload;
    class function FromJson(const AJson: string): TProdutoRequest; overload;
  end;

implementation

constructor TProdutoRequest.Create(const AProduto, AChave: string);
begin
  FProduto := AProduto;
  FChave := AChave;
end;

function TProdutoRequest.ToJson: string;
var
  J: TJSONObject;
  EncChave: string;
begin
  J := TJSONObject.Create;
  EncChave := TNetEncoding.Base64.EncodeBytesToString(TEncoding.ANSI.GetBytes(FChave));
  J.AddPair('produto', FProduto);
  J.AddPair('chave', EncChave);
  Result := J.ToJSON;
end;

class function TProdutoRequest.FromJson(const AJsonValue: TJSONValue): TProdutoRequest;
var
  Obj: TJSONObject;
  ProdutoStr, ChaveB64: string;
  DecBytes: TBytes;
  DecChave: string;
begin
  Result := nil;
  if (AJsonValue = nil) or not (AJsonValue is TJSONObject) then Exit;
  Obj := TJSONObject(AJsonValue);

  ProdutoStr := Obj.GetValue<string>('produto', '');
  ChaveB64 := Obj.GetValue<string>('chave', '');

  DecChave := '';
  if ChaveB64 <> '' then
  begin
    DecBytes := TNetEncoding.Base64.DecodeStringToBytes(ChaveB64);
    if Length(DecBytes) > 0 then
      DecChave := TEncoding.ANSI.GetString(DecBytes);
  end;

  Result := TProdutoRequest.Create(ProdutoStr, DecChave);
end;

class function TProdutoRequest.FromJson(const AJson: string): TProdutoRequest;
var
  Val: TJSONValue;
begin
  Result := nil;
  Val := TJSONObject.ParseJSONValue(AJson);
  try
    if Val <> nil then
      Result := FromJson(Val);
  finally
    Val.Free;
  end;
end;

end.
