// CalibraSeed
// Deterministic synthetic demonstration data (seed version 1, English).
// Non-destructive: it runs only on an empty calibration database, and the whole
// seed is one transaction, so a failure leaves no partial data behind.

Class constructor

Function run() : Object
	var $report : Object:={seeded: False; error: False; reason: ""; counts: {}}
	If (ds.Calibrations.getCount()>0)
		$report.reason:="Calibration jobs already exist. The seed was not applied again and no data was changed."
		$report.counts:=This.counts()
		return $report
	End if

	START TRANSACTION
	Try
		This.seedCustomers()
		This.seedTechnicians()
		This.seedStandards()
		This.seedProcedures()
		This.seedInstruments()
		This.seedJobs()
		VALIDATE TRANSACTION
		$report.seeded:=True
		$report.reason:="Seed version 1 applied."
	Catch
		CANCEL TRANSACTION
		$report.error:=True
		$report.reason:="Seed failed and was rolled back: "+This.lastErrorText()
	End try
	$report.counts:=This.counts()
	return $report

Function counts() : Object
	return {customers: ds.Customers.getCount(); technicians: ds.Technicians.getCount(); standards: ds.Standards.getCount(); procedures: ds.Procedures.getCount(); instruments: ds.Instruments.getCount(); calibrations: ds.Calibrations.getCount(); measurements: ds.Measurements.getCount(); certificates: ds.Certificates.getCount()}

Function lastErrorText() : Text
	var $errors : Collection
	$errors:=Last errors
	If ($errors.length>0)
		return $errors[0].message
	End if
	return "unknown error"

// Creates one entity from a plain object and saves it. Raises on failure.
Function create($dataClass : 4D.DataClass; $values : Object) : 4D.Entity
	var $entity : 4D.Entity
	var $key : Text
	var $status : Object
	$entity:=$dataClass.new()
	For each ($key; $values)
		$entity[$key]:=$values[$key]
	End for each
	$status:=$entity.save()
	If (Not($status.success))
		throw(2001; "Could not save a seed record: "+$status.statusText)
	End if
	return $entity

Function find($dataClass : 4D.DataClass; $attribute : Text; $value : Variant) : 4D.Entity
	return $dataClass.query($attribute+" = :1"; $value).first()

Function seedCustomers()
	This.create(ds.Customers; {code: "NPL-001"; name: "Northwind Process Labs"; city: "Hamburg"; country: "DE"})
	This.create(ds.Customers; {code: "HPP-002"; name: "Harbor Pharma Plant"; city: "Rotterdam"; country: "NL"})
	This.create(ds.Customers; {code: "KEW-003"; name: "Kestrel Energy Works"; city: "Aberdeen"; country: "GB"})

Function seedTechnicians()
	This.create(ds.Technicians; {code: "TEC-01"; fullName: "Dev Okafor"; level: "lead"})
	This.create(ds.Technicians; {code: "TEC-02"; fullName: "Ana Lindqvist"; level: "senior"})
	This.create(ds.Technicians; {code: "TEC-03"; fullName: "Sofia Marchetti"; level: "junior"})

Function seedStandards()
	This.create(ds.Standards; {code: "STD-P-01"; description: "Pressure reference 0-10 bar"; unit: "bar"; standardUncertainty: 0.0008; validUntil: !2027-06-30!; traceability: "Calibrated by an accredited external laboratory; certificate on file"})
	This.create(ds.Standards; {code: "STD-P-02"; description: "Pressure reference 0-25 bar"; unit: "bar"; standardUncertainty: 0.002; validUntil: !2027-08-31!; traceability: "Calibrated by an accredited external laboratory; certificate on file"})
	This.create(ds.Standards; {code: "STD-T-01"; description: "Platinum resistance reference 0-150 C"; unit: "C"; standardUncertainty: 0.02; validUntil: !2027-09-30!; traceability: "Calibrated by an accredited external laboratory; certificate on file"})
	This.create(ds.Standards; {code: "STD-T-02"; description: "Thermocouple calibrator reference 0-400 C"; unit: "C"; standardUncertainty: 0.05; validUntil: !2026-11-30!; traceability: "Certificate expired; sent for recalibration"})
	This.create(ds.Standards; {code: "STD-E-01"; description: "DC voltage reference 10 V"; unit: "mV"; standardUncertainty: 0.02; validUntil: !2027-03-31!; traceability: "Calibrated by an accredited external laboratory; certificate on file"})
	This.create(ds.Standards; {code: "STD-E-02"; description: "DC voltage reference 1 V"; unit: "mV"; standardUncertainty: 0.005; validUntil: !2027-03-31!; traceability: "Calibrated by an accredited external laboratory; certificate on file"})

