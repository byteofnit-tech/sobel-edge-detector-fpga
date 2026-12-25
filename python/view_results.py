import numpy as np
import matplotlib.pyplot as plt

WIDTH = 160
HEIGHT = 120

def load_hex(filename):
    with open(filename, "r") as f:
        vals = [int(line.strip(), 16) for line in f if line.strip()]
    return np.array(vals, dtype=np.uint8).reshape((HEIGHT, WIDTH))

orig = load_hex("input_image.hex")
golden = load_hex("golden_sobel.hex")
verilog = load_hex("verilog_output.hex")

fig, axes = plt.subplots(1, 3, figsize=(12, 4))

axes[0].imshow(orig, cmap="gray", vmin=0, vmax=255)
axes[0].set_title("1. Original Input")
axes[0].axis("off")

axes[1].imshow(golden, cmap="gray", vmin=0, vmax=255)
axes[1].set_title("2. Python Golden Model")
axes[1].axis("off")

axes[2].imshow(verilog, cmap="gray", vmin=0, vmax=255)
axes[2].set_title("3. Verilog RTL Output")
axes[2].axis("off")

plt.tight_layout()
plt.savefig("sobel_comparison.png", dpi=200)
plt.show()
print("Script finished! Saved sobel_comparison.png")