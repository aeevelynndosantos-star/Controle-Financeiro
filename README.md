# Controle Financeiro

Controle de despesas, receitas e pagamentos que roda no **PowerShell**, com uma versão extra para o navegador.

## Funcionalidades

- Adicionar, editar e excluir registros
- Marcar como pago ou pendente
- Saldo por conta (Banco, Cartão e Carteira)
- Balanço do mês: receitas, gastos, a pagar e saldo previsto
- Gastos por categoria
- Navegação entre os meses
- Exportação do mês em CSV, que abre no Excel (versão PowerShell)

## Requisitos

- Versão PowerShell: Windows com Windows PowerShell 5.1
- Versão navegador: um navegador atual

## Como usar

1. Extraia o zip (botão direito > **Extrair tudo**).
2. Dê dois cliques em `Iniciar.bat`.

Ou, no terminal, dentro da pasta do projeto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\controle.ps1
```

## Comandos (PowerShell)

Digite a letra e aperte Enter.

| Comando | O que faz |
|---|---|
| `A` | Adicionar registro |
| `E` | Editar (pede o número do registro) |
| `D` | Excluir (pede confirmação) |
| `P` | Alternar pago/pendente |
| `<` | Mês anterior |
| `>` | Próximo mês |
| `X` | Exportar o mês em CSV |
| `Q` | Sair |

## Exemplo

1. Digite `A`.
2. Escolha o tipo **despesa**.
3. Informe o valor `25,90` e a descrição `Lanche`.
4. Escolha a categoria e a conta.
5. Confirme a data e se já foi pago.

## Versão navegador

Abra `versao-navegador.html`. Atalhos: `a` adiciona, `e` edita, `d` exclui, `p` muda o status e `1`, `2`, `3` abrem os modelos.

## Arquivos

```
Controle-Financeiro/
├── controle.ps1
├── Iniciar.bat
├── versao-navegador.html
└── README.md
```

## Seus dados

- PowerShell: ficam em `Documentos\ControleFinanceiro\dados.json`.
- Navegador: ficam no armazenamento local do navegador.
- As duas versões **não compartilham** dados.
- Os dados **não são criptografados**. Não publique o `dados.json` nem os CSVs.

## Tecnologias

PowerShell, HTML, CSS e JavaScript.

## Autora

**Evelyn dos Santos** · [GitHub](https://github.com/aeevelynndosantos-star) · [LinkedIn](https://www.linkedin.com/in/evelyn-dos-santos-942b33246)
