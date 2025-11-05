unit uProduto.Service;

interface

uses
   System.Classes,
   System.JSON,
   System.Net.HttpClient,
   System.Net.HttpClientComponent,
   System.Net.URLClient,
   System.SysUtils,
   uProduto.Request,
   uProduto.Response;

type
  TProdutoService = class
  public
    // Recebe o JSON do ProdutoRequest e retorna um TProdutoResponse
    function BuscarCadastroProduto(const AProdutoRequest: TProdutoRequest): TProdutoResponse;
  end;

implementation

const
  CEndpoint = 'http://www.mkmservicos.com.br:19016/buscaprod';

function TProdutoService.BuscarCadastroProduto(const AProdutoRequest: TProdutoRequest): TProdutoResponse;
var
  Client: TNetHTTPClient;
  Resp: IHTTPResponse;
  Body: TStringStream;
  Headers: TNetHeaders;
  RespJson: string;
begin
  Result := nil;
  Client := TNetHTTPClient.Create(nil);
  try
    Headers := [TNameValuePair.Create('Content-Type', 'application/json')];
    Body := TStringStream.Create(AProdutoRequest.ToJson, TEncoding.UTF8);
    try
      Resp := Client.Post(CEndpoint, Body, nil, Headers);
      if Resp.StatusCode = 200 then
      begin
        RespJson := Resp.ContentAsString(TEncoding.UTF8);
        Result := TProdutoResponse.FromJson(RespJson);
      end
      else
      begin
        Result := TProdutoResponse.Create;
        Result.Achou := false;
      end;
    finally
      Body.Free;
    end;
  finally
    Client.Free;
  end;
end;

end.
