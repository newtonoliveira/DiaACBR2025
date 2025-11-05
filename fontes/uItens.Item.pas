unit uItens.Item;

interface
uses
   System.Classes,
   System.SysUtils;

  type
     TItemItem = class
     private
        FUnitario: Extended;
        FDescricao: string;
        FUnidade:string;
        FCodigoBarras: string;
        FTotal: extended;
        FQuantidade: integer;
        FDesconto:Extended;
        function GetQuantidade: integer;
        function GetUnitario: Extended;
        function GetTotal: extended;
     public
        constructor create();
     published
        property CodigoBarras:string read FCodigoBarras write FCodigoBarras;
        property Descricao:string read FDescricao write FDescricao;
        property Unidade:string read FUnidade write FUnidade;
        property Quantidade:integer read GetQuantidade write FQuantidade;
        property Unitario:Extended read GetUnitario write FUnitario;
        property Desconto:Extended read FDesconto write FDesconto;
        property Total:extended read GetTotal write FTotal;
     end;
implementation

{ TItemItem }

constructor TItemItem.create;
begin
  FUnitario := 0;
  FDescricao := EmptyStr;
  FCodigoBarras := EmptyStr;
  FTotal := 0;
  FQuantidade := 0;
end;


function TItemItem.GetQuantidade: integer;
begin
  if FQuantidade = 0 then
     Result := Random(4)+1
  else
     Result := FQuantidade;
end;

function TItemItem.GetTotal: extended;
begin
  Result := (FUnitario * FQuantidade) - FDesconto;
end;

function TItemItem.GetUnitario: Extended;
begin
  if FUnitario = 0 then
    Result := Random(50)+1/100
  else
     Result := FUnitario;
end;

end.
