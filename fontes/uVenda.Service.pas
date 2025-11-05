unit uVenda.Service;

interface
uses
   uItens.Service,
   uItens.Item,
   uProduto.Response;
type
   TVendaService = class
  private
    FItens: TItensService;
    FCupom:Integer;
    FTotal:Extended;
   public
      property Cupom:integer read FCupom write FCupom;
      property Itens:TItensService read FItens write FItens;
      property Total:Extended read FTotal write FTotal;

      constructor create();

      function adiconaItem(AProduto:TProdutoResponse): TItemItem;
      function cancelaItem(ACodigoBarras:string):boolean;
      procedure limpa();

   end;
implementation




{ TVendaService }

function TVendaService.adiconaItem(AProduto: TProdutoResponse): TItemItem;
begin
     Result := TItemItem.create();
     Result.CodigoBarras := AProduto.Barra;
     Result.Descricao := AProduto.Descricao;
     Result.Unidade := AProduto.Un;
     Result.Quantidade := Result.Quantidade;
     Result.Unitario := Result.Unitario;
     FTotal := FTotal + Result.Total;
     FItens.adiciona(Result);
end;

function TVendaService.cancelaItem(ACodigoBarras: string): boolean;
begin

end;

constructor TVendaService.create;
begin
  FItens:=TItensService.create();
end;

procedure TVendaService.limpa;
begin
  FItens.limpa();
  FCupom := 0;
  FTotal := 0;
end;

end.
