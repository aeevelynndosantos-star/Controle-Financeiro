& {
    $pasta = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'ControleFinanceiro'
    $arquivo = Join-Path $pasta 'dados.json'
    New-Item -ItemType Directory -Force $pasta | Out-Null
    $br = [Globalization.CultureInfo]'pt-BR'
    $E = @{ lista = @(); mes = Get-Date -Day 1 }
    if (Test-Path $arquivo) {
        try { $lido = Get-Content $arquivo -Raw -Encoding UTF8 | ConvertFrom-Json -ErrorAction Stop; $E.lista = @($lido | ForEach-Object { $_ }) }
        catch { Write-Host "Arquivo de dados com problema: $arquivo" -ForegroundColor Red; return }
    }

    function Salvar { ConvertTo-Json -InputObject @($E.lista) | Set-Content $arquivo -Encoding UTF8 }
    function Dinheiro($v) { ([decimal]$v).ToString('C2', $br) }
    function Soma($l) { $t = [decimal]0; foreach ($r in $l) { $t += [decimal]$r.valor }; $t }
    function Linha($titulo) { Write-Host ("-- $titulo " + ('-' * [math]::Max(0, 68 - $titulo.Length))) -ForegroundColor DarkGray }
    function Perguntar($texto, $padrao) {
        $r = Read-Host " $texto$(if ($padrao) { " [$padrao]" })"
        if ($r.Trim()) { $r.Trim() } else { $padrao }
    }
    function Escolher($texto, [string[]]$opcoes, $atual) {
        for ($i = 0; $i -lt $opcoes.Count; $i++) { Write-Host "   $($i + 1)) $($opcoes[$i])" }
        while ($true) {
            $r = Read-Host " $texto$(if ($atual) { " [$atual]" })"
            if (-not $r -and $atual) { return $atual }
            $n = 0
            if ([int]::TryParse($r, [ref]$n) -and $n -ge 1 -and $n -le $opcoes.Count) { return $opcoes[$n - 1] }
        }
    }

    function Editar($r) {
        $tipo = Escolher 'Tipo' 'despesa','receita','pagamento' $r.tipo
        while ($true) {
            $padrao = if ($r) { ([decimal]$r.valor).ToString('0.00', $br) }
            $txt = [string](Perguntar 'Valor (ex.: 25,90)' $padrao)
            $v = [decimal]0
            if ($txt -match '^\d+([.,]\d{1,2})?$' -or $txt -match '^\d{1,3}(\.\d{3})+(,\d{1,2})?$') {
                if ($txt -match ',' -or $txt -match '\.\d{3}') { $txt = $txt.Replace('.', '').Replace(',', '.') }
                $v = [decimal]::Parse($txt, [Globalization.CultureInfo]::InvariantCulture)
            }
            if ($v -gt 0) { break }
            Write-Host ' Valor invalido.' -ForegroundColor Red
        }
        do { $desc = Perguntar 'Descricao' $r.desc } while (-not $desc)
        $cat = Escolher 'Categoria' 'Moradia','Alimentacao','Transporte','Saude','Estudos','Lazer','Salario','Outros' $r.cat
        $conta = Escolher 'Conta' 'Banco','Cartao','Carteira' $r.conta
        $padrao = if ($r) { ([datetime]$r.data).ToString('dd/MM/yyyy') } else { (Get-Date).ToString('dd/MM/yyyy') }
        $d = [datetime]::MinValue
        while (-not [datetime]::TryParseExact((Perguntar 'Data' $padrao), 'dd/MM/yyyy', $br, 'None', [ref]$d)) { Write-Host ' Use dd/mm/aaaa.' -ForegroundColor Red }
        $status = if ($r) { if ($r.pago) { 'S' } else { 'N' } } else { 'S' }
        $pago = (Perguntar 'Ja foi pago/recebido? (S/N)' $status) -match '^[sS]'
        $novo = [pscustomobject]@{ tipo = $tipo; valor = $v; desc = $desc; cat = $cat; conta = $conta; data = $d.ToString('yyyy-MM-dd'); pago = $pago }
        if ($r) { $E.lista = @($E.lista | ForEach-Object { if ($_ -eq $r) { $novo } else { $_ } }) } else { $E.lista = @($E.lista) + $novo }
        $E.mes = Get-Date -Year $d.Year -Month $d.Month -Day 1
        Salvar
    }

    function Escolher-Registro($doMes) {
        $n = 0
        if ([int]::TryParse((Read-Host ' Numero do registro'), [ref]$n) -and $n -ge 1 -and $n -le $doMes.Count) { $doMes[$n - 1] }
    }

    while ($true) {
        $chave = $E.mes.ToString('yyyy-MM')
        $doMes = @($E.lista | Where-Object { $_.data.StartsWith($chave) } | Sort-Object data)
        $rec = Soma @($doMes | Where-Object tipo -eq 'receita')
        $gastos = @($doMes | Where-Object tipo -ne 'receita')
        $tot = Soma $gastos
        Clear-Host
        Write-Host " CONTROLE FINANCEIRO   <  $($E.mes.ToString('MMMM yyyy', $br).ToUpper())  >" -ForegroundColor Yellow
        Linha 'Contas'
        foreach ($c in 'Banco','Cartao','Carteira') {
            $ent = Soma @($E.lista | Where-Object { $_.conta -eq $c -and $_.pago -and $_.tipo -eq 'receita' })
            $sai = Soma @($E.lista | Where-Object { $_.conta -eq $c -and $_.pago -and $_.tipo -ne 'receita' })
            Write-Host ("  {0,-10}{1,16}" -f $c, (Dinheiro ($ent - $sai))) -ForegroundColor Cyan
        }
        Linha 'Balanco do mes'
        Write-Host "  Receitas: $(Dinheiro $rec)" -ForegroundColor Green
        Write-Host "  Gastos:   $(Dinheiro $tot)" -ForegroundColor Red
        Write-Host "  A pagar:  $(Dinheiro (Soma @($gastos | Where-Object { -not $_.pago })))"
        Write-Host "  Saldo previsto: $(Dinheiro ($rec - $tot))" -ForegroundColor Yellow
        if ($tot -gt 0) {
            Linha 'Categorias'
            foreach ($g in ($gastos | Group-Object cat)) {
                $p = (Soma $g.Group) / $tot
                Write-Host ("  {0,-12}{1,5:P0} " -f $g.Name, $p) -NoNewline
                Write-Host ('/' * [math]::Max(1, [int]($p * 40))) -ForegroundColor Magenta
            }
        }
        Linha 'Registros'
        Write-Host ("  {0,-4}{1,-6}{2,-12}{3,15}  {4,-20}{5,-9}{6}" -f '#','Data','Categoria','Valor','Descricao','Conta','Status') -ForegroundColor Black -BackgroundColor Gray
        $i = 0
        foreach ($r in $doMes) {
            $i++
            $desc = if ($r.desc.Length -gt 19) { $r.desc.Substring(0, 19) } else { $r.desc }
            $sinal = if ($r.tipo -eq 'receita') { '+' } else { '-' }
            $cor = if (-not $r.pago) { 'Yellow' } elseif ($sinal -eq '+') { 'Green' } else { 'Gray' }
            Write-Host ("  {0,-4}{1,-6}{2,-12}{3,15}  {4,-20}{5,-9}{6}" -f $i, ([datetime]$r.data).ToString('dd/MM'), $r.cat, "$sinal $(Dinheiro $r.valor)", $desc, $r.conta, $(if ($r.pago) { 'pago' } else { 'pendente' })) -ForegroundColor $cor
        }
        if (-not $doMes) { Write-Host '  Nenhum registro neste mes.' -ForegroundColor DarkGray }
        Linha 'Comandos'
        Write-Host '  [A] Adicionar  [E] Editar  [D] Excluir  [P] Pago/pendente'
        Write-Host '  [<] Mes anterior  [>] Proximo mes  [X] Exportar balanco  [Q] Sair'
        switch ((Read-Host ' Comando').Trim().ToUpper()) {
            'A' { Editar $null }
            'E' { $r = Escolher-Registro $doMes; if ($r) { Editar $r } }
            'D' { $r = Escolher-Registro $doMes
                  if ($r -and (Read-Host " Excluir '$($r.desc)'? (S/N)") -match '^[sS]') { $E.lista = @($E.lista | Where-Object { $_ -ne $r }); Salvar } }
            'P' { $r = Escolher-Registro $doMes; if ($r) { $r.pago = -not $r.pago; Salvar } }
            '<' { $E.mes = $E.mes.AddMonths(-1) }
            '>' { $E.mes = $E.mes.AddMonths(1) }
            'X' { $csv = Join-Path $pasta "balanco_$chave.csv"
                  if ($doMes) { $doMes | Export-Csv $csv -Delimiter ';' -NoTypeInformation -Encoding UTF8; Write-Host " Salvo em $csv" } else { Write-Host ' Nada para exportar.' }
                  Read-Host ' Enter para voltar' | Out-Null }
            'Q' { return }
        }
    }
}
