# BitNet Setup Script for Windows
# Target: AMD Ryzen 7 9800X3D, 64GB RAM, Windows x64
# This script sets up BitNet with the largest compatible model (Falcon3-10B-Instruct-1.58bit)
#
# Prerequisites:
#   1. Visual Studio 2022 with C++ Desktop Development workload
#      - Ensure "C++ Clang Compiler for Windows" and "C++ CMake tools" are selected
#   2. Python >= 3.9 (recommend 3.11+)
#   3. Git
#   4. conda (Miniconda or Anaconda)
#
# Usage:
#   Open PowerShell as Administrator, navigate to the BitNet directory, then run:
#   .\setup_bitnet_windows.ps1 [-Model <model_choice>]
#
# Model choices:
#   falcon10b   - Falcon3-10B-Instruct-1.58bit (10B params, ~2.5GB) [DEFAULT - largest]
#   llama8b     - Llama3-8B-1.58-100B-tokens (8B params, ~2GB)
#   falcon7b    - Falcon3-7B-Instruct-1.58bit (7B params, ~1.7GB)
#   bitnet2b    - BitNet-b1.58-2B-4T (2.4B params, ~1.2GB) [Microsoft's official model]

param(
    [ValidateSet("falcon10b", "llama8b", "falcon7b", "bitnet2b")]
    [string]$Model = "falcon10b"
)

$ErrorActionPreference = "Stop"

# Model mapping
$ModelMap = @{
    "falcon10b" = "tiiuae/Falcon3-10B-Instruct-1.58bit"
    "llama8b"   = "HF1BitLLM/Llama3-8B-1.58-100B-tokens"
    "falcon7b"  = "tiiuae/Falcon3-7B-Instruct-1.58bit"
    "bitnet2b"  = "microsoft/BitNet-b1.58-2B-4T"
}

$SelectedModel = $ModelMap[$Model]

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " BitNet Setup - Windows x64 (AMD Ryzen)"    -ForegroundColor Cyan
Write-Host " Model: $SelectedModel"                      -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check prerequisites
Write-Host "[1/6] Checking prerequisites..." -ForegroundColor Yellow

# Check Python
try {
    $pythonVersion = python --version 2>&1
    Write-Host "  Python: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: Python not found. Install Python 3.9+ from https://python.org" -ForegroundColor Red
    exit 1
}

# Check CMake
try {
    $cmakeVersion = cmake --version 2>&1 | Select-Object -First 1
    Write-Host "  CMake: $cmakeVersion" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: CMake not found. Install via Visual Studio 2022 or https://cmake.org" -ForegroundColor Red
    exit 1
}

# Check for clang
try {
    $clangVersion = clang --version 2>&1 | Select-Object -First 1
    Write-Host "  Clang: $clangVersion" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Clang not found in PATH. Will use Visual Studio's ClangCL." -ForegroundColor Yellow
}

# Check conda
try {
    $condaVersion = conda --version 2>&1
    Write-Host "  Conda: $condaVersion" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Conda not found. Will use system Python instead." -ForegroundColor Yellow
}

Write-Host ""

# Step 2: Create conda environment (if conda available)
Write-Host "[2/6] Setting up Python environment..." -ForegroundColor Yellow

$useConda = $null -ne (Get-Command conda -ErrorAction SilentlyContinue)
if ($useConda) {
    Write-Host "  Creating conda environment 'bitnet-cpp'..."
    conda create -n bitnet-cpp python=3.11 -y 2>&1 | Out-Null
    conda activate bitnet-cpp
    Write-Host "  Conda environment activated." -ForegroundColor Green
}

Write-Host ""

# Step 3: Install Python dependencies
Write-Host "[3/6] Installing Python dependencies..." -ForegroundColor Yellow
pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ERROR: Failed to install dependencies." -ForegroundColor Red
    exit 1
}
Write-Host "  Dependencies installed." -ForegroundColor Green
Write-Host ""

# Step 4: Download model and build
Write-Host "[4/6] Setting up environment and downloading model..." -ForegroundColor Yellow
Write-Host "  Model: $SelectedModel"
Write-Host "  Quantization: i2_s (optimized for x86_64)"
Write-Host "  This will download the model, convert to GGUF, and compile BitNet."
Write-Host "  This may take several minutes..."
Write-Host ""

python setup_env.py --hf-repo $SelectedModel -q i2_s
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ERROR: Setup failed. Check logs/ directory for details." -ForegroundColor Red
    exit 1
}
Write-Host "  Build complete!" -ForegroundColor Green
Write-Host ""

# Step 5: Determine the GGUF model path
Write-Host "[5/6] Locating model files..." -ForegroundColor Yellow
$ModelNameMap = @{
    "falcon10b" = "Falcon3-10B-Instruct-1.58bit"
    "llama8b"   = "Llama3-8B-1.58-100B-tokens"
    "falcon7b"  = "Falcon3-7B-Instruct-1.58bit"
    "bitnet2b"  = "BitNet-b1.58-2B-4T"
}
$modelName = $ModelNameMap[$Model]
$ggufPath = "models/$modelName/ggml-model-i2_s.gguf"

if (Test-Path $ggufPath) {
    Write-Host "  Model ready at: $ggufPath" -ForegroundColor Green
} else {
    Write-Host "  WARNING: Expected model at $ggufPath not found. Check logs/ for errors." -ForegroundColor Yellow
}
Write-Host ""

# Step 6: Print usage instructions
Write-Host "[6/6] Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " HOW TO RUN INFERENCE" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Interactive chat:" -ForegroundColor White
Write-Host "  python run_inference.py -m $ggufPath -p 'You are a helpful assistant' -cnv -t 8" -ForegroundColor Yellow
Write-Host ""
Write-Host "Single prompt:" -ForegroundColor White
Write-Host "  python run_inference.py -m $ggufPath -p 'Explain quantum computing in simple terms' -n 512 -t 8" -ForegroundColor Yellow
Write-Host ""
Write-Host "OpenAI-compatible server:" -ForegroundColor White
Write-Host "  python run_inference_server.py -m $ggufPath -t 8" -ForegroundColor Yellow
Write-Host ""
Write-Host "Notes:" -ForegroundColor White
Write-Host "  -t 8  = use all 8 cores of your Ryzen 9800X3D"
Write-Host "  -cnv  = conversational/chat mode"
Write-Host "  -n    = max tokens to generate"
Write-Host ""
Write-Host "Your Ryzen 9800X3D with 64GB RAM should achieve excellent performance." -ForegroundColor Green
Write-Host "Expected: ~10-20 tokens/sec for 10B model, ~15-30 tokens/sec for 8B model." -ForegroundColor Green
