$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'upstream/PlantsVsZombies-decompilation'
$patch = Join-Path $root 'patches/0001-first-sequel-minigames.patch'

if (-not (Test-Path (Join-Path $source '.git'))) {
    throw "PvZ source submodule is missing. Run: git submodule update --init --recursive"
}

$head = git -C $source rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw 'Could not inspect the source checkout.' }
if ($head -ne '325b2229a7225d73870bb69322eefcda3a45bf8d') {
    throw "This patch targets the pinned upstream revision; found $head. Refusing to patch a different source version."
}

git -C $source apply --check $patch
if ($LASTEXITCODE -ne 0) {
    throw 'Patch does not apply cleanly. The source may already be modified; inspect it before continuing.'
}
git -C $source apply $patch
if ($LASTEXITCODE -ne 0) { throw 'Patch application failed.' }
Write-Host 'Patch applied. Open PlantsVsZombies.sln in Visual Studio and build the Windows project.'
