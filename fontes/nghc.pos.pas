unit nghc.pos;

interface

uses
  G720Printer,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.Dialogs,
  FMX.Edit,
  FMX.Effects,
  FMX.Forms,
  FMX.Graphics,
  FMX.Layouts,
  FMX.ListView,
  FMX.ListView.Adapters.Base,
  FMX.ListView.Appearances,
  FMX.ListView.Types,
  FMX.Objects,
  FMX.Skia,
  FMX.StdCtrls,
  FMX.Types,
  System.Classes,
  System.Skia,
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Variants,
  nghc.CliSitef,
  nghc.Log,
  nghc.funcoescomuns,
  sitef.constants,
  uProduto.Service,
  uProduto.Request,
  uProduto.Response,
  uVenda.Service,
  uItens.item,
  uItens.Service,
  uNFCe,
  uNFCeDTO,
  ACBrBase,
  ACBrPosPrinter,
  ACBrNFe,
  ACBrNFeDANFeESCPOS,
  System.IOUtils,
  gertec.gpos720Interface;

type
  TfrmPrincipal = class(TForm)
    lytMain: TLayout;
    lytCabecalho: TLayout;
    rctCabecalho: TRectangle;
    imgLogo: TImage;
    spbMenu: TSpeedButton;
    lytPagamento: TLayout;
    lytPesquisa: TLayout;
    rctPesquisaProduto: TRoundRect;
    crlPesquisa: TCircle;
    svgPesquisa: TSkSvg;
    edtCodigoBarrasProduto: TEdit;
    sefCodigoBarrasProduto: TShadowEffect;
    lytItens: TLayout;
    lvwProdutos: TListView;
    lytRodape: TLayout;
    lytTotais: TLayout;
    rctTotais: TRoundRect;
    lblTotalProdutos: TLabel;
    lblValorTotal: TLabel;
    sefValorTotal: TShadowEffect;
    rrcPagamento: TRoundRect;
    lblPagamento: TLabel;
    svgCarrinho: TSkSvg;
    lytBotaoPagamento: TLayout;
    lytMensagens: TLayout;
    lblMensagemTEF: TLabel;
    acbrPPNFCe: TACBrPosPrinter;
    procedure edtCodigoBarrasProdutoKeyDown(Sender: TObject; var Key: Word;
      var KeyChar: WideChar; Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure rrcPagamentoTap(Sender: TObject; const Point: TPointF);
  private
    FVendaService: TVendaService;

    procedure RotinaColeta(AComando: integer; ABuffer: string);
    procedure RotinaResultado(ACampo: integer; ABuffer: string);
    procedure AdicionaProduto();
    procedure Limpa();
    procedure EnviaNFCE(AClisitefRespostaTransacao: TClisitefRespostaTransacao);
    function LerArquivoSeguro(const FileName: string): string;
    { Private declarations }
  public
    procedure MostraMensagemTEF(AMensagem: string);
    procedure ResultadoTEF(AClisitefRespostaTransacao
      : TClisitefRespostaTransacao);

    { Public declarations }
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.fmx}

procedure TfrmPrincipal.AdicionaProduto;
var
  lProdutoService: TProdutoService;
  lProdutoResponse: TProdutoResponse;
  lItem: TListViewItem;
  lProduto: TItemItem;