Function seedProcedures()
	This.create(ds.Procedures; {code: "CP-PRS-00"; title: "Pressure gauge calibration (legacy method)"; revision: 1; status: "superseded"; effectiveFrom: !2024-02-01!})
	This.create(ds.Procedures; {code: "CP-PRS-01"; title: "Pressure gauge calibration by comparison"; revision: 3; status: "active"; effectiveFrom: !2026-01-15!})
	This.create(ds.Procedures; {code: "CP-TMP-02"; title: "Temperature indicator calibration"; revision: 2; status: "active"; effectiveFrom: !2025-09-01!})
	This.create(ds.Procedures; {code: "CP-ELC-03"; title: "DC voltage measurement calibration"; revision: 1; status: "active"; effectiveFrom: !2026-04-01!})

Function seedInstruments()
	var $npl : 4D.Entity
	var $hpp : 4D.Entity
	var $kew : 4D.Entity
	$npl:=This.find(ds.Customers; "code"; "NPL-001")
	$hpp:=This.find(ds.Customers; "code"; "HPP-002")
	$kew:=This.find(ds.Customers; "code"; "KEW-003")
	This.create(ds.Instruments; {serial: "SN-PG-1001"; model: "PG-700 digital gauge"; manufacturer: "Vantor Instruments"; category: "pressure"; unit: "bar"; rangeMax: 10; resolution: 0.001; tolerance: 0.01; customer: $npl; nextDue: !2026-12-20!})
	This.create(ds.Instruments; {serial: "SN-PG-1002"; model: "PG-700 digital gauge"; manufacturer: "Vantor Instruments"; category: "pressure"; unit: "bar"; rangeMax: 25; resolution: 0.01; tolerance: 0.05; customer: $hpp; nextDue: !2027-02-15!})
	This.create(ds.Instruments; {serial: "SN-TM-2001"; model: "TR-40 RTD indicator"; manufacturer: "Halden Metrology"; category: "temperature"; unit: "C"; rangeMax: 150; resolution: 0.1; tolerance: 0.3; customer: $npl; nextDue: !2027-01-31!})
	This.create(ds.Instruments; {serial: "SN-TM-2002"; model: "TC-9 thermocouple indicator"; manufacturer: "Halden Metrology"; category: "temperature"; unit: "C"; rangeMax: 400; resolution: 0.1; tolerance: 0.5; customer: $kew; nextDue: !2026-11-30!})
	This.create(ds.Instruments; {serial: "SN-EL-3001"; model: "MM-5 bench multimeter"; manufacturer: "Vantor Instruments"; category: "electrical"; unit: "mV"; rangeMax: 10000; resolution: 0.1; tolerance: 0.5; customer: $npl; nextDue: !2027-04-30!})
	This.create(ds.Instruments; {serial: "SN-EL-3002"; model: "MM-5 bench multimeter"; manufacturer: "Vantor Instruments"; category: "electrical"; unit: "mV"; rangeMax: 1000; resolution: 0.01; tolerance: 0.03; customer: $kew; nextDue: !2027-06-30!})

