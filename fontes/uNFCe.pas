unit uNFCe;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.NetEncoding,
  System.Net.HttpClient,
  System.Net.HttpClientComponent,
  System.Net.Mime,
  Rest.JSON,
  uNFCEDTO;

type
  TNFCeResponse = class
  private
    FSucesso: boolean;
    FChave: string;
    FNumero: integer;
    FXML: string;
    FPDF_posprinter: string;
  public
    property sucesso: boolean read FSucesso write FSucesso;
    property numero: integer read FNumero write FNumero;
    property chave: string read FChave write FChave;
    property xml: string read FXML write FXML;
    property pdf_posprinter: string read FPDF_posprinter write FPDF_posprinter;
  end;

  TNFCe = class
  private
    FHttpClient: TNetHTTPClient;
    FNFCEDTO: TNFCeDTO;
    FNFCEResponse: TNFCeResponse;
  public
    constructor create;

    property NFCe: TNFCeDTO read FNFCEDTO write FNFCEDTO;
    property response: TNFCeResponse read FNFCEResponse;

    function EnviarNFCe(): boolean;
  end;

implementation

{ TNFCe }

constructor TNFCe.create;
begin
  FNFCEResponse := TNFCeResponse.create;
  FNFCEDTO := TNFCeDTO.create;
  FHttpClient := TNetHTTPClient.create(nil);
  FHttpClient.ConnectionTimeout := 30000;
  FHttpClient.ResponseTimeout := 30000;

end;

function TNFCe.EnviarNFCe(): boolean;
var
  lResponse: IHTTPResponse;
  lClient: TNetHTTPClient;
  lRequestStream: TStringStream;
  lURL: string;
  LResponseContent: string;
begin
  lURL := 'http://192.168.3.69:9000/nfce/emitir';

  lRequestStream := TStringStream.create(FNFCEDTO.ToJSONString, TEncoding.UTF8);

  lClient := TNetHTTPClient.create(nil);
  lClient.ContentType := 'application/json';
  lResponse := lClient.Post(lURL, lRequestStream);
  LResponseContent := lResponse.ContentAsString(TEncoding.UTF8);

  FNFCEResponse := TJson.JsonToObject<TNFCeResponse>(LResponseContent);
  FNFCEResponse.pdf_posprinter := FNFCEDTO.Danfe;
end;

end.
