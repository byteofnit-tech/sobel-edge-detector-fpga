import numpy as np

# ==========================================
# 1. HARDWARE PARAMETERS (Matches Verilog)
# ==========================================
WIDTH = 160       # Fits easily in Basys 3 BRAM (scales 4x to 640x480 VGA)
HEIGHT = 120
THRESHOLD = 100   # Edge detection threshold (0-255)

# ==========================================
# 2. GENERATE TEST IMAGE (8-bit Grayscale)
# ==========================================
# Creates a crisp geometric test pattern (white box + diagonal line on dark background)
img = np.zeros((HEIGHT, WIDTH), dtype=np.uint8)
img[30:90, 40:120] = 200  # Bright rectangle

for i in range(20, 100):
    img[i, i + 20] = 255  # Bright diagonal line
    img[i, i + 21] = 255

# ==========================================
# 3. BIT-ACCURATE SOBEL HARDWARE MODEL
# ==========================================
# Matches 3x3 sliding window + Manhattan magnitude |Gx| + |Gy|
sobel_out = np.zeros((HEIGHT, WIDTH), dtype=np.uint8)

for r in range(1, HEIGHT - 1):
    for c in range(1, WIDTH - 1):
        # Extract 3x3 pixel window as signed integers
        p00 = int(img[r - 1, c - 1])
        p01 = int(img[r - 1, c    ])
        p02 = int(img[r - 1, c + 1])

        p10 = int(img[r,     c - 1])
        p12 = int(img[r,     c + 1])

        p20 = int(img[r + 1, c - 1])
        p21 = int(img[r + 1, c    ])
        p22 = int(img[r + 1, c + 1])

        # Stage 1 & 2: Compute Horizontal (Gx) and Vertical (Gy) Gradients
        # Hardware uses bit-shifts (<< 1) instead of multipliers
        gx = (p02 + (p12 << 1) + p22) - (p00 + (p10 << 1) + p20)
        gy = (p20 + (p21 << 1) + p22) - (p00 + (p01 << 1) + p02)

        # Stage 3: Manhattan Gradient Magnitude (No sqrt needed in hardware)
        mag = abs(gx) + abs(gy)

        # Stage 4: Saturate to 8-bit [0, 255] (or apply binary threshold)
        mag_clamped = 255 if mag > 255 else mag
        sobel_out[r, c] = 255 if mag_clamped >= THRESHOLD else 0

# ==========================================
# 4. EXPORT HEX FILES FOR VIVADO / VERILOG
# ==========================================
with open("input_image.hex", "w") as f_in:
    for val in img.flatten():
        f_in.write(f"{val:02X}\n")

with open("golden_sobel.hex", "w") as f_out:
    for val in sobel_out.flatten():
        f_out.write(f"{val:02X}\n")

print(f"Done! Generated input_image.hex and golden_sobel.hex ({WIDTH}x{HEIGHT} = {WIDTH*HEIGHT} pixels).")