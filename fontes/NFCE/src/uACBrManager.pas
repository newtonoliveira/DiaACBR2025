unit uACBrManager;

interface

uses
  System.SysUtils,
  System.IOUtils,
  System.Generics.Collections,
  System.Classes,
  ACBrNFe,
  ACBrDFeReport,
  ACBrDFeDANFeReport,
  ACBrNFeDANFEClass,
  ACBrNFCeDANFeFPDF,
  ACBrBase,
  ACBrDFe,
  ACBRDFeSSL,
  ACBrNFe.Classes,
  ACBrNFeWebServices,
  ACBrUtil.Strings,
  ACBrNFeNotasFiscais,
  ACBrPosPrinter,
  ACBrNFeDANFeESCPOS,
  pcnConversao,
  pcnConversaoNFe,
  uNFCeModel;

type
  TACBrManager = class
  private
    FACBrNFe: TACBrNFe;
    FACBrNFCeDANFeFPDF: TACBrNFCeDANFeFPDF;
    FACBRPOSPRINTER: TACBrPosPrinter;
    FACBrNFeDANFeESCPOS: TACBrNFeDANFeESCPOS;
    FDanfeEscPOS: string;

    procedure ConfigurarACBr;
    procedure ConfigurarCertificado;
    procedure ConfigurarWebService;
    procedure PreencherNFe(NFe: TNFe; NFCeData: TNFCeData);
    procedure PreencherEmitente(NFe: TNFe; Emitente: TEmitente);
    procedure PreencherDestinatario(NFe: TNFe; Destinatario: TDestinatario);
    procedure PreencherItens(NFe: TNFe; Itens: TObjectList<TItemNFCe>);
    procedure PreencherTotais(NFe: TNFe; Total: Double);
    procedure PreencherPagamentos(NFe: TNFe; Pagamento: TPagamento);
  public
    constructor Create;
    destructor Destroy; override;

    property DanfeEscPOS: string read FDanfeEscPOS;

    function GerarNFCe(NFCeData: TNFCeData): string;
  end;

implementation

constructor TACBrManager.Create;
begin
  inherited;

  FACBrNFe := TACBrNFe.Create(nil);
  FACBrNFCeDANFeFPDF := TACBrNFCeDANFeFPDF.Create(nil);
  FACBrNFeDANFeESCPOS := TACBrNFeDANFeESCPOS.Create(nil);
  FACBRPOSPRINTER := TACBrPosPrinter.Create(FACBrNFeDANFeESCPOS);

  ConfigurarACBr;
end;

destructor TACBrManager.Destroy;
begin
  FACBrNFCeDANFeFPDF.Free;
  FACBrNFeDANFeESCPOS.Free;
  FACBrNFe.Free;
  inherited;
end;

procedure TACBrManager.ConfigurarACBr;
begin
  // Configurações gerais
  FACBrNFe.Configuracoes.Geral.SSLLib := libOpenSSL;

  // Configurações de arquivos
  FACBrNFe.Configuracoes.Arquivos.Salvar := True;
  FACBrNFe.Configuracoes.Arquivos.SepararPorMes := True;
  FACBrNFe.Configuracoes.Arquivos.AdicionarLiteral := True;
  FACBrNFe.Configuracoes.Arquivos.EmissaoPathNFe := True;
  FACBrNFe.Configuracoes.Arquivos.PathSchemas := ExtractFilePath(ParamStr(0)) +
    'Schemas\';

  FACBrNFe.Configuracoes.Arquivos.PathNFe := ExtractFilePath(ParamStr(0)
    ) + 'NFe\';

  if not DirectoryExists(FACBrNFe.Configuracoes.Arquivos.PathNFe) then
    TDirectory.CreateDirectory(FACBrNFe.Configuracoes.Arquivos.PathNFe);

  FACBrNFe.Configuracoes.Arquivos.PathInu := ExtractFilePath(ParamStr(0)) +
    'Inutilizacao\';

  if not DirectoryExists(FACBrNFe.Configuracoes.Arquivos.PathInu) then
    TDirectory.CreateDirectory(FACBrNFe.Configuracoes.Arquivos.PathInu);

  FACBrNFe.Configuracoes.Arquivos.PathEvento := ExtractFilePath(ParamStr(0)) +
    'Evento\';

  if not DirectoryExists(FACBrNFe.Configuracoes.Arquivos.PathEvento) then
    TDirectory.CreateDirectory(FACBrNFe.Configuracoes.Arquivos.PathEvento);

  ConfigurarCertificado;
  ConfigurarWebService;

  // Configura a POSPrinter
  FACBRPOSPRINTER.Modelo := ppTexto;
  FACBRPOSPRINTER.Porta := ExtractFilePath(ParamStr(0)) + 'Printer\printer.txt';

  if not DirectoryExists(ExtractFilePath(ParamStr(0)) + 'Printer') then
    TDirectory.CreateDirectory(ExtractFilePath(ParamStr(0)) + 'Printer');

  FACBrNFeDANFeESCPOS.PosPrinter := FACBRPOSPRINTER;
  FACBrNFeDANFeESCPOS.ACBrNFe := FACBrNFe;

  // Associa o DANFE
  // FACBrNFe.DANFE := FACBrNFCeDANFeFPDF;
  FACBrNFe.DANFE := FACBrNFeDANFeESCPOS;

