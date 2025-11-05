unit uItens.Service;

interface
uses System.Generics.Collections, uItens.Item;

type
   TItensService = class
   private
      FItens:TList<TItemItem>;
    function GetCount: integer;
   public
      property qtd:integer read GetCount;
      constructor create();
      procedure adiciona(AItemItem:TItemItem);
      procedure exclui(ACodigoBarras:string);
      function localiza(ACodigoBarras:string):TItemItem;
      function valor(AItem:integer):TItemItem;

      procedure limpa();
   end;
implementation

{ TItensService }

procedure TItensService.adiciona(AItemItem: TItemItem);
var
  lITem:integer;
begin
  FItens.Add(AItemItem)
end;

constructor TItensService.create;
begin
  FItens := TList<TItemItem>.Create();
end;

procedure TItensService.exclui(ACodigoBarras:string);
begin
  if Localiza(ACodigoBarras).CodigoBarras = ACodigoBarras then
     FItens.Delete(FItens.IndexOf(Localiza(ACodigoBarras)))
end;

function TItensService.GetCount: integer;
begin
  result := FItens.Count-1;
end;

procedure TItensService.limpa;
begin
  FItens.Clear;
end;

function TItensService.localiza(ACodigoBarras: string): TItemItem;
var
  lItem:TItemItem;
begin
  result := TItemItem.create();

  for lItem in FItens do
    if lItem.CodigoBarras = ACodigoBarras then
    begin
       result := lItem;
       Break;
    end;
end;

function TItensService.valor(AItem: integer): TItemItem;
begin
result := FItens[AItem]
end;

end.
