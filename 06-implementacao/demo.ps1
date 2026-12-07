# Script de demonstracao da intervencao (Excalidraw - Filtro de Deuteranopia)
# Executar a partir da raiz do repositorio:
#   powershell -ExecutionPolicy Bypass -File .\trabalho-excalidraw\06-implementacao\demo.ps1

$ErrorActionPreference = "Stop"

Write-Host "=== 1. Verificando branch e ultimos commits ==="
git status -sb
git log -n 6 --oneline

Write-Host "`n=== 2. Executando TypeScript typecheck (tsc --noEmit) ==="
node ./node_modules/typescript/bin/tsc --noEmit
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "tsc --noEmit: OK (exit 0)"

Write-Host "`n=== 3. Executando testes Vitest da intervencao ==="
node ./node_modules/vitest/vitest.mjs run `
  packages/common/src/colors.test.ts `
  packages/element/tests/shape.test.ts `
  packages/excalidraw/tests/colorTargets.test.ts `
  packages/excalidraw/tests/shortcuts.test.tsx
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n=== Demonstracao concluida com sucesso ==="