end;

procedure TACBrManager.ConfigurarCertificado;
begin
  // Configuração do certificado (em produção, usar certificado A1 ou A3 válido)
  FACBrNFe.Configuracoes.Certificados.NumeroSerie := '';
  FACBrNFe.Configuracoes.Certificados.Senha := '';
  FACBrNFe.Configuracoes.Certificados.ArquivoPFX := '';

  // Para desenvolvimento/teste, pode usar certificado de teste
  FACBrNFe.Configuracoes.Certificados.VerificarValidade := False;
end;

procedure TACBrManager.ConfigurarWebService;
begin
  // Configurações do WebService
  FACBrNFe.Configuracoes.WebServices.UF := 'SP';
  FACBrNFe.Configuracoes.WebServices.Ambiente := taHomologacao;
  // Para produção: taProducao
  FACBrNFe.Configuracoes.WebServices.Visualizar := False;
  FACBrNFe.Configuracoes.WebServices.Salvar := True;
  FACBrNFe.Configuracoes.WebServices.AjustaAguardaConsultaRet := True;
  FACBrNFe.Configuracoes.WebServices.AguardarConsultaRet := 15000;
  FACBrNFe.Configuracoes.WebServices.Tentativas := 5;
  FACBrNFe.Configuracoes.WebServices.IntervaloTentativas := 1000;
  FACBrNFe.Configuracoes.WebServices.TimeOut := 30000;
  FACBrNFe.Configuracoes.WebServices.ProxyHost := '';
  FACBrNFe.Configuracoes.WebServices.ProxyPort := '';
  FACBrNFe.Configuracoes.WebServices.ProxyUser := '';
  FACBrNFe.Configuracoes.WebServices.ProxyPass := '';
end;

function TACBrManager.GerarNFCe(NFCeData: TNFCeData): string;
var
  NFe: TNFe;
begin
  try
    // Limpa notas anteriores
    FACBrNFe.NotasFiscais.Clear;

    // Adiciona nova nota
    NFe := FACBrNFe.NotasFiscais.Add.NFe;

    // Preenche dados da NFe
    PreencherNFe(NFe, NFCeData);

    Writeln('Validando NFCe...');

    // Gera o XML
    FACBrNFe.NotasFiscais.GerarNFe;

    Writeln('XML da NFCe gerado com sucesso!');

    // Retorna o XML gerado

    FACBrNFeDANFeESCPOS.ImprimirDANFE();
    FDanfeEscPOS := TFile.ReadAllText(FACBRPOSPRINTER.Porta);

    Result := FACBrNFe.NotasFiscais.Items[0].XML;

    // Em um ambiente real, aqui você faria:
    // 1. Assinar digitalmente: FACBrNFe.NotasFiscais.Assinar;
    // 2. Validar: FACBrNFe.NotasFiscais.Validar;
    // 3. Enviar: FACBrNFe.Enviar(1);

  except
    on E: Exception do
    begin
      Writeln('Erro ao gerar NFCe: ' + E.Message);
      raise Exception.Create('Erro ao gerar NFCe: ' + E.Message);
    end;
  end;
end;

