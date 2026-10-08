# Zonetic Installation Guide (Windows)

Follow these steps to configure the Zonetic CLI on Windows. This process includes setting up the C++ compiler and using a PowerShell script to automate the environment.

## 1. Critical Prerequisite: C++ Compiler (g++)

Zonetic requires a C++ compiler to function. Windows does not include one by default. **Follow these two steps exactly:**

1. **Install MSYS2:** Open PowerShell as **Administrator** and run:
```powershell
winget install --id MSYS2.MSYS2 --exact
```

2. **Install GCC:** Search for "**MSYS2 MSYS**" in your Start Menu, open it, and paste this command:
```bash
pacman -S mingw-w64-ucrt-x86_64-gcc
```
*(Type 'Y' and press Enter when prompted to confirm).*

## 2. Installation

Once the compiler is installed, you can run the Zonetic installer. It will set up Zonetic in `~/.zonetic` and configure the global `zon` command. There are two ways to run it: pick the one you prefer.

> [!NOTE]
> **Two versions of the installation**
> - **Standard** (no flag): downloads only what you need to use Zonetic.
> - **Full** (`-Full` flag): downloads the entire repository, including `examples/` and `docs/`.
>
> If you are not sure, choose the standard one.

### Option A: Recommended (one command)

Open **PowerShell** and paste **one** of these two commands:

**Standard installation:**

```powershell
irm https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install_windows.ps1 | iex
```

**Full installation:**

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install_windows.ps1))) -Full
```

> [!TIP]
> **What do these commands do?**
>
> **Standard:** `irm` (short for `Invoke-RestMethod`) downloads the installer script from GitHub as text. The `|` passes that text to `iex` (short for `Invoke-Expression`), which runs it right away. Nothing is saved on your computer.
>
> **Full:** `iex` cannot receive options like `-Full`, so this command takes a few more steps. `irm` downloads the script, `[scriptblock]::Create(...)` turns that text into a block of code that PowerShell can run, `&` runs it, and `-Full` is handed to the script as an option so it downloads the complete repository.

### Option B: Manual (download and run)

If you prefer to see the script before running it, do it in two steps:

1. Download the script [install_windows.ps1](https://github.com/alve-dev/zonetic-compiler/blob/main/install_scripts/install_windows.ps1) (located at `install_scripts/install_windows.ps1` in the repository) and save it in a folder of your choice.

2. Open **PowerShell** in that folder and run **one** of these:

   **Standard installation:**

   ```powershell
   .\install_windows.ps1
   ```

   **Full installation:**

   ```powershell
   .\install_windows.ps1 -Full
   ```

> [!TIP]
> **What does this command do?**
>
> `.\install_windows.ps1` runs the code inside the script you just downloaded (the `.\` means "in this folder"). Adding `-Full` tells the script to download the entire repository (`examples/` and `docs/` included) instead of only what is needed to use Zonetic.

> [!IMPORTANT]
> **Restart your Terminal:** Windows needs a fresh session to recognize the new "Path" variables. Close and reopen PowerShell or CMD after installation.

---

## Troubleshooting

### 'g++' is not recognized
If you installed MSYS2 but the installer still can't find `g++`, make sure you ran the `pacman` command in Step 1, and that `C:\msys64\ucrt64\bin` is in your Environment Variables Path. Then restart PowerShell and run the installer again.

### Script Execution Error
If Windows blocks the installer (this can happen with Option B), run this command once to allow local scripts, then try the installation again:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 'zon' is not recognized
1. **Restart PowerShell:** This is mandatory.
2. **Manual Check:** Ensure `$HOME\.zonetic\.zonc\scripts` is in your Environment Variables Path.

---

## Quick Start

* **Verify Version:** `zon vw --vers`
* **Update Zonetic:** `zon update`
* **REPL Mode:** `zon repl` (Type `EOF` on a new line to execute).

```powershell
>> print("Zonetic is alive!")
>> EOF
```