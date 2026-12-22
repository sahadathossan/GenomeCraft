# GenomeCraft v1.0.1 (macOS)

Microbial genome pipeline for Mac.From raw Illumina reads to a filtered, quality-checked and annotated assembly, in one window:

FastQC → Trimmomatic → FastQC → SPAdes → contig filter → QUAST → MultiQC → Bakta

You can change every important setting, switch steps on or off, follow the live log and stop a run. The app installs and updates its own copy of all the analysis tools, so you don't need conda, Homebrew or the Terminal. Each run also writes a draft methods paragraph with the exact tool versions and parameters, ready for your paper.

> Developed by Sahadat Hossan. Found this useful? Please consider listing me as an author, or acknowledging the work, in anything you publish.
> Queries & donations: [sahadathossn007@gmail.com](mailto:sahadathossn007@gmail.com)

---

## Download and install (no Terminal needed) (M1 or newer chip)

The ready-made app is already built for you. You do not need to build anything.

### 1. Download the installer

Download `GenomeCraft-1.0.1.dmg` from the `dist` folder of this repository (or from the Releases page, if it is listed there).

On GitHub: open the `dist` folder → click `GenomeCraft-1.0.1.dmg` → click Download (the ↓ button at the top right of the file view).

### 2. Check that your Mac matches

| Requirement | How to check |
|---|---|
| Apple Silicon Mac (M1, M2, M3, M4 or newer) | Apple menu  → About This Mac → Chip should say "Apple M…" |
| macOS 12 Monterey or newer | Same window, macOS line |
| About 10 GB free disk space (plus space for results and the Bakta database) | Apple menu → System Settings → General → Storage |
| 16 GB memory recommended (SPAdes uses 8–16 GB for a bacterial genome) | About This Mac → Memory |
| Internet connection for the first start | |