begin
  lProdutoService := TProdutoService.Create();

  try
    lProdutoResponse := lProdutoService.BuscarCadastroProduto
      (TProdutoRequest.Create(edtCodigoBarrasProduto.Text,
      'ENTRAR EM CONTATO PARA PEDIR A CHAVE GRATUITA'));

    if lProdutoResponse.Achou then
    begin
      lProduto := FVendaService.adiconaItem(lProdutoResponse);

      lItem := lvwProdutos.Items.Add;
      lItem.Height := 70;
      lItem.Tag := 1;
      TListItemText(lItem.Objects.FindDrawable('txtDescricao')).Text :=
        lProduto.Descricao;
      TListItemText(lItem.Objects.FindDrawable('txtUnidade')).Text :=
        lProduto.Unidade;
      TListItemText(lItem.Objects.FindDrawable('txtUnitario')).Text :=
        FormatFloat('#0,.00', lProduto.Unitario);
      TListItemText(lItem.Objects.FindDrawable('txtQuantidade')).Text :=
        FormatFloat('#00', lProduto.Quantidade);
      TListItemText(lItem.Objects.FindDrawable('txtTotal')).Text :=
        FormatFloat('#0,.00', lProduto.Total);

      TThread.Synchronize(nil,
        procedure
        begin
          lblTotalProdutos.Text := 'TOTAL (' + (lvwProdutos.Items.Count)
            .ToString() + ')';
          lblValorTotal.Text := FormatFloat('R$ #0,.00', FVendaService.Total);
        end);
    end
    else
    begin
      MostraMensagemTEF('Produto inexistente!');
      Sleep(100);
    end;
  finally
    lProdutoService.Free;
  end;

  edtCodigoBarrasProduto.Text := EmptyStr;
  edtCodigoBarrasProduto.SetFocus;

end;