procedure TACBrManager.PreencherNFe(NFe: TNFe; NFCeData: TNFCeData);
begin
  // Identificação da NFe
  NFe.Ide.cNF := StrToInt(Copy(NFCeData.ChaveAcesso, 36, 8));
  NFe.Ide.natOp := 'Venda';
  NFe.Ide.Modelo := 65; // NFCe
  NFe.Ide.serie := NFCeData.serie;
  NFe.Ide.nNF := NFCeData.Numero;
  NFe.Ide.dEmi := NFCeData.DataEmissao;
  NFe.Ide.tpNF := tnSaida;
  NFe.Ide.cMunFG := 3550308; // São Paulo
  NFe.Ide.tpImp := tiNFCe;
  NFe.Ide.tpEmis := teNormal;
  NFe.Ide.tpAmb := taHomologacao; // Para produção: taProducao
  NFe.Ide.finNFe := fnNormal;
  NFe.Ide.indFinal := cfConsumidorFinal;
  NFe.Ide.indPres := pcPresencial;
  NFe.Ide.procEmi := peAplicativoContribuinte;
  NFe.Ide.verProc := '1.0.0';
  NFe.Ide.cUF := 35;

  // Preenche dados
  PreencherEmitente(NFe, NFCeData.Emitente);
  if Assigned(NFCeData.Destinatario) then
    PreencherDestinatario(NFe, NFCeData.Destinatario);
  PreencherItens(NFe, NFCeData.Itens);
  PreencherTotais(NFe, NFCeData.Total);
  if Assigned(NFCeData.Pagamento) then
    PreencherPagamentos(NFe, NFCeData.Pagamento);
end;

procedure TACBrManager.PreencherEmitente(NFe: TNFe; Emitente: TEmitente);
begin
  NFe.Emit.CNPJCPF := OnlyNumber(Emitente.CNPJ);
  NFe.Emit.xNome := Emitente.RazaoSocial;
  NFe.Emit.xFant := Emitente.NomeFantasia;
  NFe.Emit.IE := OnlyNumber(Emitente.InscricaoEstadual);
  NFe.Emit.CRT := crtSimplesNacional; // Regime tributário

  // Endereço do emitente
  NFe.Emit.EnderEmit.xLgr := Emitente.Endereco;
  NFe.Emit.EnderEmit.nro := Emitente.Numero;
  NFe.Emit.EnderEmit.xBairro := Emitente.Bairro;
  NFe.Emit.EnderEmit.cMun := 3550308; // São Paulo
  NFe.Emit.EnderEmit.xMun := Emitente.Cidade;
  NFe.Emit.EnderEmit.UF := Emitente.UF;
  NFe.Emit.EnderEmit.CEP := StrToIntDef(OnlyNumber(Emitente.CEP), 0);
  NFe.Emit.EnderEmit.cPais := 1058;
  NFe.Emit.EnderEmit.xPais := 'Brasil';
  NFe.Emit.EnderEmit.fone := OnlyNumber(Emitente.Telefone);
end;

procedure TACBrManager.PreencherDestinatario(NFe: TNFe;
  Destinatario: TDestinatario);
begin
  if Trim(Destinatario.CPF) <> '' then
  begin
    NFe.Dest.CNPJCPF := OnlyNumber(Destinatario.CPF);
    NFe.Dest.xNome := Destinatario.Nome;
    NFe.Dest.indIEDest := inNaoContribuinte;
    NFe.Dest.email := Destinatario.email;
  end;
end;

procedure TACBrManager.PreencherItens(NFe: TNFe; Itens: TObjectList<TItemNFCe>);
var
  I: Integer;
  Item: TItemNFCe;
  Det: TDetCollectionItem;
begin
  for I := 0 to Itens.Count - 1 do
  begin
    Item := Itens[I];
    Det := NFe.Det.New;

    Det.Prod.nItem := I + 1;
    Det.Prod.cProd := Item.Codigo;
    Det.Prod.xProd := Item.Descricao;
    Det.Prod.NCM := OnlyNumber(Item.NCM);
    Det.Prod.CFOP := Item.CFOP;
    Det.Prod.uCom := Item.Unidade;
    Det.Prod.qCom := Item.Quantidade;
    Det.Prod.vUnCom := Item.ValorUnitario;
    Det.Prod.vProd := Item.ValorTotal;
    Det.Prod.uTrib := Item.Unidade;
    Det.Prod.qTrib := Item.Quantidade;
    Det.Prod.vUnTrib := Item.ValorUnitario;
    Det.Prod.indTot := itSomaTotalNFe;

    // ICMS Simples Nacional
    Det.Imposto.ICMS.orig := oeNacional;
    Det.Imposto.ICMS.CSOSN := csosn102;
    // Tributada pelo Simples Nacional sem permissão de crédito
  end;
