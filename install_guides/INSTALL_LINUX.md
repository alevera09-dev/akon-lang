# Zonetic Installation Guide (Linux)

Follow these steps to configure the Zonetic command-line interface. This process uses a specialized installer to set up the environment and the global command.

## 1. Installation

Zonetic features an automated installer that handles dependencies and configures the system for you. There are two ways to run it: pick the one you prefer.

> [!NOTE]
> **Two versions of the installation**
> - **Standard** (no flag): downloads only what you need to use Zonetic.
> - **Full** (`--full` flag): downloads the entire repository, including logos and examples.
>
> If you are not sure, choose the standard one.

### Option A: Recommended (one command)

Copy and paste **one** of these two commands into your terminal:

**Standard installation:**

```bash
bash <(curl -sSL https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install.sh)
```

**Full installation:**

```bash
bash <(curl -sSL https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install.sh) --full
```

> [!TIP]
> **What does this command do?**
>
> It looks complicated, but it is simple when you split it into parts:
> - `curl -sSL <url>` downloads the installer script from GitHub. The flags make it quiet (`-s`), still show errors if something fails (`-S`), and follow redirects (`-L`).
> - `<( ... )` holds that downloaded script temporarily, as if it were a file. Nothing is saved on your computer.
> - `bash` runs that script, which installs Zonetic for you.
> - `--full` (only in the second command) tells the installer to download the complete repository instead of just the essentials.

### Option B: Manual (download and run)

If you prefer to see the script before running it, do it in two steps:

1. Download the script [install.sh](https://github.com/alve-dev/zonetic-compiler/blob/main/install_scripts/install.sh) (located at `install_scripts/install.sh` in the repository) and save it in a folder of your choice.

2. Open a terminal in that folder and run **one** of these:

   **Standard installation:**

   ```bash
   bash install.sh
   ```

   **Full installation:**

   ```bash
   bash install.sh --full
   ```

> [!TIP]
> **What does this command do?**
>
> `bash install.sh` runs the code inside the script you just downloaded. Adding `--full` tells the script to download the entire repository (logos and examples included) instead of only what is needed to use Zonetic.

## 2. Verify Installation

Test the installation by checking the version and Zonny's status:

```bash
zon vw --vers
```

## 3. Keep Zonetic Updated

You can sync your local compiler with the latest stable version from GitHub without reinstalling. The system will check for the [STABLE] flag before updating:

```bash
zon update
```

---

## Troubleshooting
**Command not found**

If the terminal does not recognize the command immediately, refresh your shell configuration:
```bash
source ~/.bashrc
```

**Uninstallation**

To remove the zon command and source files from your system:

```bash
rm -rf ~/.zonetic
sudo rm /usr/local/bin/zon
```

## Quick Start: REPL Mode

Zonetic features a built-in **REPL** (Interactive Mode) that allows you to write and execute code on the fly.

### How to use `zon repl`

1. **Enter the REPL**:
```bash
alve-dev@Linux:~/$ zon repl
[zon info]: REPL mode. Type 'EOF' or ctrl + d to end.
>> println("Hello World")
>> EOF
Hello World
```
2. **Execute**: Type `EOF` on a new line or press `Ctrl+D` to trigger execution.