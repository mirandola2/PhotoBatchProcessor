#!/bin/bash

# Ask user for source directory
if source_dir=$(osascript -e 'POSIX path of (choose folder with prompt "Select the source folder containing images:")'); then
    echo "🗂️ Source folder: $source_dir"
else
    echo "Cancelled source folder selection."
    exit 1
fi

# Ask user for output directory
if output_dir=$(osascript -e 'POSIX path of (choose folder with prompt "Select or create the output folder:")'); then
    echo "📁 Output folder: $output_dir"
else
    echo "Cancelled output folder selection."
    exit 1
fi

# Configurable settings
WIDTH=2000               # Target width in pixels
QUALITY=80               # JPEG compression quality (70–85 is typical)
DPI=300                 # Optional, relevant only for printing

# Create output directory if it doesn't exist (in case user picked non-existing folder path)
mkdir -p "$output_dir"

echo "🧰 Starting batch conversion..."
echo "     ♻️ Source folder:   $source_dir"
echo "     ⚗️ Output folder:   $output_dir"
echo "     📏 Target width:    $WIDTH px"
echo "     ✨ JPEG quality:    $QUALITY"

cd "$source_dir" || { echo "Source folder not found!"; exit 1; }

count=0
shopt -s nullglob nocaseglob  # To handle case insensitive and no match gracefully

for x in *.{jpg,png}; do
    [ -e "$x" ] || continue  # Skip if no files found

    filename=$(printf "%04d.jpg" "$count")
    echo "🚧 [$count] Processing '$x'..."

    # Get original file size in bytes (macOS compatible)
    orig_size=$(stat -f%z "$x")

    # Process and save using ImageMagick
    magick "$x" \	
        -resize "${WIDTH}" \
        -density "$DPI" \
        -quality "$QUALITY" \
        "$output_dir/$filename"

    if [ $? -eq 0 ]; then
        new_size=$(stat -f%z "$output_dir/$filename")

        if [ "$orig_size" -gt 0 ]; then
            saved=$(( (orig_size - new_size) * 100 / orig_size ))
        else
            saved=0
        fi

        echo "     ✅ Saved as $output_dir/$filename. Saved ${saved}% memory."
    else
        echo "     ❌ Error processing $x"
    fi

    count=$((count + 1))
done

echo "🎉 Done! $count images processed."
