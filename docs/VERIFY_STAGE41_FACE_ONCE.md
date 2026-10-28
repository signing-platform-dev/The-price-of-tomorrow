# Corrected one-shot Stage41 face mesh acceptance

Prior official 4.7.2 import and inherited gesture native checks PASSED, but the new facial test exposed Godot's automatic duplicate mesh renaming (Eye2/Brow2/UpperEyelid2/Ear2). This branch uses canonical prefix matching and verifies both mesh nodes, reduced motion, exact restoration and actual Market/Civic software-Mesa facial render. This test-only marker has no gameplay code and must close unmerged. Delete the one-shot workflow after the result.
