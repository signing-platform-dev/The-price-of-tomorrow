# Stage38 full regression verification after wage-claim precedence fix

One-time exact branch/PR limited gate with 18min upper bound. The previous full run completed 38/40 Godot native tests, revealing two legacy suite integration problems. This run probes both fixes with exact failing-condition diagnostics, then real Mesa renderer if all pass. Never merge this marker. Delete temporary workflow after result.
