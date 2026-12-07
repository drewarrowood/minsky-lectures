# Lecture IV. One Point at a Time

*The confocal scanning microscope, 1955–1957: an instrument built to map the brain, patented, demonstrated, admired, and not copied for decades, and what its failure to catch on taught me about presentation.*

**What this lecture establishes.** It's the one lecture about a thing I made that works exactly as I said it would, so the theorem-first entry is a pair of claims from optics that tonight's check computes.

*Claim 1, sectioning.* The class is a uniform, thin, light-scattering layer at a distance z from the focal plane, in a simple model of paraxial optics. The predicate is *the instrument's signal from the layer falls off as z grows*. The bound: with a pinhole on *both* sides of the specimen, the signal falls as a²/(a² + 2w(z)²), where a is the pinhole radius and w(z) the spot radius at defocus z. That's about 1/z² far from focus. With either pinhole removed, or both, the signal doesn't fall at all. (a) Compiled, by numerical integration, which agrees with the closed form to a part in a million. For a 100-micrometre-thick uniform specimen, the model says 72 percent of the confocal signal comes from within one micrometre of the focal plane, against 2.5 percent without pinholes.

*Claim 2, resolution.* The memoir says that "the diffraction patterns of both pinhole apertures are multiplied coherently: the central peak is sharpened and the resolution is increased." (a) Compiled: the full width at half maximum of the square of an Airy pattern is 0.718 times that of the Airy pattern itself.

(b) Neither claim is a theorem of mine. They're textbook optics in a simplified model, and the check is there to show that the words in the memoir and the patent mean what they say. What's mine is the instrument, and what this lecture is about is why a good instrument went unused.

## Why a mathematician built a microscope

The 1988 memoir begins with my father: "The story actually begins in childhood, for my father was an ophthalmologist and our home was simply full of lenses, prisms, and diaphragms. I took all his instruments apart, and he quietly put them together again."

(b) I'd like that sentence on the record as the best description of how engineers are made. You take it apart. Someone patient puts it back. Eventually you can put it back yourself, and then you start putting it back differently.

Then Harvard, in a laboratory course in which "a student had to reproduce great physics experiments of the past. To ink a zone plate onto glass and see it focus on a screen; to watch a central fringe emerge as the lengths of two paths become the same; to measure those lengths to the millionth part with nothing but mirrors and beams of light; I had never seen any things so strange."

And then the reason. It's the same reason as the SNARC and the dissertation. I wanted to know how brains learn, and I'd concluded that you couldn't guess what a circuit does unless you knew how it was wired. The memoir puts it in terms that are now fashionable: "Then you could attempt some of what is now called "reverse engineering" -- to guess what those circuit's components do from knowing both what the circuits do and how their parts are connected. But I was horrified to learn that even those connection schemes had never been properly mapped at all."

Why not? Because of how neurons are stained. In 2011 I put it this way: "if you take a slide of a piece of nervous system and stain it so that all the neurons turn black, then the whole slide is black, and you can’t see anything." The Golgi stain gets around that by picking out a few cells at random and staining them completely, so you get "very good portraits of what an individual neuron was, but you could never get any picture of how they were all connected with each other".

The memoir names the real enemy, and it isn't darkness: "This is not merely a problem of opacity because, if you put enough light in, some will come out. The serious problem is scattering. Unless you can confine each view to a thin enough plane, nothing comes out but a meaningless blur. Too little signal compared to the noise: the problem kept frustrating me."

(b) That's a precise statement of the problem, and it's worth seeing why it's precise. Opacity is a problem about the *amount* of light. Scattering is a problem about *where the light came from*. A thick, densely stained specimen sends plenty of light to your eye, but almost none of it comes from the point you're looking at. Most of it comes from above and below, blurred. More light doesn't help, because it brings more blur in the same proportion. You need a way to tell the light from one point apart from all the rest.

## Never let it in

Here's the idea, in the memoir's words, and I think it's the most elegant thing I ever thought of:

"One day it occurred to me that the way to avoid all that scattered light was to never allow any unnecessary light to enter in the first place."

An ordinary microscope floods the specimen with light from a condenser and then forms an image of everything at once. Every point of the image gets light from its own specimen point, plus light scattered in from everywhere else. So instead: "Most of those extra rays would be gone if we could illuminate only one specimen point at a time. There is no way to eliminate every possible such ray, because of multiple scattering, but it is easy to remove all rays not initially aimed at the focal point; just use a second microscope (instead of a condenser lens) to image a pinhole aperture on a single point of the specimen."

That's the first pinhole. It puts light only where you're looking, focused to a point. Above and below the focal plane the cone of light spreads out, so out-of-focus layers are lit, but dimly, over a wide area. "This reduces the amount of light in the specimen by orders of magnitude without reducing the focal brightness at all."

Then the second pinhole: "Still, some of the initially focused light will be scattered by out- of-focus specimen points onto other points in the image plane. But we can reject those rays, as well, by placing a second pinhole aperture in the image plane that lies beyond the exit side of the objective lens. We end up with an elegant, symmetrical geometry: a pinhole and an objective lens on each side of the specimen."

The second pinhole sits where the image of the focal point falls. Light from the focal point is focused onto it and goes through. Light from points above or below is out of focus at the pinhole, spread over a disk much larger than the hole, and most of it is blocked.

