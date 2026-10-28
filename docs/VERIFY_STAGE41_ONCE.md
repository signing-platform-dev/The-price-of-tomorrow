# A/B visual stage41 verification after deterministic frame capture correction

Prior official Godot native checks passed. The first visual harness inadvertently refreshed the context-aware transit legend between same-view frames, yielding zero change. Corrected test freezes live scene processing during the temporary hidden baseline; route captions now show only a small route number. This exact temporary PR is a controlled visual verification marker only and MUST NOT merge. Temporary workflow removed after run.
