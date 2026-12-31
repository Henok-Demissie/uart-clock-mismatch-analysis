import matplotlib.pyplot as plt

mismatch = [1, 2, 3, 4, 4.5, 4.75, 4.875, 5, 5.5, 5.75, 6]
success_rate = [100, 100, 100, 100, 100, 100, 100, 100, 100, 50, 50]

plt.figure(figsize=(10, 6))
plt.plot(mismatch, success_rate, marker='o', linewidth=2)

plt.title("UART Receiver Reliability Under Clock Mismatch")
plt.xlabel("RX Clock Mismatch (%)")
plt.ylabel("Successful Byte Reception (%)")
plt.ylim(0, 110)
plt.grid(True, linestyle='--', alpha=0.6)

plt.annotate(
    "Observed failure begins",
    xy=(5.75, 50),
    xytext=(4.2, 30),
    arrowprops=dict(arrowstyle="->")
)

plt.tight_layout()
plt.savefig("results/uart_clock_mismatch.png", dpi=300)
plt.show()