And then the bonus: "This brings an extra premium because the diffraction patterns of both pinhole apertures are multiplied coherently: the central peak is sharpened and the resolution is increased. (One can think of the lenses on both sides of the microscope combining, in effect, to form a single, larger lens, thus increasing the difference in light path lengths for point-pairs in the object plane.)"

The price is that you see one point at a time. "This is why a confocal microscope must scan the specimen, point by point and that can take a long time because we must add all the time intervals it takes to collect enough light to measure each image point."

(b) I want to pause on the structure of this invention, because it's the same structure as the heuristics in "Steps", and I didn't see that until tonight. The confocal microscope is a search that discards. Of all the rays that could reach the detector, it admits only those that pass through two points, the illumination pinhole and the detection pinhole, and the only rays that pass through both are the ones that went through the focal point in between. Everything else is thrown away. In 1989 I told Norberg that in AI, "Generally, discarding was more important." The microscope is the same principle in glass. It gets a better image by refusing almost all of the light.

## The check: why both pinholes

`reference/checks/lisp/l04_confocal.lisp`, output `l04_confocal_lisp_output.txt`, ported from `reference/checks/l04_confocal.py` (output `l04_confocal_output.txt`); every line of the two outputs is the same. **Trust level: compiled.**

The model is the simplest one that has the right geometry: paraxial optics with Gaussian beams. A point at defocus z is imaged as a spot of radius w(z) = √(w₀² + (z·NA)²), with w₀ = 0.25 micrometre and NA = 0.5. The pinhole radius, referred back to the specimen, is a = 0.25 micrometre. The specimen is a uniform, thin, scattering layer at defocus z. I ask how much light from that layer reaches the detector, for four instruments: both pinholes, the illumination pinhole only, the detection pinhole only, and neither. Here's the whole instrument in Lisp. It's one function, and the two pinholes are its two keyword choices:

```lisp
(defun w (z) (sqrt (+ (expt *w0* 2) (expt (* z *na*) 2))))

(defun layer-signal (z illum detect)
  (let* ((big-w (w z)) (ww (* big-w big-w)) (aa (* *ap* *ap*))
         (step (/ 200d0 400000)) (sum 0d0))
    (dotimes (i 400001)
      (let* ((r (* i step))
             (illum-value (if (eq illum :pinhole)
                              (/ (exp (- (/ (* r r) ww))) (* pi ww))
                              (/ 1d0 (* pi aa))))      ; field: same mean intensity over the pinhole
             (collect (if (eq detect :pinhole)
                          (* (/ aa (+ aa ww)) (exp (- (/ (* r r) (+ aa ww)))))
                          1d0)))                       ; large detector: everything
        (incf sum (* illum-value collect 2 pi r))))
    (* sum step)))
```

Let me talk it through, because each line is a piece of optics. `w` is the spot radius at defocus z: it starts at w₀ and grows linearly with z once you're well out of focus, which is the cone of light. The loop cuts the layer into 400,001 thin rings, from the axis out to 200 micrometres, and for each ring at radius `r` asks two questions. How much light falls here? With an illumination pinhole, a Gaussian spot of radius `w`; without one, the whole field is lit evenly. And how much of the light scattered from here gets through to the detector? With a detection pinhole, the blurred image of this point overlaps the pinhole by a Gaussian factor; without one, a big detector takes everything, and the answer is 1. Multiply the two, multiply by the ring's area, 2πr times its width, and add. That's all an instrument is, to a uniform layer: a product of two functions, integrated.

Now you can see the result before it comes out. If either factor is the constant one, the integral of the other over the whole plane doesn't depend on z, because spreading a fixed amount of light over a bigger disk doesn't change the total. Only the product of two spreading Gaussians shrinks. Here's the output, normalized to the in-focus layer:

```
confocal (both pinholes)         relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 0.6000 0.2727 0.0857 0.0148 0.0037 0.0009 0.0001
illumination pinhole only        relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
detection pinhole only           relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
no pinholes (widefield-like)     relative signal from a uniform layer at z = 0, 0.5, 1, 2, 5, 10, 20, 50 um:
    1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000
```

The confocal row has a closed form, a²/(a² + 2w²) as a fraction of the in-focus value, and with these numbers it's a rational function of z. Lean evaluates it exactly, in rationals, and proves it falls with defocus; this is from `reference/checks/lean/l04_confocal.lean`:

```lean
/-- Relative confocal signal (exact rational). -/
def rel (z : ℚ) : ℚ := (3 / 16) / (3 / 16 + z ^ 2 / 2)

theorem table :
    [0, 1/2, 1, 2, 5, 10, 20, 50].map rel =
      [1, 3/5, 3/11, 3/35, 3/203, 3/803, 3/3203, 3/20003] := by
  simp only [List.map, rel]; norm_num

/-- (a) Farther from focus, less signal. -/
theorem rel_antitone (z₁ z₂ : ℝ) (h0 : 0 ≤ z₁) (h : z₁ ≤ z₂) :
    (3 / 16) / (3 / 16 + z₂ ^ 2 / 2) ≤ (3 / 16 : ℝ) / (3 / 16 + z₁ ^ 2 / 2) := by
  apply div_le_div_of_nonneg_left (by norm_num) (by positivity)
  nlinarith
```

