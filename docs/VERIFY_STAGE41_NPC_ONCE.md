# Corrected one-shot NPC frame verification

The initial official Godot run imported the scripts and passed the inherited close-camera native suite, but the new test failed because it forgot a newly created life starts at HOME. The harness now uses explicit canonical travel to the Market and Civic districts before constructing real Godot scenes. This is a verification-only branch and must never merge. Delete the temporary auto-trigger workflow after recording the run.
