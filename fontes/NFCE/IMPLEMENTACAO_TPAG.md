# Implementação dos Campos tPag no EmissorNFCe

## Resumo
Foi implementado o suporte completo aos campos de pagamento (tPag) no EmissorNFCe, permitindo a vinculação de comprovantes TEF à NFC-e conforme especificação da SEFAZ.

## Alterações Realizadas

### 1. uNFCeModel.pas
Adicionadas as seguintes classes para suporte aos dados de pagamento:

#### TCard
- `tpIntegra: string` - Tipo de integração (1=Integrado, 2=Não integrado)
- `CNPJ: string` - CNPJ da credenciadora
- `tBand: string` - Bandeira do cartão (1=Visa, 2=MasterCard, etc.)
- `cAut: string` - Código de autorização da transação

#### TDetPag
- `tPag: string` - Tipo de pagamento (1=Dinheiro, 3=Cartão Crédito, 4=Cartão Débito, etc.)
- `vPag: Double` - Valor do pagamento
- `Card: TCard` - Dados do cartão (quando aplicável)

#### TPagamento
- `vTroco: Double` - Valor do troco
- `DetPag: TObjectList<TDetPag>` - Lista de detalhamentos de pagamento

#### TNFCeData
- Adicionado campo `Pagamento: TPagamento` para integrar os dados de pagamento

### 2. uACBrManager.pas
Implementado o método `PreencherPagamentos` que:

- Mapeia os tipos de pagamento para os enums do ACBr
- Converte os tipos de integração (tiPagIntegrado/tiPagNaoIntegrado)
- Mapeia as bandeiras de cartão (bcVisa, bcMasterCard, etc.)
- Preenche os campos obrigatórios: tPag, vPag, tpIntegra, CNPJ, tBand, cAut
- Define o valor do troco (vTroco)

### 3. Integração no Fluxo Principal
O método `PreencherNFe` foi atualizado para incluir a chamada ao `PreencherPagamentos` quando os dados de pagamento estão presentes.

## Estrutura JSON Esperada

```json
{
  "pag": {
    "vTroco": 0.00,
    "detPag": [
      {
        "tPag": "3",
        "vPag": 10.50,
        "card": {
          "tpIntegra": "1",
          "CNPJ": "12.345.678/0001-90",
          "tBand": "1",
          "cAut": "123456"
        }
      }
    ]
  }
}
```

## Códigos de Referência

### Tipos de Pagamento (tPag)
- 1 = Dinheiro
- 2 = Cheque
- 3 = Cartão de Crédito
- 4 = Cartão de Débito
- 5 = Crédito Loja
- 10 = Vale Alimentação
- 11 = Vale Refeição
- 12 = Vale Presente
- 13 = Vale Combustível
- 15 = Boleto Bancário
- 90 = Sem Pagamento
- 99 = Outros

### Tipos de Integração (tpIntegra)
- 1 = Pagamento Integrado
- 2 = Pagamento Não Integrado

### Bandeiras de Cartão (tBand)
- 1 = Visa
- 2 = MasterCard
- 3 = American Express
- 4 = Sorocred
- 5 = Diners Club
- 6 = Elo
- 7 = Hipercard
- 8 = Aura
- 9 = Cabal
- 99 = Outros

## Exemplo de Uso
Veja o arquivo `src/exemplo_nfce_com_pagamento.json` para um exemplo completo de JSON com dados de pagamento.

## Validação
A implementação foi validada através de:
- Verificação da sintaxe do código Pascal
- Validação da estrutura JSON de exemplo
- Análise da integração com o fluxo existente do ACBr

## Observações
- Os campos de pagamento são opcionais - se não fornecidos, a NFC-e será gerada sem o grupo de pagamento
- A implementação suporta múltiplos meios de pagamento através da lista `detPag`
- Todos os campos obrigatórios para TEF integrado estão implementados conforme especificação da SEFAZ