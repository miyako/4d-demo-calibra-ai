// CalibrationsEntity
// A calibration job. Lifecycle: open -> certified (irreversible) and open -> void.
// Certified records are never edited; a correction needs a new job.

Class extends Entity

// Number of points that already have a reading.
Function get measuredCount() : Integer
	var $count : Integer
	var $point : cs.MeasurementsEntity
	$count:=0
	For each ($point; This.measurements)
		If ($point.hasReading)
			$count+=1
		End if
	End for each
	return $count
Function get pointCount() : Integer
	return This.measurements.length

// Outcome shown in the workbench: certified, void, incomplete, fail, review, pass.
Function get outcome() : Text
	var $point : cs.MeasurementsEntity
	var $hasFail : Boolean
	var $hasReview : Boolean
	If (This.status="certified")
		return "certified"
	End if
	If (This.status="void")
		return "void"
	End if
	If (This.measuredCount<This.pointCount)
		return "incomplete"
	End if
	$hasFail:=False
	$hasReview:=False
	For each ($point; This.measurements)
		If ($point.decision="fail")
			$hasFail:=True
		End if
		If ($point.decision="guardband")
			$hasReview:=True
		End if
	End for each
	If ($hasFail)
		return "fail"
	End if
	If ($hasReview)
		return "review"
	End if
	return "pass"

// Certifies an open job. All checks run before anything is written; the
// certificate, the status change and the next due date are saved in one transaction.
// Returns {success; errors; certNumber}.
Function certify() : Object
	var $result : Object:={success: False; errors: []; certNumber: ""}
	var $points : 4D.EntitySelection
	var $point : cs.MeasurementsEntity
	var $calc : cs.CalibraCalc
	var $fresh : cs.CalibrationsEntity
	var $cert : cs.CertificatesEntity
	var $snapshot : Object
	var $overall : Text
	var $status : Object
	var $pointSnapshot : Object
	var $calibrationDate : Date
	var $standardLabel : Text
	var $lastError : Collection

	If (This.status#"open")
		$result.errors.push("Job "+This.jobNumber+" is "+This.status+". Only an open job can be certified, and a certified job is never certified twice.")
		return $result
	End if
	If (This.calibratedOn=Null)
		$result.errors.push("Job "+This.jobNumber+" has no calibration date.")
		return $result
	End if
	$calibrationDate:=This.calibratedOn
	$points:=This.measurements.orderBy("pointNo asc")
	If ($points.length=0)
		$result.errors.push("Job "+This.jobNumber+" has no measurement points.")
		return $result
	End if

	For each ($point; $points)
		$standardLabel:="point "+String($point.pointNo)
		If (Not($point.hasReading))
			$result.errors.push("Point "+String($point.pointNo)+" has no reading.")
		Else
			If ($point.standard=Null)
				$result.errors.push("Point "+String($point.pointNo)+" has no reference standard.")
			Else
				If ($point.standard.validUntil<$calibrationDate)
					$result.errors.push("Reference standard "+$point.standard.code+" expired on "+String($point.standard.validUntil; ISO date)+" and cannot support "+$standardLabel+".")
				End if
			End if
			If ($point.decision="guardband")
				$result.errors.push("Point "+String($point.pointNo)+" falls in the guard band and needs technical review.")
			End if
		End if
	End for each
	If ($result.errors.length>0)
		return $result
	End if

	$calc:=cs.CalibraCalc.new()
	$overall:="pass"
	For each ($point; $points)
		If ($point.decision="fail")
			$overall:="fail"
		End if
	End for each

	// Snapshot of everything the certificate states, taken now and never recalculated.
	$snapshot:={jobNumber: This.jobNumber; customer: This.instrument.customer.name; procedure: This.procedure.code+" rev "+String(This.procedure.revision); procedureTitle: This.procedure.title; technician: This.technician.fullName; instrument: This.instrument.serial; manufacturer: This.instrument.manufacturer; model: This.instrument.model; rangeMax: This.instrument.rangeMax; unit: This.instrument.unit; tolerance: This.instrument.tolerance; resolution: This.instrument.resolution; calibratedOn: String($calibrationDate; "yyyy-MM-dd"); ambientTemp: This.ambientTemp; coverageFactor: This.coverageFactor; overall: $overall; points: []}
	For each ($point; $points)
		$pointSnapshot:={pointNo: $point.pointNo; nominal: $point.nominal; reading: $point.reading; error: $point.errorValue; expandedUncertainty: $point.expandedUncertainty; standard: $point.standard.code; decision: $point.decision}
		$snapshot.points.push($pointSnapshot)
	End for each

	START TRANSACTION
	Try
		// Reload inside the transaction: the status is checked again on the locked record.
		$fresh:=ds.Calibrations.get(This.ID)
		If ($fresh=Null)
			throw(1001; "The job no longer exists.")
		End if
		$status:=$fresh.lock()
		If (Not($status.success))
			throw(1002; "The job is locked by another user; try again.")
		End if
		If ($fresh.status#"open")
			throw(1003; "Job "+$fresh.jobNumber+" was already "+$fresh.status+".")
		End if

		$cert:=ds.Certificates.new()
		$cert.certNumber:=This.nextCertificateNumber($calibrationDate)
		$cert.calibration:=$fresh
		$cert.issuedOn:=$calibrationDate
		$cert.revision:=$fresh.procedure.revision
		$cert.overall:=$overall
		$cert.snapshot:=$snapshot
		$status:=$cert.save()
		If (Not($status.success))
			throw(1004; "Certificate "+$cert.certNumber+" could not be issued.")
		End if

		$fresh.status:="certified"
		$status:=$fresh.save()
		If (Not($status.success))
			throw(1005; "Job "+$fresh.jobNumber+" could not be marked certified.")
		End if

		$fresh.instrument.nextDue:=$calc.nextDueDate($calibrationDate; $calc.calibrationIntervalMonths())
		$status:=$fresh.instrument.save()
		If (Not($status.success))
			throw(1006; "The next due date of "+$fresh.instrument.serial+" could not be saved.")
		End if

		VALIDATE TRANSACTION
		$result.success:=True
		$result.certNumber:=$cert.certNumber
		This.reload()
	Catch
		CANCEL TRANSACTION
		$lastError:=Last errors
		If ($lastError.length>0)
			$result.errors.push($lastError[0].message)
		Else
			$result.errors.push("Certification failed and nothing was written.")
		End if
	End try
	return $result

// Next sequential certificate number for the calibration year: CAL-YYYY-NNNN.
// The number is unique in the catalog, so a duplicate is rejected on save.
Function nextCertificateNumber($calibrationDate : Date) : Text
	var $count : Integer
	$count:=ds.Certificates.getCount()+1
	return "CAL-"+String(Year of($calibrationDate))+"-"+String($count; "0000")