procedure TfrmPrincipal.edtCodigoBarrasProdutoKeyDown(Sender: TObject;
var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  if Key = vkReturn then
    if edtCodigoBarrasProduto.Text.Trim.Length > 0 then
    begin
      AdicionaProduto();
      MostraMensagemTEF('Digite o EAN')
    end;
end;

procedure TfrmPrincipal.EnviaNFCE(AClisitefRespostaTransacao
  : TClisitefRespostaTransacao);
var
  lNFCe: TNFCe;
  lItemDTO: TItemDTO;
  lDetPagto: TDetPagDTO;
  lProduto: TItemItem;
  iProduto: integer;
  lItem: TItemItem;
begin
  MostraMensagemTEF('Emitindo NFC-e, aguarde!!!');

  lNFCe := TNFCe.Create();
  lNFCe.NFCe.Numero := Random(1000) + 1;
  lNFCe.NFCe.Emitente.CNPJ := '48160509000128';
  lNFCe.NFCe.Emitente.RazaoSocial := 'NGHC Informatica LTDA';
  lNFCe.NFCe.Emitente.NomeFantasia := 'NMO SOFTWARES';
  lNFCe.NFCe.Emitente.InscricaoEstadual := 'ISENTO';
  lNFCe.NFCe.Emitente.Endereco := 'DR Tancredo Neves';
  lNFCe.NFCe.Emitente.Numero := '160';
  lNFCe.NFCe.Emitente.Bairro := 'FATIMA';
  lNFCe.NFCe.Emitente.Cidade := 'CANOAS';
  lNFCe.NFCe.Emitente.UF := 'RS';
  lNFCe.NFCe.Emitente.CEP := '92200600';
  lNFCe.NFCe.Emitente.Telefone := '51992358577';
  lNFCe.NFCe.Emitente.Email := 'newton.oliveira@nghc.com.br';

  lNFCe.NFCe.Destinatario.CPF := '90597214034';
  lNFCe.NFCe.Destinatario.Nome := 'CHURRASQUEIRO DE CANOAS';
  lNFCe.NFCe.Destinatario.Email := 'churrasco@nghc.com.br';


  // Adiciona os itens
  For iProduto := 0 to FVendaService.Itens.qtd do
  begin
    lItem := FVendaService.Itens.valor(iProduto);
    lItemDTO := TItemDTO.Create;
    lItemDTO.codigo := lItem.CodigoBarras;
    lItemDTO.Descricao := lItem.Descricao;
    lItemDTO.ncm := '12345678';
    lItemDTO.cfop := '5102';
    lItemDTO.Unidade := 'UN';
    lItemDTO.Quantidade := lItem.Quantidade;
    lItemDTO.valorUnitario := lItem.Unitario;
    lItemDTO.aliquotaICMS := 18;
    lNFCe.NFCe.Itens.Add(lItemDTO);
  end;

  lDetPagto := TDetPagDTO.Create();
  lDetPagto.tPag := '03'; // 01 Dinheiro, 03 credito, 04 debito;
  lDetPagto.vPag := FormatFloat('#0,.00', FVendaService.Total);
  lDetPagto.Card.tpIntegra := '1'; // pagamento integrado
  lDetPagto.Card.CNPJ := AClisitefRespostaTransacao.CNPJCredenciadoraNFCE;
  lDetPagto.Card.tBand := AClisitefRespostaTransacao.BandeiraNFCE;
  lDetPagto.Card.cAut := AClisitefRespostaTransacao.NumeroDeAutorizaoNFCE;
  lNFCe.NFCe.Pagamento.DetPag.Add(lDetPagto);

  if lNFCe.EnviarNFCe then
  begin
    // Gerar DANFE ESC/POS com ACBr e imprimir no GPOS720
    // 1) Configura ACBr para gerar ESC/POS em arquivo temporário
    var
      ACBrNFeObj: TACBrNFe := nil;
    var
      DanfeESCPOS: TACBrNFeDANFeESCPOS := nil;
    var
      XmlPath, EscPosPath, EscPosText: string;
    try
      XmlPath := TPath.Combine(TPath.GetDocumentsPath, 'nfce.xml');
      EscPosPath := TPath.Combine(TPath.GetDocumentsPath, 'danfe_pos.txt');

      // Salva XML retornado
      TFile.WriteAllText(XmlPath, lNFCe.Response.xml, TEncoding.UTF8);

      // Configura o componente ACBrPosPrinter existente para saída em arquivo
      acbrPPNFCe.Modelo := ppTexto;
      acbrPPNFCe.PaginaDeCodigo := TACBrPosPaginaCodigo.pcUTF8;
      acbrPPNFCe.Porta := EscPosPath;

      // Instancia ACBrNFe e DANFeESCPOS e vincula ao PosPrinter
      ACBrNFeObj := TACBrNFe.Create(nil);
      DanfeESCPOS := TACBrNFeDANFeESCPOS.Create(nil);
      DanfeESCPOS.PosPrinter := acbrPPNFCe;
      DanfeESCPOS.ACBrNFe := ACBrNFeObj;

      // Carrega o XML e gera o DANFE em ESC/POS
      ACBrNFeObj.NotasFiscais.Clear;
      ACBrNFeObj.NotasFiscais.LoadFromFile(XmlPath);
      DanfeESCPOS.ImprimirDANFE();

      // Lê o conteúdo ESC/POS gerado e envia para a impressora GPOS720
      if TFile.Exists(EscPosPath) then
      begin
        EscPosText := TFile.ReadAllText(EscPosPath, TEncoding.UTF8);
        GertecPrinter.printCupom2(False, EscPosText, 150);

        // Imprime também o QRCode da NFC-e
        var
          QRCodeURL: string := '';
        var
        p1 := pos('<qrCode>', lNFCe.Response.xml);
        var
        p2 := pos('</qrCode>', lNFCe.Response.xml);
        if (p1 > 0) and (p2 > p1) then
          QRCodeURL := Copy(lNFCe.Response.xml, p1 + Length('<qrCode>'),
            p2 - (p1 + Length('<qrCode>')))
        else
        begin
          // fallback: tenta pegar a primeira URL em texto
          var
          httpPos := pos('http', EscPosText.ToLower);
          if httpPos > 0 then
          begin
            var
            lineStart := httpPos;
            while (lineStart > 1) and (EscPosText[lineStart - 1] <> #10) do
              Dec(lineStart);
            var
            lineEnd := httpPos;
            while (lineEnd <= EscPosText.Length) and
              (EscPosText[lineEnd] <> #10) do
              Inc(lineEnd);
            QRCodeURL := EscPosText.Substring(lineStart - 1,
              lineEnd - lineStart).Trim;
          end;
        end;
      end;

      MostraMensagemTEF('NFC-e enviada e DANFE impresso!');
      Sleep(1000);
    finally
      DanfeESCPOS.Free;
      ACBrNFeObj.Free;
    end;
  end;

end;

function TfrmPrincipal.LerArquivoSeguro(const FileName: string): string;
var
  LBytes: TBytes;
begin
  // 1. Lê o arquivo como um array de bytes (raw data)
  LBytes := TFile.ReadAllBytes(FileName);

  // 2. Decodifica os bytes como UTF-8
  // TEncoding.UTF8.GetString é mais robusto contra a falta de BOM e caracteres inválidos
  Result := TEncoding.UTF8.GetString(LBytes);
end;

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  FVendaService := TVendaService.Create();
  Limpa();
end;

procedure TfrmPrincipal.Limpa;
begin
  TThread.Synchronize(nil,
    procedure
    begin
      lblTotalProdutos.Text := 'TOTAL (0)';
      lblValorTotal.Text := FormatFloat('R$ #0,.00', 0);
    end);

  lvwProdutos.Items.Clear;
  FVendaService.Limpa();
  edtCodigoBarrasProduto.Text := EmptyStr;
  MostraMensagemTEF('Selecione os produtos');
end;

procedure TfrmPrincipal.MostraMensagemTEF(AMensagem: string);
begin
  TThread.Synchronize(nil,
    procedure
    begin
      lblMensagemTEF.Text := AMensagem;
    end);
end;

procedure TfrmPrincipal.RotinaColeta(AComando: integer; ABuffer: string);
begin
  TLog.I('RotinaColeta Campo=' + AComando.ToString + ' Buffer=' + ABuffer);

  case AComando of
    CMD_MENSAGEM_OPERADOR, CMD_MENSAGEM_CLIENTE, CMD_MENSAGEM:
      begin
        MostraMensagemTEF(ABuffer);
      end;
  end;
end;

procedure TfrmPrincipal.RotinaResultado(ACampo: integer; ABuffer: string);
begin
  TLog.I('RotinaResultado Campo=' + ACampo.ToString + ' Buffer=' + ABuffer);
end;

procedure TfrmPrincipal.ResultadoTEF(AClisitefRespostaTransacao
  : TClisitefRespostaTransacao);
begin
  MostraMensagemTEF(AClisitefRespostaTransacao.CodigoResposta + '->' +
    AClisitefRespostaTransacao.Mensagem);

  if AClisitefRespostaTransacao.CodigoResposta = TRANSACAO_AUTORIZADA then
  begin
    TFuncoesComuns.AndroidBeep(3);

    GertecPrinter.PrintString(AClisitefRespostaTransacao.ViaCliente);
    GertecPrinter.PrintString(AClisitefRespostaTransacao.ViaEstabelecimento);
    GertecPrinter.printOutput;

    EnviaNFCE(AClisitefRespostaTransacao);

  end;

  Sleep(100);

  Limpa();
  MostraMensagemTEF('Selecione os prosutos');

end;

procedure TfrmPrincipal.rrcPagamentoTap(Sender: TObject; const Point: TPointF);
var
  lCliSitef: TCliSItef;
begin

  TFuncoesComuns.AndroidBeep(2);

  try
    lCliSitef := TCliSItef.Create;
    lCliSitef.ValorTransacao := FVendaService.Total;
    lCliSitef.QtdParcelas := 1;
    lCliSitef.CodigoLoja := '00000000';
    lCliSitef.NumeroTerminal := 'SE000001';
    lCliSitef.EnderecoIPSitef := '192.168.3.62';
    lCliSitef.PortaSitef := 4096;
    lCliSitef.onRotinaColeta := RotinaColeta;
    lCliSitef.onRotinaResultado := RotinaResultado;
    lCliSitef.OnResultadoTEF := ResultadoTEF;

    MostraMensagemTEF('Iniciando a transa��o');

    lCliSitef.transaciona(FORMAPAGAMENTO_CREDITO, '123456');

  except
    on e: exception do
      MostraMensagemTEF(e.Message);
  end;
end;

end.