The `.dmg` only runs on the processor type it was built on. If you have an Intel Mac ("Processor: Intel…"), build the app yourself with the steps in [Building the app yourself](#building-the-app-yourself-optional), which takes about 10 minutes.

### 3. Install

1. Double-click `GenomeCraft-1.0.1.dmg` in your Downloads folder. A window opens with GenomeCraft on the left and the Applications folder on the right.
2. Drag GenomeCraft onto the Applications folder.
3. Eject the disk image (click ⏏ next to "GenomeCraft" in the Finder sidebar). You can delete the `.dmg` afterwards.

### 4. Open it the first time

GenomeCraft is free and not registered with Apple, so macOS asks for confirmation the first time:

1. Open the Applications folder, right-click (or Control-click) GenomeCraft and choose Open.
2. Click Open in the message that appears. You only need to do this once.

If macOS only offers Move to Trash or Done: click Done, then go to System Settings → Privacy & Security, scroll down to the message about GenomeCraft and click Open Anyway, then enter your password.

### 5. Let it install its analysis tools (once)

On the first start GenomeCraft asks "Install the analysis tools?" Click Yes.

It downloads FastQC, Trimmomatic, SPAdes, QUAST, Bakta and MultiQC into its own folder (about 5–6 GB, 10–30 minutes). Progress is shown in the log at the bottom. On Apple Silicon macOS may ask for your password to install Rosetta 2, which QUAST and Bakta need. When the badge at the bottom left turns green (All tools ready), you are done.

### 6. Download the Bakta database (once, for annotation)

Go to the Annotation page → choose Light (1.5 GB download, about 4 GB unpacked) or Full (about 40 GB, better annotation) → click Download database….

### 7. Run your first sample

1. Run setup page: click Browse… next to Forward reads (R1). The R2 file and the sample name are filled in for you.
2. Choose an output folder, the number of CPU threads and the memory limit.
3. Check each step's page. The defaults are the usual settings for a bacterial isolate.
4. Click ▶ Run pipeline. When it finishes, click Results folder to open the results.

### Updating to a newer version

Download the new `.dmg` and drag GenomeCraft to Applications again, choosing Replace. Your installed tools, settings and Bakta database are kept.

### Uninstalling

Drag GenomeCraft from Applications to the Trash. To also delete its tools (5–6 GB), open Finder → Go → Go to Folder…, type `~/Library/GenomeCraft` and move that folder to the Trash. Your results and the Bakta database are wherever you saved them.

---

## Tools & updates

All tool management is on the Tools & updates page:

| Button | What it does |
|---|---|
| Install tools | Downloads and installs all the tools. Shown only until they're installed. |
| Check for updates | Compares your versions with the newest on bioconda. The app also checks once a week on its own and notifies you. |
| Update all | Installs the updates, records the old and new versions, and tests that every tool still starts. If an update fails, the previous versions stay installed. |
| Repair (reinstall) | Reinstalls everything, in case a tool stops working. |
| More… → Free up space | Deletes downloaded package files after installing or updating (often 1–2 GB). |
| More… → Remove all tools | Deletes the app's copy of the tools. Your results and the Bakta database are kept. |

The Version history box lists every version change with its date. The same history is saved in `tool_history.tsv`.

Updates and your paper: an update changes the tool versions for future runs only. Every run saves the versions it used in `tool_versions.json` and `methods.txt`. To keep all isolates in one study comparable, finish analysing them before you update.

How it works: the app downloads micromamba, a single small package-manager program, and uses it to install the tools from bioconda into
`~/Library/GenomeCraft/` (a folder without spaces in its name, because some tools, such as QUAST, cannot run from one that has spaces). This copy is separate from any conda you may have. On Apple Silicon, QUAST and Bakta use Intel builds that run through Rosetta 2, because some of their dependencies have no ARM build for macOS. The app installs Rosetta for you if it's needed, and macOS will ask for your password.

To use your own copies of the tools instead, list their folders under Tools & updates → Use other copies of the tools.

## Using it

The app follows your Mac's light or dark mode. To choose one yourself, use View → Appearance.

1. Run setup: enter the sample name, choose R1 (R2 and the sample name are filled in automatically), the output folder, threads and memory.
2. Check or adjust each step's page. The defaults are the usual settings for a bacterial isolate (Trimmomatic SLIDINGWINDOW:4:20 MINLEN:50, SPAdes `--isolate`).
3. Click ▶ Run pipeline. The step labels turn blue while a step runs, green when it finishes, and red if it fails.

Toolbar: Preview commands shows the exact shell commands, Methods text gives a draft methods paragraph with references, and Open/Save settings lets you reuse settings for other isolates.

## SPAdes modes

All 13 SPAdes assembly modes can be chosen under Assembly → Mode:

| Group | Modes |
|---|---|
| Isolates | Isolate (`--isolate`, recommended for bacteria), Standard (with read error correction), Careful (`--careful`), Single-cell (`--sc`), plasmidSPAdes (`--plasmid`) |
| Metagenomes | metaSPAdes (`--meta`), metaplasmidSPAdes, metaviralSPAdes, biosyntheticSPAdes (`--bio`) |
| RNA and viruses | rnaSPAdes (`--rna`), rnaviralSPAdes, coronaSPAdes (`--corona`), Sewage (`--sewage`) |

The app applies each mode's rules for you:
- Metagenome modes: no coverage cutoff and no unpaired reads, and Bakta runs with `--meta`.
- RNA mode: the assembly is taken from `transcripts.fasta`.
- coronaSPAdes: the assembly is taken from `gene_clusters.fasta`, the viral genome, when it is found.
- Plasmid and viral modes: if nothing is found, the app says so clearly.

Bakta is designed for bacteria, so switch Annotation off for RNA, viral and sewage runs.

MultiQC runs before Bakta, so the MultiQC report covers FastQC, Trimmomatic and QUAST. Bakta's own summary is in `07_bakta/<sample>.txt`.

## Results

`<output folder>/<sample>/`

| Folder / file | Contents |
|---|---|
| `01_fastqc_raw/`, `03_fastqc_trimmed/` | FastQC HTML reports |
| `02_trimmed/` | Trimmed paired and unpaired reads |
| `04_spades/` | Full SPAdes output |
| `05_assembly/<sample>_contigs.fasta` | Final filtered assembly (used by QUAST and Bakta) |
| `06_quast/report.html` | Assembly statistics |
| `07_bakta/` | Annotation: GFF3, GenBank, EMBL, proteins (FAA) and a genome plot |
| `08_multiqc/<sample>_multiqc_report.html` | Combined QC report |
| `methods.txt`, `tool_versions.json` | Draft methods paragraph, and the exact versions used |
| `commands.sh`, `run_config.json`, `logs/` | Exact commands, settings, and the full log of each step |

## Building the app yourself (optional) (For Intel Macs)

Only needed if you change the code, or have an Intel Mac. Everyone else should use the ready-made `.dmg` above.

1. Open Terminal (Applications → Utilities → Terminal).
2. Run these commands, assuming you unzipped the source into Downloads:

   ```bash
   cd ~/Downloads/GenomeCraft
   bash build_dmg.sh
   ```

3. The first build takes 5–10 minutes (later builds 1–2 minutes). If you don't have conda, the script downloads a private copy of Miniforge just for building. When macOS asks "Terminal wants to control Finder", click OK: this arranges the installer window. If you click Don't Allow, the `.dmg` still works but opens as a plain window. For the custom disk icon, the Xcode command line tools are needed (`xcode-select --install`).
4. When it finishes, Finder opens the result:

   | File | What it is |
   |---|---|
   | `dist/GenomeCraft-1.0.1.dmg` | The installer to share. This is the file to upload |
   | `build/dist/GenomeCraft.app` | The app on its own (`cp -R build/dist/GenomeCraft.app /Applications/`) |

The app runs on the same processor type as the Mac that built it (Apple Silicon or Intel), and on the same or a newer macOS version. To run from source without building, use `bash setup.sh`.

## Windows and Linux

GenomeCraft for Windows 10/11 is a separate download, GenomeCraft v1.0.1 (Windows).zip, with its own README covering WSL and installation. On Ubuntu or Debian Linux, unzip that package and run `bash linux/install_in_wsl.sh`, then start GenomeCraft from the app menu or with `genomecraft`.

GenomeCraft v1.0.1 · Developed by Sahadat Hossan · [sahadathossn007@gmail.com](mailto:sahadathossn007@gmail.com)