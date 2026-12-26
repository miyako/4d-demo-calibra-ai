// CalibraWorkbench
// View model for the Workbench form. It shapes persisted data into rows for the list
// boxes and delegates every decision to the entity classes. It holds no business rules itself.

Class constructor

// One row per job, newest job number first.
Function jobRows() : Collection
	var $rows : Collection
	var $job : cs.CalibrationsEntity
	var $serial : Text
	$rows:=New collection
	For each ($job; ds.Calibrations.all().orderBy("jobNumber desc"))
		$serial:=""
		If ($job.instrument#Null)
			$serial:=$job.instrument.serial
		End if
		$rows.push({id: $job.ID; jobNumber: $job.jobNumber; instrument: $serial; status: $job.status; readings: String($job.measuredCount)+" / "+String($job.pointCount); outcome: $job.outcome})
	End for each
	return $rows

// One row per measurement point of a job, in point order.
Function pointRows($calibrationID : Integer) : Collection
	var $rows : Collection
	var $cal : cs.CalibrationsEntity
	var $point : cs.MeasurementsEntity
	var $row : Object
	$rows:=New collection
	$cal:=ds.Calibrations.get($calibrationID)
	If ($cal=Null)
		return $rows
	End if
	For each ($point; $cal.measurements.orderBy("pointNo asc"))
		$row:={id: $point.ID; pointNo: $point.pointNo; nominal: $point.nominal; standard: $point.standard.code; reading: Null; error: Null; expandedU: Null; decision: ""}
		If ($point.hasReading)
			$row.reading:=$point.reading
			$row.error:=$point.errorValue
			$row.expandedU:=$point.expandedUncertainty
			$row.decision:=$point.decision
		End if
		$rows.push($row)
	End for each
	return $rows

// Two-line summary shown above the point list.
Function headerText($calibrationID : Integer) : Text
	var $cal : cs.CalibrationsEntity
	var $text : Text
	$cal:=ds.Calibrations.get($calibrationID)
	If ($cal=Null)
		return ""
	End if
	$text:=$cal.instrument.serial+"  "+$cal.instrument.manufacturer+" "+$cal.instrument.model
	$text+="  |  range 0-"+String($cal.instrument.rangeMax)+" "+$cal.instrument.unit
	$text+="  |  tolerance +/-"+String($cal.instrument.tolerance)+" "+$cal.instrument.unit+Char(Carriage return)
	$text+="Procedure "+$cal.procedure.code+" rev "+String($cal.procedure.revision)
	$text+="  |  Technician "+$cal.technician.fullName
	$text+="  |  Calibrated "+String($cal.calibratedOn; ISO date)
	$text+="  |  Status "+$cal.status
	return $text

Function recordReading($pointID : Integer; $value : Variant) : Object
	var $point : cs.MeasurementsEntity
	var $result : Object
	$point:=ds.Measurements.get($pointID)
	If ($point=Null)
		return {success: False; errors: ["The measurement point no longer exists."]}
	End if
	If (Value type($value)#Is real)
		return {success: False; errors: ["Enter a number for the reading."]}
	End if
	$result:=$point.recordReading($value)
	return $result

Function certify($calibrationID : Integer) : Object
	var $cal : cs.CalibrationsEntity
	$cal:=ds.Calibrations.get($calibrationID)
	If ($cal=Null)
		return {success: False; errors: ["The job no longer exists."]}
	End if
	return $cal.certify()