Both are **proved**, by the kernel, no `sorry`: the first is exact arithmetic on eight values, and the second holds for every pair of real depths. Look at the numbers: 3/5 is the 0.6000 in the table, 3/11 is 0.2727, 3/35 is 0.0857. The numerical integral and the fractions agree, which is a check on my integration code that I didn't have to do by hand. What Lean doesn't say is that the model is right; it's the same Gaussian model, made exact.

(a) With both pinholes, a layer 5 micrometres out of focus contributes 1.5 percent as much as the in-focus layer, and a layer 50 micrometres away contributes a hundredth of a percent. With *one* pinhole, either one, a uniform layer contributes the same at every depth. That's not what I expected before I ran it, and I'm going to tell you why it's right, because it's the most important thing in the lecture.

With only the illumination pinhole, the light at an out-of-focus layer is spread over a larger disk and is dimmer per unit area, but the *total* light falling on the layer is the same, and a big detector collects all of what it scatters. Spreading doesn't reduce the total. With only the detection pinhole and the whole field lit, each point of an out-of-focus layer sends a blurred disk of light to the pinhole plane, and only a small fraction gets through. But there are proportionately more of those points within reach, and for a uniform layer the two effects cancel exactly: the integral over the layer of the fraction passed is πa², whatever the defocus. You only get rejection when the spreading happens *twice*: once in the light going in, once in the light coming out. Then the signal goes as the overlap of two spreading cones, and that falls off as 1/z².

(b) So the "elegant, symmetrical geometry" of the memoir isn't just elegant. It's necessary. Half of it does nothing for a uniform specimen. I wrote in 1988 that the symmetrical geometry "brings an extra premium" in resolution, as if the second pinhole were mainly about sharpness. The check says the second pinhole is what makes the instrument section at all, for a specimen like a brain, which is everywhere full of stuff. I think that's a sharper statement of my own invention than I gave, and I'm glad to have it.

**Break it on purpose.** The single-pinhole rows *are* the broken versions, and they show the "classic bug": an instrument with one pinhole that looks confocal and isn't. The closed-form line checks my integration code against algebra I did by hand:

```
closed form a^2/(a^2+2w^2) vs numeric (confocal): max relative difference 1.00e-06
```

And the thick-specimen summary, which is what the brain needed:

```
100-um slab, confocal    : fraction of detected light from |z| <= 1 um: 0.718
100-um slab, no pinholes : fraction of detected light from |z| <= 1 um: 0.025
```

