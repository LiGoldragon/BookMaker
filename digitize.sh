#!/bin/bash

# --- Configuration ---
# Set your subscription tier: "free" or "pro"
SUBSCRIPTION_TIER="pro"

# Tier-specific settings
if [ "$SUBSCRIPTION_TIER" = "free" ]; then
    RPM=15
elif [ "$SUBSCRIPTION_TIER" = "pro" ]; then
    RPM=120
else
    echo "Error: Invalid SUBSCRIPTION_TIER set. Please choose 'free' or 'pro'."
    exit 1
fi

# The number of parallel jobs is the requests-per-minute limit
BATCH_SIZE=$RPM
# ---------------------

echo "Running in $SUBSCRIPTION_TIER tier mode ($RPM RPM)."

request_count=0
# Get a list of all jpg files to process
files=(*.jpg)
total_files=${#files[@]}

if [ $total_files -eq 0 ] || [ ! -f "${files[0]}" ]; then
    echo "No .jpg files found."
    exit 0
fi

for f in "${files[@]}"; do
  echo "Digitizing $f..."

  llm -m gemini-1.5-flash \
      --system "You are a professional OCR engine. Output ONLY the raw markdown text. Do not include conversational filler like 'Here is the text'." \
      "Transcribe this image." \
      -a "$f" > "${f%.*}.md" &

  ((request_count++))

  # When a full batch is fired, or we're at the last file
  if (( request_count % BATCH_SIZE == 0 )) || (( request_count == total_files )); then
    echo "Waiting for current batch of $(($request_count % $BATCH_SIZE == 0 ? $BATCH_SIZE : $request_count % $BATCH_SIZE)) jobs to complete..."
    wait
    # If there are more files to process, sleep for a minute
    if (( request_count < total_files )); then
        echo "Batch finished. Sleeping for 60 seconds to respect the $RPM RPM limit..."
        sleep 60
    fi
  fi
done

echo "Done! Combine with: cat *.md > full_book.md"
