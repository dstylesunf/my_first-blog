# BitNet LLM Setup Guide

## Target Machine
- **CPU**: AMD Ryzen 7 9800X3D 8-Core @ 4.70 GHz
- **RAM**: 64 GB
- **OS**: Windows 11 x64

## What is BitNet?

BitNet is Microsoft's inference framework for 1-bit LLMs. Models use only 1.58-bit weights ({-1, 0, +1}), meaning they need a fraction of the memory and run significantly faster on CPU compared to full-precision models. No GPU required.

## Available Models (largest to smallest)

| Model | Params | Memory | HF Repo |
|-------|--------|--------|---------|
| Falcon3-10B-Instruct-1.58bit | 10B | ~2.5 GB | tiiuae/Falcon3-10B-Instruct-1.58bit |
| Llama3-8B-1.58-100B-tokens | 8B | ~2.0 GB | HF1BitLLM/Llama3-8B-1.58-100B-tokens |
| Falcon3-7B-Instruct-1.58bit | 7B | ~1.7 GB | tiiuae/Falcon3-7B-Instruct-1.58bit |
| BitNet-b1.58-2B-4T | 2.4B | ~1.2 GB | microsoft/BitNet-b1.58-2B-4T |

All models fit comfortably in your 64GB RAM.

## Prerequisites

### 1. Visual Studio 2022
Download from: https://visualstudio.microsoft.com/downloads/

During installation, select:
- **Desktop development with C++** workload
- Individual components (check these):
  - C++ Clang Compiler for Windows
  - C++ CMake tools for Windows
  - LLVM toolset (clang)

### 2. Python 3.11+
Download from: https://python.org

During installation, check **"Add Python to PATH"**.

### 3. Conda (recommended)
Download Miniconda from: https://docs.conda.io/en/latest/miniconda.html

### 4. Git
Download from: https://git-scm.com/download/win

## Quick Setup

### Option A: Automated (PowerShell script)

```powershell
# Open PowerShell, navigate to this directory
cd BitNet

# Run with the largest model (Falcon3-10B, default)
.\setup_bitnet_windows.ps1

# Or choose a specific model
.\setup_bitnet_windows.ps1 -Model llama8b
.\setup_bitnet_windows.ps1 -Model bitnet2b
```

### Option B: Manual Setup

```powershell
# 1. Create conda environment
conda create -n bitnet-cpp python=3.11 -y
conda activate bitnet-cpp

# 2. Install dependencies
pip install -r requirements.txt

# 3. Download model + build (choose ONE):

# Largest model - Falcon3 10B Instruct
python setup_env.py --hf-repo tiiuae/Falcon3-10B-Instruct-1.58bit -q i2_s

# OR Llama3 8B
python setup_env.py --hf-repo HF1BitLLM/Llama3-8B-1.58-100B-tokens -q i2_s

# OR Microsoft's official 2B model (smallest, fastest)
python setup_env.py --hf-repo microsoft/BitNet-b1.58-2B-4T -q i2_s
```

## Running Inference

### Interactive Chat
```powershell
python run_inference.py -m models/Falcon3-10B-Instruct-1.58bit/ggml-model-i2_s.gguf -p "You are a helpful assistant" -cnv -t 8
```

### Single Prompt
```powershell
python run_inference.py -m models/Falcon3-10B-Instruct-1.58bit/ggml-model-i2_s.gguf -p "Explain quantum computing" -n 512 -t 8
```

### OpenAI-Compatible API Server
```powershell
python run_inference_server.py -m models/Falcon3-10B-Instruct-1.58bit/ggml-model-i2_s.gguf -t 8
```

### Key Flags
- `-t 8` -- Use all 8 CPU cores (match your Ryzen's core count)
- `-cnv` -- Conversational/chat mode
- `-n 512` -- Max tokens to generate
- `-p "..."` -- System prompt or input prompt

## Expected Performance

On your Ryzen 7 9800X3D (8-core, 4.70 GHz, 96MB 3D V-Cache):

| Model | Expected Speed | RAM Usage |
|-------|---------------|-----------|
| Falcon3-10B | ~10-20 tok/s | ~4-5 GB |
| Llama3-8B | ~15-30 tok/s | ~3-4 GB |
| BitNet 2B | ~30-50 tok/s | ~1.5-2 GB |

The 9800X3D's 96MB 3D V-Cache is particularly beneficial for LLM inference, as weight lookups benefit enormously from cache hits.

## Troubleshooting

### "Clang not found"
Ensure Visual Studio 2022 has the Clang/LLVM components installed. Alternatively, install LLVM directly from https://releases.llvm.org/ and add to PATH.

### "CMake not found"
Install via Visual Studio 2022 components, or download from https://cmake.org/download/.

### Build fails
Check the `logs/` directory for detailed error logs. Common issues:
- Missing Visual Studio C++ workload
- Wrong Clang version (need >= 18)
- Antivirus blocking compilation

### Model download fails
- Ensure you have internet access and ~5-10 GB free disk space
- Try: `pip install --upgrade huggingface-hub` then retry