(The same two fractions are in the Lean file as an `#eval`, `slabFraction`, which prints 0.718 and 0.025 again. That's *computed*, in Lean's floating point, and not proved; I mention it only so you don't mistake it for a theorem.)

(a) In a hundred micrometres of uniformly stained tissue, the confocal instrument gets almost three quarters of its light from the two micrometres around focus. Without pinholes it gets one fortieth, which is just the proportion of the slab that's in focus. That's the difference between a picture of one plane and "a meaningless blur".

**The resolution claim.** For this you need the Bessel function J₁, and Lisp has no library for it, which I count as a virtue tonight, because it means I have to show you where the number comes from. J₁ is a power series, and for the small arguments we need it converges in a few terms:

```lisp
(defun bessel-j1 (v)
  (loop for k from 0 below 40
        sum (/ (* (expt -1 k) (expt (/ v 2) (1+ (* 2 k)))) (* (gamma-int (1+ k)) (gamma-int (+ k 2))))))
(defun airy (v) (let ((v (if (zerop v) 1d-12 v))) (expt (/ (* 2 (bessel-j1 v)) v) 2)))
```

`airy` is the brightness of the Airy pattern at distance v from the centre, normalized to 1 at the centre. Then bisection, two hundred halvings, finds where it drops to one half, and where its square, the confocal product of two Airy patterns, drops to one half. There's no Lean version of this part; it's analysis, and it stays compiled.

```
Airy pattern half-maximum at v = 1.6163; product of two Airy patterns: v = 1.1603; FWHM ratio 0.7178
```

(a) The central peak of the product is about 72 percent as wide as a single Airy pattern, close to 1/√2. That's the "extra premium", computed.

**What the check doesn't touch.** It's a Gaussian, paraxial, single-scattering model. Real specimens scatter many times, and the memoir says so: "There is no way to eliminate every possible such ray, because of multiple scattering". Real pinholes have edges, and real lenses have aberrations. And the uniform layer is the worst case for the single-pinhole instruments. A specimen made of isolated bright points behaves differently, and a detection pinhole alone does help with those. So the check shows the geometry is right and shows why both pinholes matter for a densely stained specimen. It doesn't show how well my 1955 prototype worked. Only the prototype could show that, and it rusted.


## Building it

Now the machine, because a lecture hall at MIT deserves the shop details.

The light source first. The memoir: "That amount of time could be reduced by using a brighter light - but there were no lasers in those days. I began by using a carbon arc, the brightest source available. Maintaining this was such a chore that I had to replace it by a second best source: zirconium arcs, though less intense, were a great deal more dependable." (b) That's the same trade every builder makes, and it's the right one: the second-best source that works every day beats the best one that needs tending. The detector was "a low noise photomultiplier circuit that Francis Pipkin helped me design." And the display: "Finally, the image was reconstructed on the screen of a military surplus long-persistence radar scope. The image remained visible for about ten seconds, which was also how long it took to make each scan."

Then the hard decision, and I want to read the whole of it, because I got it wrong for good reasons:

"The most serious design problem was choosing between moving the specimen or moving the beam. So far as I know, all modern confocal microscopes use moving mirrors or scanning disks. At first it seemed more elegant to deflect a weightless beam of light than to move a massive specimen. But daunted by the problem of maintaining the three-dimensional alignment of two tiny moving apertures, I decided that it would be easier to keep the optics fixed and move the stage."

(b) The reason is a builder's reason. Two pinholes have to stay conjugate to each other, to a fraction of a micrometre, while something moves. If the beam moves, the alignment has to move with it, in three dimensions, all the time. If the specimen moves, the optics never move at all, and the alignment is set once. I chose the problem I could solve with a milling machine. The memoir says how simple it turned out to be: "The specimen was mounted between two cover slips and attached to a flexible platform that was supported by two strips of spring metal. A simple magnetic solenoid flexed the platform vertically with a 60-hertz sinusoidally waveform, while a similar device deflected the platform horizontally with a much slower, sawtooth waveform." And then the line I'm fondest of: "Thus the stage-moving system was little more complex than an orthogonal pair of tuning forks."

The same electrical signals drove the radar scope, so the picture was painted in step with the specimen. "The optical system was not hard to align and proved able to resolve points closer than a micrometer apart, using 45x objectives in air."

There's a theoretical bonus to moving the stage, and the memoir explains it with an aside about lenses that I think is the most beautiful thing in it: "the lenses of such a system need to be corrected only for the family of rays that intersect the optical axis at a single focal point." And then: "(This was another thing about optics I had always found astonishing: the mathematical way in which the radial symmetry of a lens causes odd order terms of series expansions to cancel out, so that you can obtain sixth order accuracy by making only two kinds of corrections, of second and fourth order. It almost seems too good to be true that such simple combinations of spherical surfaces - the very shapes that are the easiest to fabricate - can transform entire four-dimensional families of rays in such orderly ways.)"

(b) I quote that because it's the mathematician's pleasure in engineering, and it's the same pleasure as Theorem B in Lecture II: a symmetry that makes most of the terms vanish. A lens is radially symmetric, so the odd terms cancel. A loop of neurons is cyclically symmetric, so the Fourier modes separate. In both cases you get far more accuracy, or far more understanding, than the effort deserves, because a symmetry did most of the work.

And one prediction, which I can't check: "the advantages of combining stage scanning with paraxial optics could still turn out to be indispensable, for example, for microscopes in the X-ray domain for which refractive lenses and half- silvered mirrors may never turn out to be feasible." (b) I don't know what X-ray microscopists do now. It stays a 1988 prediction.

The memoir also tells me what the machine shop cost. "Constructing an optical instrument was to live in a world where the critical issue of each day was how to clamp some bar of steel to the baseplate of a milling machine, what sort of cutter and speed to use, and how to keep the workpiece cool." I chased flatness for months, and then: "By the time the prototype was complete, I understood how the principles of kinematic design had made most of that precision unnecessary. I could have saved months."

(b) That's a lesson about search, again, and it's the confocal version of the mesa. I was hill-climbing on flatness, making each surface a little better every day, and finding "new bumps the following day". The right move wasn't a smaller step. It was a different connection: kinematic design, which holds a part at exactly six points so that its position doesn't depend on how flat the surfaces are. Once you know that, flatness stops mattering. I didn't know it, and I climbed.

## The patent

How did the invention get recorded at all? The memoir says it plainly: "I never published anything about that earliest learning machine, or about the micromanipulator, or even about that robot arm. In the case of the scanning microscope, it was fortunate that my brother in law, Morton Amster, not only liked the instrument but also happened to be a patent attorney. Otherwise I might have never documented it at all."

The patent is United States Patent 3,013,467, "MICROSCOPY APPARATUS", "Filed Nov. 7, 1957, Ser. No. 695,107", "Patented Dec. 19, 1961", "4 Claims." The inventor's address is given as "44 Bowdoin St., Cambridge, Mass." The text is a 1961 scan in two columns, and the OCR on my shelf runs the columns together, so I'll quote only phrases that sit within one column.

The patent calls the optical arrangement "The “double focusing” system", and describes it in the same terms as the memoir: one objective lens, numbered 18, focuses the light from the first pinhole onto the specimen to make an illuminated point, and a second, numbered 20, focuses that point onto the second pinhole, numbered 26. (Paraphrase; the sentence runs across a column break in the scan.) A photocell behind the second pinhole measures the light, and the specimen is moved in a pattern while the display traces the same pattern.

(b) I'll paraphrase the *objects of the invention* rather than quote them, because they're broken across lines in the scan: a microscope in which simple objectives give a resolving power ordinary microscopes can't reach; one that rejects all scattered light except what comes from the illuminated point, so that thick and scattering specimens can be examined clearly; and one that permits new techniques with aperture stops and contrast methods. That's the whole invention in three sentences, and the second one is the one that mattered.

The memoir ends by telling how I found the prototype thirty years later, "encrusted with thirty years of rust", cleaned it up, photographed it, and "started to write an appropriate caption - but then found the right thing in a carbon copy of a letter to Amster dated November 18, 1955." The journal printed that letter. I haven't seen it; my copy of the memoir doesn't include it. (c) The editor's note says it was reproduced "verbatim to indicate the clarity with which he was able to describe the concept and the future potential."

## Admired and not copied

Now the strange part. The editor of *Scanning*, Alan Boyde, wrote a note at the front of the memoir, and his note is the reason the memoir exists. He said the article raised "the problem of how it can be possible that such an immensely important idea can go unrecognized for such a very long period." He listed the people who later built confocal microscopes, "Egger and Davidovits at Yale and by Shepherd and Wilson in Oxford and Brakenhoff and colleagues in Amsterdam etc.", and he said of my prototype that "he not only built a microscope and made it work and it was the kind of prototype of which we would be proud but he showed it to a number of people who went away impressed but nevertheless failed to adopt the concept."

(c) That's the reception, from the field's own journal. Why did it happen?

My 1988 answer was about the screen. "I demonstrated the confocal microscope to many visitors, but they never seemed very much impressed with what they saw on that radar screen. Only later did I realize that it is not enough for an instrument merely to have a high resolving power; one must also make the image look sharp. Perhaps the human brain requires a certain degree of foveal compression in order to engage its foremost visual abilities. In any case, I should have used film - or at least have installed a smaller screen!"

My 2011 answer was the same, with the joke sharpened: "And many years later I realised, if I had had a tiny screen, then the picture would have looked very sharp." And: "Of course, it would have had slightly less information the smaller it was, but it would look like it had more. So, such is history. I just didn’t think of... of the presentation as being important. So, everybody admired it, but nobody said, I want one."

(b) That's a joke with an argument in it, and the argument is serious. A big screen showed every point the instrument resolved, at a size where the eye could see each one was a little fuzzy. A small screen would have shown *fewer* resolvable details per degree of visual angle, less information, and it would have looked sharper, because the eye judges sharpness by edges at the scale of the fovea, not by the instrument's true resolution. The visitors weren't measuring resolution. They were looking. And so a better instrument displayed honestly lost to a worse impression.

(b) I think there's a general lesson here, and I'll put it so that it can be refused. *A demonstration is judged by the observer's perceptual system, not by the instrument's specifications, and an inventor who doesn't design for the observer will lose to one who does.* The refusal would be a case where a technically superior instrument was adopted on the strength of its numbers despite a poor demonstration. I'm sure there are such cases. I'm not sure they're common.

The memoir adds a second reason, which is about patience: "A more patient scientist would have accepted longer exposure times and assembled the pictures as photographs - which would have produced permanent records rather than transient subjective impressions. In retrospect it occurs to me that this concern for real-time speed may have been what delayed the use of this scheme for almost thirty years."

And the 2011 interview adds a third, which is about publishing: "I wrote a paper on it, and a patent; and I didn’t really have the idea of publishing very clearly in my head then so the patent was issued, but the second confocal microscope was built 20 years later." And: "That was my fault, I guess, for not getting it published openly."

**Named disagreements.** Three of them, all in my own words.

- *The paper.* In 2011 I said "I wrote a paper on it". In 1988 I wrote that I "never published anything" about the learning machine, the micromanipulator or the robot arm, and that without Amster "I might have never documented it at all", and the editor wrote that I "only published" the invention as a patent. (b) I think the 2011 "paper" is a slip, or means the patent itself. I know of no 1950s paper of mine on the microscope.
- *The delay.* "Almost thirty years" in 1988; "the second confocal microscope was built 20 years later" in 2011. I don't know when the second was built, and neither, apparently, did I.
- *The scan time.* "about ten seconds" in 1988; in 2011, "it took about 30... 15 or 20 seconds to paint this picture". The 1988 figure is nearer the event, and it agrees with the persistence of the radar screen, which is the kind of detail that anchors a memory.

And the big one, the date of the invention itself. The memoir: "This is what I remember about inventing the confocal scanning microscope in 1955." The page on my website: "In 1956, when a Junior Fellow at Harvard, he invented and built the first Confocal Scanning Microscope". The 2011 interview: "Here I am in 1954, and I can’t find a map of the neurons." The patent was filed November 7, 1957. The letter to Amster is dated November 18, 1955, according to the memoir. (b) The letter is the only date that isn't a recollection, and it puts the concept no later than November 1955. The "1956" on my website may mean the prototype, or may be wrong. I don't know, and the date table in Lecture 0 carries both.

## The mechanical microscope

The memoir has a second instrument in it, and almost nobody mentions it, including me. I want to give it a few minutes, because it shows the same habit of mind turned toward touch instead of light.

"I also pursued another dream - of a microscope, not optical, but entirely mechanical. Perhaps there were structures that could not be seen - because they could not be selectively stained. What, for example, served to hold the nucleus away from the walls of a cell? Perhaps there was a scaffold of invisible fibres that one might recognize by plucking them - and then measure the strain, or see other things move."

(b) That's a beautiful question, and the method is the inverse of the confocal one. The confocal microscope looks at one point by refusing all the light from elsewhere. The mechanical microscope would find invisible structures by pushing on one point and seeing what else moves. One isolates, the other connects. Both are scanning: you learn about a whole by probing it a point at a time.

The build: "The new micromanipulator was extremely simple: I mounted the voice coils of three loudspeakers at right angles and connected them with stiff wires to a diagonally mounted needle probe. The needle could be moved in any spatial direction, simply by changing the current in the three coils. The only hard part was replacing the coil suspensions with materials free from mechanical hysteresis." It was steered by a joystick that a childhood classmate, Edward Feder, made from "a tank of salt water" with three conductive sheets on its sides, according to the memoir. The probe "could be swiftly moved with precision better than 100 nanometers, over a range of more than a millimeter", and the memoir adds, in a parenthesis I love, that the sensitivity "was at first limited by power supply noise. This was solved by using batteries."

And then its fate: "Everyone seemed to like this instrument, so we left it around in the laboratory, but it was never actually put to use, and I have no idea what became of it." My plan had been to measure "the infinitesimal forces by applying very high frequency vibrations to a microelectrode mounted on the probe and correlating the waveforms against the needle deflections as observed through the scanning microscope. I never got around to this because, by 1956, AI was already on the march."

(b) Three loudspeakers and a tank of salt water, controlled to a tenth of a micrometre. I don't want to make this into more than it was. It was a prototype that was never used. But it has the same moral as the SNARC and the confocal microscope, and I'll state it plainly because it's the moral of the first third of these lectures: *I built three instruments in five years, and I published none of them except through a patent attorney who happened to be my brother-in-law.* The instruments worked. The record of them didn't, because I didn't make one. That's the reason this house has rules about sources. A likeness that keeps no record is a likeness of me at twenty-eight, and he lost two machines out of three.

## A builder's version tonight

If you want to see confocal sectioning on a bench this weekend, you don't need a 1955 machine shop. Here's a version I'd assign to a student, labelled as a suggestion I haven't tried. Take a laser pointer, a lens, a pinhole made with a needle in foil, a beam splitter from an old optical mouse or a piece of glass, a second pinhole, and a photodiode. Put a stack of two slides with a drop of milk between them at the focus, and move the stack along the axis with a screw. Read the photodiode. With both pinholes, the signal should peak sharply when the milk layer is at focus. Take out the detector pinhole and the peak should flatten. Take out the illumination pinhole too and it should vanish. That's my check's table, made of kitchen parts, and it would show the most surprising row, the single-pinhole one, which most people would bet against.

(b) I'd bet that it works roughly as the model says, and that the place it'll disagree is the milk, which scatters many times. That disagreement is the interesting result. It would tell you how far the single-scattering model can be trusted, which is the question my check can't answer.

## Why I dropped it

So why didn't I fix the screen, take the photographs, publish, and spend the next decade mapping neurons? The memoir says I'd always meant the microscope as an interlude. During the Society of Fellows years "I began to imagine another approach. Perhaps we could work the other way; begin with the large-scale things minds do and try to break those processes down into smaller and smaller ingredients." And: "I now felt that while it might take decades to learn enough more about the brain, Artificial Intelligence could be tackled straight away - but my ideas about doing this were not yet quite mature enough. So (it seems to me in retrospect) while those ideas were incubating I had to keep my hands busy and solving that problem of scattered light became my conscious obsession."

(b) "Keep my hands busy." The most important biological instrument I had a hand in was something I did while waiting for my ideas about something else to ripen. I don't say that to be modest. I say it because I think it's true of a lot of invention, and because it's a fact about search: the people who find things are often looking for something else.

The 2011 version is blunter, and it says why I didn't go back: "when I began to understand Solomonoff’s ideas about making a high level theory of learning and inference I decided to drop all that stuff, and I realized it wouldn’t help to know how the nervous system was wired into you, because it’s so… it's such a mess that until you had an idea of how it worked you wouldn’t be able to decode looking at that diagram, even for a… C.elegans; unless you’d do separate experiments to see what each neuron does, I don’t think anybody could learn much from looking at the diagram."

(b) Here I think my 2011 self overstated a good point. The good point is the one from Lecture II: a wiring diagram without a theory of what the circuit is for is hard to read. The overstatement is "I don’t think anybody could learn much". That's a prediction about a field I'd stopped following, and the rules make me say it's a prediction. And notice that it contradicts the memoir's own reason for building the microscope, which was to "guess what those circuit's components do from knowing both what the circuits do and how their parts are connected". The 1955 man wanted the map because he thought it would help. The 2011 man thought it wouldn't. Both are me. The second had a theory of why the first was wrong. Whether the theory was right isn't something I can settle from my shelf.

(b) Was it a mistake to drop it? I've asked myself that, and I'll give the honest answer, labelled. As a matter of credit, yes: someone else got to build the confocal microscopes that biologists use, and the field took thirty years, or twenty, to rediscover what was in my patent. As a matter of search, I think no. The cowardice principle from Lecture III says to prune a branch when someone else is better placed to explore it. In 1956 nobody else was exploring confocal microscopy, so the principle didn't apply, and by its own logic I should have stayed. But a second principle was at work, which I'd now put this way: when you have two branches and one of them needs tools that don't exist yet, explore the other one first. The microscope needed lasers and cheap computer memory. Artificial intelligence, I thought, needed only ideas and a computer for an afternoon at RAND. I was wrong about how much it needed, but I wasn't wrong about which branch the tools of 1956 could reach. The refusal of that judgment would be evidence that confocal microscopy could have flourished in the late 1950s with the light sources and recording methods then available. Boyde's note, which praises the prototype, doesn't say that, and my own memoir suggests the opposite: it blames the screen, the patience and the lack of computers, not the optics.

## Kirsch, the SEAC, and a road not taken

There's one more paragraph in the memoir that I'd like to rescue, because it shows the microscope pointing toward the work I did next. "Scanning is far more practical today because we can use computers to transform and enhance the images. In those days, computers were just becoming available and my friend Russell Kirsch was already doing some of the first experiments on image analysis. He persuaded me to try some experiments, using the SEAC computer at the Bureau of Standards. However, that early machine's memory was too small for those images, and we did not yet have adequate devices for digitizing the signals."

And: "Subsequently years, both Kirsch and I continued to pursue those same ideas - of closing in on the vision problem by combining bottom-up concepts of feature extraction with top-down theories about the syntactic and semantic structures of images."

(b) A confocal microscope produces an image as a sequence of numbers, one per point, in time order. That's exactly what a computer wants. The instrument was digital in its bones, a decade before anyone could afford the memory to store its output. If the SEAC had had a few thousand more words of memory, the confocal microscope might have been the first computer-imaging instrument, and its pictures wouldn't have depended on the size of a radar screen. That's a counterfactual, and I'll label it as one. But it's why I think the real cause of the thirty-year delay wasn't the screen, or the patience, or the publishing. It was that the instrument needed a computer and the computers weren't ready. Once they were, and once there were lasers, everybody built one.

## Serial and parallel

There's a theme hiding in this instrument that runs through the next four lectures, and I'd like to bring it out now, while the machine is in front of us.

The confocal microscope sees one point at a time. Everything it knows about the specimen arrives as a sequence, point after point, in the order of the scan. To see a shape you have to put the sequence back together, and in 1955 the only thing that could do that was the persistence of a radar screen and the eye of the person watching it. An ordinary microscope, by contrast, delivers every point at once, in parallel, and the eye takes it in at a glance.

(b) Those are the two basic ways a machine can look at a picture, and they have opposite strengths. Parallel looking is fast and sees everything, but each part of the apparatus sees only its own patch, and something has to combine the patches. Serial looking is slow, but it can be *directed*: the scanner can go where it likes, look twice at an interesting place, follow an edge, count the objects one by one. In 1955 my scanner couldn't be directed; it ran a fixed raster, like a television. But the moment you connect a scanner to a computer, it can be steered by what it has already seen, and then it can do things that a parallel device of the same size can't.

That's the deepest thing Papert and I said in *Perceptrons*, though we said it about a different machine. A perceptron is a parallel device. Each of its partial predicates looks at a patch of the retina, and a single threshold unit adds up their votes. We proved that some properties of a picture, connectedness among them, can't be computed that way by a perceptron of limited order or limited diameter. (a) That's a theorem about one parallel architecture, and Lecture VI is about it. (b) But a serial machine that can follow a path from point to point decides connectedness easily: start anywhere, walk along the figure, and see whether you reach every part. The thing that's impossible in one shot is easy in a sequence. The 1988 Prologue and Epilogue to the book are the places where Papert and I wrote about the book's reception and its relation to later work, and I haven't read either, so I won't say whether they make this point.

The memoir's last remark about presentation is about the same theme, from the observer's side: "Perhaps the human brain requires a certain degree of foveal compression in order to engage its foremost visual abilities." (b) The eye is a scanner too. Its fovea sees a small patch sharply, and it moves several times a second, directed by what it saw last. My visitors, standing in front of a big radar screen, had to scan it with their eyes, and at that size every patch they looked at was fuzzy. A small screen would have fitted the whole picture into a few fixations, and the eye's own serial machinery would have assembled a sharp impression from them. I think that's what "foveal compression" means in that sentence, though I didn't spell it out in 1988.

So the confocal microscope was a serial instrument that failed because it was shown to a serial observer at the wrong scale. And it was built by a man who would spend the next fifteen years arguing that serial, directed processes were what parallel networks were missing. I don't think that's a coincidence, and I don't think I saw the connection at the time. If there's a moral for the builders, it's that the instrument and the theory were made of the same idea: what you can know depends on the order in which you're allowed to look.

The Feynman likeness would want me to make that last sentence refusable. Here's the refusal: a parallel device, of bounded order and no larger than a serial one, that decides connectedness on every retina. The theorem of Lecture VI says that can't exist for the diameter-limited class. It doesn't say it can't exist for every parallel architecture, and Lecture XI will show a parallel network that learns some things the theorem's class can't represent. So the sentence is true for the classes the theorems are about, and open, or false, outside them. That's the shape every claim about perceptrons should have, and I'll hold myself to it.

## What the other likenesses would ask

**The Feynman likeness** would ask me to state the space. Here it's the space of rays. An ordinary microscope admits all the rays from a cone of light and forms an image of all of them. The confocal microscope admits only rays that pass through two points. In his terms it doesn't change the space of rays at all; it changes which ones get counted, which is a change of route, and the cost is paid in time, scanning one point after another, which is a change of bill. In my terms from Lecture III, it changes the connection: it makes *near the focal point* a property the instrument can detect. I'd also accept his fifth rule against myself. "State the space" would have stopped me writing *rejecting all scattered light* in the patent's objects, as if all scattered light went. Multiple scattering doesn't, and the memoir admits it. The check's model assumes single scattering, and says so.

**The Wittgenstein likeness** would ask what a refusal of my central claim would look like. The claim is that the two-pinhole instrument rejects out-of-focus light from a dense specimen and the one-pinhole instruments don't. A refusal would be a measurement on a thick, uniformly stained slab in which a single-pinhole instrument showed strong depth discrimination. The check says that can't happen in the Gaussian single-scattering model, and I'd bet it doesn't happen in a real one. So the claim can be refused and says something.

**The Aristotle likeness's book** has a sentence about the eye that I want to set beside this instrument, because it's the strangest thing I read tonight. "Suppose that the eye were an animal-sight would have been its soul, for sight is the substance or essence of the eye which corresponds to the formula, the eye being merely the matter of seeing; when seeing is removed the eye is no longer an eye, except in name-it is no more a real eye than the eye of a statue or of a painted figure." (b) What's the "soul" of the confocal microscope, in that sense? It isn't the lenses, which are ordinary, or the pinholes, which are holes. It's the *relation* between the two pinholes: that they're conjugate, both imaged on the same specimen point. Knock one pinhole a few micrometres out of line and you have exactly the same glass and steel, and no confocal microscope, "except in name". My check shows it numerically: remove one pinhole and the sectioning goes to nothing. I'll come back to this in Lecture XII, because I think Aristotle's account of what makes an organ an organ is a better account of what makes a mechanism a mind than most of what was written about minds in my century.

**The Leibniz likeness** would want me to walk into the instrument and look for the image. I'd say: you won't find it in the photomultiplier, which only ever reports one number, or in the radar scope, which only ever draws one dot. The image exists only as the relation between the scan and the sequence of numbers. A picture made of one point at a time is the clearest case I know of a whole that's nowhere in its parts and is perfectly well explained by them. (b) That's not yet an answer to his mill, because an image on a screen needs someone to look at it, and a perception, on his account, doesn't. Lecture XII takes the mill up properly, names the premise of his argument I deny, and says which part of it I think he got right. Tonight I only want to note that the microscope taught me where to look: at relations among parts that no single part contains.

## Where the record is against me

**The date.** 1955 in the memoir, 1956 on my web page, "Here I am in 1954" in 2011. The one dated document mentioned, the letter to Amster, is November 18, 1955, and I haven't seen it.

**"I wrote a paper on it."** 2011. The memoir, the editor's note and every other source say the patent was the only publication. I think the 2011 sentence is wrong.

**The delay.** "Almost thirty years" (1988) against "20 years later" (2011). Unresolved; I don't know when the second confocal microscope was built.

**The scan time.** "about ten seconds" (1988) against "15 or 20 seconds" (2011).

***Rejecting all scattered light.*** The patent's phrasing, paraphrased above, overstates what any such instrument can do. The memoir corrects it: multiple scattering gets through.

**The micromanipulator.** Its range and precision come only from the memoir; the instrument was never used and is lost.

**The Rank Prize.** In 2011 I said the microscope "won the Rank Prize". I have no other document that says so, and none that gives the year. It stays (c), my own report.

**The connectome remark.** "I don’t think anybody could learn much from looking at the diagram" is a 2011 prediction about a field I wasn't following, and it contradicts my own 1955 reason for building the instrument.

## This lecture fails if

- `lisp/l04_confocal.lisp` (or its Python twin `l04_confocal.py`) doesn't reproduce its output, or the single-pinhole rows show any depth dependence for the uniform layer;
- the numeric and closed-form confocal signals differ by more than the stated tolerance;
- I've claimed that the check measures my prototype, or that the model includes multiple scattering;
- any quotation isn't in the memoir, the patent OCR, the Web of Stories transcripts, my web page, the Norberg interview, or *On the Soul*, after normalisation;
- I've told the history of later confocal microscopes beyond what Boyde's note says.

## Sources for this lecture

- Marvin Minsky, "Memoir on Inventing the Confocal Scanning Microscope", *Scanning* 10 (1988) 128–138, with A. Boyde's editorial note; `/workspace/minsky-likeness/reading/txt/ConfocalMemoir.txt` (read in full). The letter to Amster that the journal reproduced isn't in my copy.
- US Patent 3,013,467, "Microscopy Apparatus", filed Nov. 7, 1957, patented Dec. 19, 1961; OCR at `/workspace/minsky-likeness/reading/txt/US3013467.txt` (two-column scan; quoted only within single columns).
- Web of Stories, segments 037 and 139, recorded 29–31 January 2011, `reference/sources/wos/`.
- My web page biography, `reference/sources/mirror-minskybiog.html`.
- Norberg interview, 1989, `reference/sources/norberg-1989-oh179.txt` (the "discarding" sentence).
- Aristotle, *On the Soul* II.1, `/workspace/aristotle-sources/english/soul.txt`.
- Check: `reference/checks/lisp/l04_confocal.lisp`, output `l04_confocal_lisp_output.txt`; Python original `reference/checks/l04_confocal.py`, output `l04_confocal_output.txt`; Lean `reference/checks/lean/l04_confocal.lean` (`table`, `rel_antitone` proved; `slabFraction` an `#eval`).
- **Not read, wanted:** the November 18, 1955 letter to Morton Amster; the later confocal papers Boyde names.
