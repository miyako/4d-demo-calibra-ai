// MeasurementsEntity
// Derived values (error, uncertainty, decision) are computed from stored readings
// and their context. None of them is written to the database.

Class extends Entity

Function get hasReading() : Boolean
	return (Value type(This.reading)=Is real)

// Error of indication: reading minus nominal (0 when no reading exists).
Function get errorValue() : Real
	If (This.hasReading)
		return This.reading-This.nominal
	End if
	return 0

// Standard uncertainty (k = 1) of the reference standard used for this point.
Function get standardUncertainty() : Real
	If (This.standard=Null)
		return 0
	End if
	return This.standard.standardUncertainty

// Combined standard uncertainty of this point (standard plus resolution).
Function get combinedUncertainty() : Real
	var $calc : cs.CalibraCalc
	var $resolution : Real
	$calc:=cs.CalibraCalc.new()
	$resolution:=This.calibration.instrument.resolution
	return $calc.combinedStandardUncertainty(This.standardUncertainty; $resolution)

// Expanded uncertainty U = k * u_c, with the coverage factor of the job.
Function get expandedUncertainty() : Real
	var $calc : cs.CalibraCalc
	$calc:=cs.CalibraCalc.new()
	return $calc.expandedUncertainty(This.combinedUncertainty; This.calibration.coverageFactor)

// "pass", "fail", "guardband", or "" when the point has no reading yet.
Function get decision() : Text
	var $calc : cs.CalibraCalc
	var $tolerance : Real
	If (Not(This.hasReading))
		return ""
	End if
	$calc:=cs.CalibraCalc.new()
	$tolerance:=This.calibration.instrument.tolerance
	return $calc.decide(This.errorValue; This.expandedUncertainty; $tolerance)

// Records one reading on an open job. Returns {success; errors}.
Function recordReading($value : Real) : Object
	var $result : Object:={success: False; errors: []}
	var $cal : cs.CalibrationsEntity
	var $range : Real
	var $status : Object
	$cal:=This.calibration
	If ($cal.status#"open")
		$result.errors.push("Job "+$cal.jobNumber+" is "+$cal.status+". Readings can only change while a job is open.")
		return $result
	End if
	$range:=$cal.instrument.rangeMax
	If (Abs($value)>$range)
		$result.errors.push("Reading "+String($value)+" "+$cal.instrument.unit+" is outside the instrument range of "+String($range)+" "+$cal.instrument.unit+".")
		return $result
	End if
	This.reading:=$value
	$status:=This.save()
	If (Not($status.success))
		$result.errors.push("The reading could not be saved.")
		return $result
	End if
	$result.success:=True
	return $result