// Seeds the jobs with deterministic readings, then certifies three of them through the
// real certify() path so the seeded certificates are produced by the same rules as live work.
Function seedJobs()
	var $instrument : 4D.Entity
	var $standard : 4D.Entity
	var $procedure : 4D.Entity
	var $technician : 4D.Entity
	var $jobs : Collection
	var $job : Object
	var $calibration : cs.CalibrationsEntity
	var $point : 4D.Entity
	var $certified : Object
	var $i : Integer
	var $factors : Collection
	var $nominal : Real
	var $reading : Real

	$factors:=New collection(0; 0.25; 0.5; 0.75; 1)

	// Each job: serial, procedure, technician, reference standard, calibration date,
	// reading amplitude (V, unit of the instrument), number of readings entered, status, notes, certify?
	$jobs:=New collection
	$jobs.push({job: "JOB-2026-0399"; serial: "SN-PG-1001"; proc: "CP-PRS-01"; tech: "TEC-01"; std: "STD-P-01"; on: !2026-06-02!; amp: 0.002; points: 5; status: "void"; notes: "Voided: recorded against the wrong gauge serial. Kept for history."; cert: False})
	$jobs.push({job: "JOB-2026-0401"; serial: "SN-PG-1001"; proc: "CP-PRS-01"; tech: "TEC-01"; std: "STD-P-01"; on: !2026-10-14!; amp: 0.002; points: 5; status: "open"; notes: ""; cert: True})
	$jobs.push({job: "JOB-2026-0402"; serial: "SN-PG-1002"; proc: "CP-PRS-01"; tech: "TEC-02"; std: "STD-P-02"; on: !2026-10-20!; amp: 0.02; points: 5; status: "open"; notes: ""; cert: True})
	$jobs.push({job: "JOB-2026-0403"; serial: "SN-TM-2001"; proc: "CP-TMP-02"; tech: "TEC-02"; std: "STD-T-01"; on: !2026-11-03!; amp: 0.12; points: 5; status: "open"; notes: ""; cert: True})
	$jobs.push({job: "JOB-2026-0410"; serial: "SN-EL-3001"; proc: "CP-ELC-03"; tech: "TEC-03"; std: "STD-E-01"; on: !2026-12-18!; amp: 0.1; points: 3; status: "open"; notes: "Partly measured. Points 4 and 5 still to do."; cert: False})
	$jobs.push({job: "JOB-2026-0411"; serial: "SN-TM-2002"; proc: "CP-TMP-02"; tech: "TEC-02"; std: "STD-T-02"; on: !2026-12-22!; amp: 0.9; points: 5; status: "open"; notes: "Reference calibrator certificate expired on 2026-11-30."; cert: False})
	$jobs.push({job: "JOB-2026-0412"; serial: "SN-EL-3002"; proc: "CP-ELC-03"; tech: "TEC-03"; std: "STD-E-02"; on: !2026-12-23!; amp: 0.012; points: 5; status: "open"; notes: "Ready for certification."; cert: False})
	$jobs.push({job: "JOB-2026-0413"; serial: "SN-PG-1002"; proc: "CP-PRS-01"; tech: "TEC-01"; std: "STD-P-02"; on: !2026-12-26!; amp: 0.02; points: 0; status: "open"; notes: "Scheduled. No readings yet."; cert: False})

	For each ($job; $jobs)
		$instrument:=This.find(ds.Instruments; "serial"; $job.serial)
		$procedure:=This.find(ds.Procedures; "code"; $job.proc)
		$technician:=This.find(ds.Technicians; "code"; $job.tech)
		$standard:=This.find(ds.Standards; "code"; $job.std)
		$calibration:=This.create(ds.Calibrations; {jobNumber: $job.job; instrument: $instrument; procedure: $procedure; technician: $technician; status: $job.status; calibratedOn: $job.on; ambientTemp: 21.0; coverageFactor: 2; notes: $job.notes})
		// Five points at 0, 25, 50, 75 and 100 % of range. The reading offset is deterministic:
		// amplitude * ((i*37 mod 7) - 3) / 3, so readings vary within +/- amplitude.
		For ($i; 1; 5)
			$nominal:=$instrument.rangeMax*$factors[$i-1]
			If ($i<=$job.points)
				$reading:=$nominal+($job.amp*((Mod($i*37; 7)-3)/3))
				$point:=This.create(ds.Measurements; {calibration: $calibration; pointNo: $i; nominal: $nominal; reading: $reading; standard: $standard})
			Else
				$point:=This.create(ds.Measurements; {calibration: $calibration; pointNo: $i; nominal: $nominal; standard: $standard})
			End if
		End for
	End for each

	// Certify the three completed historical jobs through the production rules.
	For each ($job; $jobs)
		If ($job.cert)
			$calibration:=This.find(ds.Calibrations; "jobNumber"; $job.job)
			$certified:=$calibration.certify()
			If (Not($certified.success))
				throw(2002; "Seed certification of "+$job.job+" failed: "+$certified.errors.join(" "))
			End if
		End if
	End for each