end;

procedure TACBrManager.PreencherTotais(NFe: TNFe; Total: Double);
begin
  NFe.Total.ICMSTot.vBC := 0;
  NFe.Total.ICMSTot.vICMS := 0;
  NFe.Total.ICMSTot.vICMSDeson := 0;
  NFe.Total.ICMSTot.vBCST := 0;
  NFe.Total.ICMSTot.vST := 0;
  NFe.Total.ICMSTot.vProd := Total;
  NFe.Total.ICMSTot.vFrete := 0;
  NFe.Total.ICMSTot.vSeg := 0;
  NFe.Total.ICMSTot.vDesc := 0;
  NFe.Total.ICMSTot.vII := 0;
  NFe.Total.ICMSTot.vIPI := 0;
  NFe.Total.ICMSTot.vPIS := 0;
  NFe.Total.ICMSTot.vCOFINS := 0;
  NFe.Total.ICMSTot.vOutro := 0;
  NFe.Total.ICMSTot.vNF := Total;
  NFe.Total.ICMSTot.vTotTrib := 0;
end;

procedure TACBrManager.PreencherPagamentos(NFe: TNFe; Pagamento: TPagamento);
var
  I: Integer;
  DetPag: TDetPag;
  PagItem: TPagCollectionItem;
begin
  // Limpa pagamentos existentes
  NFe.pag.Clear;
  
  // Preenche detalhamento dos pagamentos
  for I := 0 to Pagamento.DetPag.Count - 1 do
  begin
    DetPag := Pagamento.DetPag[I];
    PagItem := NFe.pag.New;
    
    // Tipo de pagamento
    case StrToIntDef(DetPag.tPag, 1) of
      1: PagItem.tPag := fpDinheiro;
      2: PagItem.tPag := fpCheque;
      3: PagItem.tPag := fpCartaoCredito;
      4: PagItem.tPag := fpCartaoDebito;
      5: PagItem.tPag := fpCreditoLoja;
      10: PagItem.tPag := fpValeAlimentacao;
      11: PagItem.tPag := fpValeRefeicao;
      12: PagItem.tPag := fpValePresente;
      13: PagItem.tPag := fpValeCombustivel;
      15: PagItem.tPag := fpBoletoBancario;
      90: PagItem.tPag := fpSemPagamento;
      99: PagItem.tPag := fpOutro;
    else
      PagItem.tPag := fpOutro;
    end;
    
    // Valor do pagamento
    PagItem.vPag := DetPag.vPag;
    
    // Dados do cartão (se presente)
    if Assigned(DetPag.Card) then
    begin
      // Tipo de integração
      case StrToIntDef(DetPag.Card.tpIntegra, 1) of
        1: PagItem.tpIntegra := tiPagIntegrado;
        2: PagItem.tpIntegra := tiPagNaoIntegrado;
      else
        PagItem.tpIntegra := tiPagIntegrado;
      end;
      
      // CNPJ da credenciadora
      PagItem.CNPJ := OnlyNumber(DetPag.Card.CNPJ);
      
      // Bandeira do cartão
      case StrToIntDef(DetPag.Card.tBand, 1) of
        1: PagItem.tBand := bcVisa;
        2: PagItem.tBand := bcMasterCard;
        3: PagItem.tBand := bcAmericanExpress;
        4: PagItem.tBand := bcSorocred;
        5: PagItem.tBand := bcDinersClub;
        6: PagItem.tBand := bcElo;
        7: PagItem.tBand := bcHipercard;
        8: PagItem.tBand := bcAura;
        9: PagItem.tBand := bcCabal;
        99: PagItem.tBand := bcOutros;
      else
        PagItem.tBand := bcOutros;
      end;
      
      // Código de autorização
      PagItem.cAut := DetPag.Card.cAut;
    end;
  end;
  
  // Valor do troco
  NFe.pag.vTroco := Pagamento.vTroco;
end;

end.
