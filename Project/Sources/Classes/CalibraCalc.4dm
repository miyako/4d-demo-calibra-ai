// CalibraCalc
// Pure measurement rules for Calibra. This class performs no database access,
// so every rule can be checked directly by CalibraTests.

Class constructor

// Calibration interval used when a certificate is issued, in months.
Function calibrationIntervalMonths() : Integer
	return 12

// Standard uncertainty (k = 1) of one reading: the reference standard combined
// with the display resolution treated as a rectangular distribution (resolution / sqrt(12)).
Function combinedStandardUncertainty($standardU : Real; $resolution : Real) : Real
	var $resolutionU : Real
	$resolutionU:=$resolution/Square root(12)
	return Square root(($standardU*$standardU)+($resolutionU*$resolutionU))

// Expanded uncertainty U = k * u_c.
Function expandedUncertainty($combinedU : Real; $coverageFactor : Real) : Real
	return $combinedU*$coverageFactor

// Conformity decision with a guard band.
//   pass       : the whole uncertainty interval lies inside the tolerance
//   fail       : the whole uncertainty interval lies outside the tolerance
//   guardband  : the interval straddles the tolerance limit; technical review is required
Function decide($error : Real; $expandedU : Real; $tolerance : Real) : Text
	If ((Abs($error)+$expandedU)<=$tolerance)
		return "pass"
	End if
	If ((Abs($error)-$expandedU)>$tolerance)
		return "fail"
	End if
	return "guardband"

// Next due date after a calibration performed on $calibratedOn.
Function nextDueDate($calibratedOn : Date; $intervalMonths : Integer) : Date
	var $due : Date
	$due:=Add to date($calibratedOn; 0; $intervalMonths; 0)
	return $due
