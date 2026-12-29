# clvector cloud - instalação direta no Windows:  irm <endereço>/install.ps1 | iex
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $endereco = 'https://raw.githubusercontent.com/clvector/clvector-cloud/main/install.ps1'
  $base = if ($env:CLV_BASE) { $env:CLV_BASE } else { 'https://github.com/clvector/clvector-cloud/releases/latest/download' }
  $simular = $env:CLV_SIMULAR -eq '1'

  $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $admin -and -not $simular) {
    Write-Host 'Vou abrir uma janela de administrador. Clique em "Sim" na pergunta do Windows.'
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoExit -NoProfile -ExecutionPolicy Bypass -Command `"irm $endereco | iex`""
    return
  }
  if (-not [Environment]::Is64BitOperatingSystem) { throw 'O clvector precisa de Windows de 64 bits.' }

  $pasta = Join-Path $env:USERPROFILE ('clvector-instalador\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  New-Item -ItemType Directory -Force -Path $pasta | Out-Null
  Write-Host 'Baixando o clvector...'
  Invoke-WebRequest "$base/SHA256SUMS" -OutFile "$pasta\SHA256SUMS" -UseBasicParsing
  $linha = Get-Content "$pasta\SHA256SUMS" | Where-Object { $_ -match '^([0-9a-fA-F]{64})\s+\*?(clvector-cloud-[0-9.]+-windows-amd64\.zip)\s*$' } | Select-Object -First 1
  if (-not $linha) { throw 'Não achei o pacote do Windows na lista de versões.' }
  $null = $linha -match '^([0-9a-fA-F]{64})\s+\*?(\S+)'
  $esperado = $Matches[1]; $arquivo = $Matches[2]
  Invoke-WebRequest "$base/$arquivo" -OutFile "$pasta\$arquivo" -UseBasicParsing
  if ((Get-FileHash "$pasta\$arquivo" -Algorithm SHA256).Hash -ne $esperado) {
    Remove-Item "$pasta\$arquivo" -Force
    throw 'O arquivo baixado não confere com o SHA256SUMS. Nada foi instalado.'
  }
  Write-Host "Conferido: $arquivo"
  Expand-Archive "$pasta\$arquivo" -DestinationPath "$pasta\pacote"

  $args2 = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$pasta\pacote\instalar-cloud-windows.ps1", '-Origem', "$pasta\pacote")
  if (-not $simular) { $args2 += '-Aplicar' }
  & powershell.exe @args2
  if ($LASTEXITCODE -ne 0) { throw 'A instalação não terminou. Leia a mensagem acima e rode a mesma linha de novo.' }
  if ($simular) { return }

  Write-Host ''
  Write-Host 'Agora crie o usuário e a frase-senha do painel:'
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Program Files\clvector-cloud\bin\clvector-cloud.ps1' cloud-access-set
  if ($LASTEXITCODE -ne 0) { throw 'O acesso ao painel não foi criado.' }
  Start-Process 'http://127.0.0.1:3060/admin/'
}
