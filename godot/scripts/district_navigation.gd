extends MarketNavigation
class_name DistrictNavigation
## Reuses the region grid but reflects the less cluttered civic/campus
## courtyards. The same four building footprints remain solid.
func is_walkable(point: Vector3) -> bool:
	var x: float = point.x
	var z: float = point.z
	if absf(x) > 20.7 or absf(z) > 20.7:
		return false
	if absf(x) > 8.55 and absf(z) > 9.05:
		return false
	# Match DistrictKit's exterior benches and planters.
	for bx in [-7.4,7.4]:
		for bz in [-15.5,15.5]:
			if absf(x-bx) < 1.2 and absf(z-bz) < 0.79:
				return false
			if absf(x-(bx+1.2)) < 0.76 and absf(z-bz) < 0.78:
				return false
	# Civic rostrum and university furniture remain outside the main
	# circulation paths. They are conservatively excluded in both hubs.
	if absf(x) < 2.4 and absf(z+14.1) < 1.7:
		return false
	if absf(absf(x)-2.1) < 1.50 and absf(z-14.5) < 1.20:
		return false
	return true
