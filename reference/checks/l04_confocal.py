"""Lecture IV check (trust level: compiled). Two claims from the 1988 confocal memoir and the 1961 patent.
Claim 1 (sectioning): with a pinhole on BOTH sides ("a pinhole and an objective lens on each side of the
specimen"), light from out-of-focus planes is rejected; remove either pinhole and it is not.
Model: Gaussian-beam paraxial optics. A point imaged from defocus z has a spot of radius w(z)=sqrt(w0^2+(z*NA)^2).
A uniform thin layer at defocus z is illuminated by (a) a focused spot through pinhole 1, or (b) the whole field;
light is collected by (a) pinhole 2 of radius ap (object-space units), or (b) a large detector / camera pixel.
Signals are computed by numerical integration over the layer and compared with the closed form a^2/(a^2+2w^2).
Claim 2 (resolution): "the diffraction patterns of both pinhole apertures are multiplied": the point response
is the product of two Airy patterns, so its central peak is narrower. Computed: FWHM of Airy vs Airy^2."""
import numpy as np
from scipy.special import j1
from scipy.optimize import brentq
out = []
w0, NA, ap = 0.25, 0.5, 0.25          # micrometres; ap = pinhole radius referred to the specimen
def w(z): return np.sqrt(w0**2 + (z*NA)**2)
r = np.linspace(0, 200, 400001); dr = r[1]-r[0]
def layer_signal(z, illum, detect):
    W = w(z)
    I = (np.exp(-r**2/W**2)/(np.pi*W**2)) if illum == "pinhole" else np.full_like(r, 1.0/(np.pi*ap**2))  # field illum: same mean intensity as in-focus spot over the pinhole
    if detect == "pinhole":
        D = ap**2/(ap**2+W**2)*np.exp(-r**2/(ap**2+W**2))      # fraction of a point's light (at radius r) that enters pinhole 2
    else:
        D = np.ones_like(r)                                      # large detector: collects everything
    return float(np.sum(I*D*2*np.pi*r)*dr)
zs = [0, 0.5, 1, 2, 5, 10, 20, 50]
for illum, detect, name in [("pinhole","pinhole","confocal (both pinholes)"), ("pinhole","open","illumination pinhole only"),
                            ("field","pinhole","detection pinhole only"), ("field","open","no pinholes (widefield-like)")]:
    s = [layer_signal(z, illum, detect) for z in zs]
    s0 = s[0]
    out.append(f"{name:32s} relative signal from a uniform layer at z = " + ", ".join(f"{z:g}" for z in zs) + " um:")
    out.append("    " + " ".join(f"{v/s0:.4f}" for v in s))
cf = [ap**2/(ap**2+2*w(z)**2) for z in zs]
num = [layer_signal(z, "pinhole", "pinhole") for z in zs]
out.append("closed form a^2/(a^2+2w^2) vs numeric (confocal): max relative difference %.2e" % max(abs(a-b)/a for a, b in zip(cf, num)))
# fraction of the signal from a 100-um-thick uniform slab that comes from within 1 um of focus
Z = np.linspace(-50, 50, 20001); dz = Z[1]-Z[0]
for illum, detect, name in [("pinhole","pinhole","confocal"), ("field","open","no pinholes")]:
    S = np.array([layer_signal(z, illum, detect) for z in Z[::100]])
    Zc = Z[::100]
    frac = S[np.abs(Zc) <= 1].sum()/S.sum()
    out.append(f"100-um slab, {name:12s}: fraction of detected light from |z| <= 1 um: {frac:.3f}")
# Claim 2
def airy(v): v = np.where(v == 0, 1e-12, v); return (2*j1(v)/v)**2
h1 = brentq(lambda v: airy(np.array([v]))[0]-0.5, 0.1, 3.0)
h2 = brentq(lambda v: airy(np.array([v]))[0]**2-0.5, 0.1, 3.0)
out.append(f"Airy pattern half-maximum at v = {h1:.4f}; product of two Airy patterns: v = {h2:.4f}; FWHM ratio {h2/h1:.4f}")
s = "\n".join(out); print(s); open("l04_confocal_output.txt", "w").write(s + "\n")
