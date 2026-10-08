# Zonetic Installation Guide (Android - Termux)

Follow these steps to configure the **Zonetic** command-line interface on Android. This process uses **Termux** and an automated script for a hassle-free setup.

## 0. Install Termux (Read Carefully)

Do not use the Google Play Store version, as it is outdated.

1.  **Download**: Go to the [Official F-Droid Page](https://f-droid.org).
2.  **Install the APK**: Download the latest version that **DOES NOT** have the "(beta)" tag.
3.  **Open**: Launch Termux and wait for the "Installing bootstrap" process to finish.

## 1. Installation

Zonetic features an automated installer that handles dependencies (Git, Python and a C++ compiler) and sets up the `zon` command for you. There are two ways to run it: **Option A is the recommended one**.

> [!NOTE]
> **Two versions of the installation**
> - **Standard** (no flag): downloads only what you need to use Zonetic.
> - **Full** (`--full` flag): downloads the entire repository, including examples and documentation.
>
> If you are not sure, choose the standard one.

### Option A: Recommended (one command)

Copy and paste **one** of these two commands inside Termux:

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
> - `<( ... )` holds that downloaded script temporarily, as if it were a file. Nothing is saved on your phone.
> - `bash` runs that script, which installs Zonetic for you.
> - `--full` (only in the second command) tells the installer to download the complete repository instead of just the essentials.

### Option B: Manual (not recommended)

> [!WARNING]
> This option is more confusing on a phone because you have to deal with file paths and storage permissions. Use Option A unless you really want to download the script yourself.

If you still prefer it, follow these steps:

1. Download the script [install.sh](https://github.com/alve-dev/zonetic-compiler/blob/main/install_scripts/install.sh) (located at `install_scripts/install.sh` in the repository) with your phone's browser. Remember which folder it is saved in (usually `Downloads`).

2. Open Termux and give it access to your phone's storage:

   ```bash
   termux-setup-storage
   ```

   The usual Android permission window will appear. Accept it.

3. Go to your home folder:

   ```bash
   cd ~/
   ```

   You will now see a new folder called `storage`. Inside it is your phone's storage, and you can move through it like on a normal computer. For example, if the script is in `Downloads`:

   ```bash
   cd storage/downloads
   ```

   *(Use `ls` to list the folders and files if you are not sure where you are.)*

4. Once you are in the folder where `install.sh` is, run **one** of these:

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
> `bash install.sh` runs the code inside the script you just downloaded. Adding `--full` tells the script to download the entire repository (examples and documentation included) instead of only what is needed to use Zonetic.

## 2. Keep Zonetic Updated

To get the latest improvements directly from the source. The installer ensures only stable commits are downloaded:

```bash
zon update
```

## 3. Verify Installation

Test the installation by checking the version:

```bash
zon vw --vers
```

---

## Troubleshooting

**Command not found**
If the terminal does not recognize the command immediately, run:
```bash
hash -r
```

## Uninstallation

To remove the `zon` command and files:

```bash
rm -rf ~/.zonetic
rm $PREFIX/bin/zon
```

---

## Quick Start: REPL Mode

### How to use `zon repl`

1. **Enter the REPL**:
   ```bash
   zon repl
   ```
2. **Execute**: Type `EOF` on a new line or press `Ctrl+D`.