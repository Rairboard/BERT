"""Step 1: send bits through a noisy channel and measure the bit error rate (BER)."""
import math
import numpy as np
import matplotlib.pyplot as plt


#random number generator
rng = np.random.default_rng(seed=1)

# returns n random values from a bell curve centered at 0. sigma is the standard deviation, so a bigger sigma means more noise.
def gaussian_noise(n, sigma):
    # Later: replace this with a sum of uniform random numbers (central limit theorem)
    # return rng.normal(0.0, sigma, n)
    return np.sum(rng.uniform(-sigma, sigma, (12, n))) / 2 - 3 * sigma

#configuration:
#eb: energy per bit
#n0: noise level
#ebn0: Eb/N0 (ratio of bit energy to noise level)
#ebn0_db: Eb/N0 in dB (ratio of bit energy to noise level in decibels)

# Using dB = 10 * log10(ratio), where ratio here is Eb/N0 (ebn0) and dB is ebn0_db
# ebn0 = 10 ** (ebn0_db / 10) converts from dB to linear scale

def measure_ber(ebn0_db, n_bits=1_000_000):
    ebn0 = 10 ** (ebn0_db / 10)
    sigma = math.sqrt(1 / (2 * ebn0))              # noise level for bit energy = 1

    bits = rng.integers(0, 2, n_bits)              # random 0s and 1s
    sent = 2 * bits - 1                            # map 0 -> -1, 1 -> +1
    received = sent + gaussian_noise(n_bits, sigma)
    decided = (received > 0).astype(int)           # pick the more likely bit

    return np.mean(decided != bits)


def theory_ber(ebn0_db):
    return 0.5 * math.erfc(math.sqrt(10 ** (ebn0_db / 10)))


snrs = range(0, 10)
measured = [measure_ber(s) for s in snrs]
theory = [theory_ber(s) for s in snrs]

print("Eb/N0 (dB)   measured     theory")
for s, m, t in zip(snrs, measured, theory):
    print(f"{s:>6}      {m:.2e}    {t:.2e}")

plt.semilogy(snrs, theory, label="theory")
plt.semilogy(snrs, measured, "o", label="measured")
plt.xlabel("Eb/N0 (dB)")
plt.ylabel("Bit error rate")
plt.grid(True, which="both")
plt.legend()
plt.savefig("ber.png", dpi=150)
