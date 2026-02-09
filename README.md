# BookMaker

A robust, reproducible, and "modern Nix" based tool for digitizing books using Google's Gemini 1.5 Flash model. This project uses OCR to transcribe images of book pages into Markdown text.

## Features
- **Reproducible Environment**: Uses Nix Flakes to ensure the exact same Python version and dependencies are used everywhere.
- **Automated Workflow**: Includes a script to batch process images.
- **Cost-Effective**: Optimized for the Gemini 1.5 Flash Free Tier.

## Prerequisites
- [Nix](https://nixos.org/download.html) (with flakes enabled)
- [Direnv](https://direnv.net/) (optional, but recommended for automatic environment loading)

## Setup

1. **Clone the repository (or navigate to the directory):**
   ```bash
   cd /path/to/BookMaker
   ```

2. **Activate the environment:**
   
   If you use `direnv`:
   ```bash
   direnv allow
   ```
   
   Otherwise, manually enter the Nix shell:
   ```bash
   nix develop
   ```

   The first time you run this, it will set up a local virtual environment (`.venv`), install `llm` and the `llm-gemini` plugin.

3. **Set your Gemini API Key:**
   You need an API key from [Google AI Studio](https://aistudio.google.com/).
   
   Once inside the environment (after `nix develop` or `direnv allow`), run:
   ```bash
   llm keys set gemini
   ```
   Paste your key when prompted.

## Usage

1. **Place your images:**
   Put the `.jpg` files of the book pages you want to digitize into the root of this project folder.

2. **Run the digitization script:**
   ```bash
   ./digitize.sh
   ```
   
   This script will:
   - Iterate through all `.jpg` files.
   - Send each one to Gemini 1.5 Flash for transcription.
   - Save the output as a `.md` file with the same base name.
   - Pause for 4 seconds between requests to respect the free tier rate limits (15 requests/minute).

3. **Combine the output (Optional):**
   To merge all the markdown files into a single book file:
   ```bash
   cat *.md > full_book.md
   ```

## Customization
- **Rate Limits**: Modify `sleep 4` in `digitize.sh` if you have a paid plan or need faster processing.
- **Prompt**: Edit the `--system` or user prompt in `digitize.sh` to refine how the OCR behaves (e.g., to preserve formatting or ignore headers).
