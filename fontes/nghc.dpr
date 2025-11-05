program nghc;

uses
  System.StartUpCopy,
  FMX.Forms,
  nghc.funcoescomuns in 'nghc.funcoescomuns.pas',
  nghc.Log in 'nghc.Log.pas',
  nghc.pos in 'nghc.pos.pas' {frmPrincipal},
  sitef.clisitef in 'sitef.clisitef.pas',
  sitef.clisitefi in 'sitef.clisitefi.pas',
  sitef.constants in 'sitef.constants.pas',
  nghc.clisitef in 'nghc.clisitef.pas',
  G720Interface in 'G720Interface.pas',
  G720Printer in 'G720Printer.pas',
  uItens.Item in 'uItens.Item.pas',
  uItens.Service in 'uItens.Service.pas',
  uProduto.Request in 'uProduto.Request.pas',
  uProduto.Response in 'uProduto.Response.pas',
  uProduto.Service in 'uProduto.Service.pas',
  uVenda.Service in 'uVenda.Service.pas',
  uNFCeDTO in 'uNFCeDTO.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
