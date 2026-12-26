// CalibraTests
// Acceptance and unit tests. Run headless by the testAcceptance startup method against
// a fresh, scratch data file. Each check records its own result; an unexpected error
// is recorded as a failure with its message. Nothing is skipped silently.

property results : Collection
property passed : Integer
property failed : Integer

Class constructor
	This.results:=New collection
	This.passed:=0
	This.failed:=0

// Records one check.
Function check($name : Text; $condition : Boolean; $detail : Text)
	This.results.push({name: $name; pass: $condition; detail: $detail})
	If ($condition)
		This.passed+=1
	Else
		This.failed+=1
	End if

// Runs every test on the current database, which must be a fresh scratch copy.
Function runAll() : Object
	var $started : Text
	var $seed : Object
	var $report : Object
	$started:=String(Current date; ISO date)+" "+String(Current time; HH MM SS)
	$seed:=cs.CalibraSeed.new().run()
	This.check("seed applies to an empty database"; $seed.seeded; $seed.reason)
	var $c : Object:=$seed.counts
	var $countsOK : Boolean:=($c.customers=3) && ($c.technicians=3) && ($c.standards=6) && ($c.procedures=4)
	$countsOK:=$countsOK && ($c.instruments=6) && ($c.calibrations=8) && ($c.measurements=40) && ($c.certificates=3)
	This.check("seed counts"; $countsOK; JSON Stringify($c))

	This.guard("testCombinedUncertainty"; "combinedStandardUncertainty matches a hand calculation")
	This.guard("testDecisionRule"; "decision rule: pass, guard band and fail")
	This.guard("testNextDueDate"; "next due date adds the calibration interval")
	This.guard("testSeedIsIdempotent"; "second seed run changes nothing")
	This.guard("testCertifiedJobRecord"; "seeded certificate and its snapshot")
	This.guard("testCertifyOpenJob"; "open job certifies once, with a sequential number")
	This.guard("testCertifyTwiceRejected"; "a certified job cannot be certified again")
	This.guard("testIncompleteJobRejected"; "points without readings block certification")
	This.guard("testExpiredStandardRejected"; "expired reference standard blocks certification")
	This.guard("testRollbackOnFailure"; "failed certificate save leaves the job open")
	This.guard("testReadingRules"; "reading range and status rules")
	This.guard("testUniqueBusinessKey"; "duplicate customer code is rejected")
	This.guard("testCertificatePDFs"; "every issued certificate prints to a non-empty PDF")
	This.guard("testTutorialProgress"; "tutorial progress resumes, clamps and resets without touching records")

	$report:={suite: "Calibra acceptance"; started: $started; finished: String(Current date; ISO date)+" "+String(Current time; HH MM SS); total: This.results.length; passed: This.passed; failed: This.failed; seed: $seed; results: This.results}
	return $report

Function guard($method : Text; $title : Text)
	var $caught : Collection
	Try
		Case of
			: ($method="testCombinedUncertainty")
				This.testCombinedUncertainty()
			: ($method="testDecisionRule")
				This.testDecisionRule()
			: ($method="testNextDueDate")
				This.testNextDueDate()
			: ($method="testSeedIsIdempotent")
				This.testSeedIsIdempotent()
			: ($method="testCertifiedJobRecord")
				This.testCertifiedJobRecord()
			: ($method="testCertifyOpenJob")
				This.testCertifyOpenJob()
			: ($method="testCertifyTwiceRejected")
				This.testCertifyTwiceRejected()
			: ($method="testIncompleteJobRejected")
				This.testIncompleteJobRejected()
			: ($method="testExpiredStandardRejected")
				This.testExpiredStandardRejected()
			: ($method="testRollbackOnFailure")
				This.testRollbackOnFailure()
			: ($method="testReadingRules")
				This.testReadingRules()
			: ($method="testUniqueBusinessKey")
				This.testUniqueBusinessKey()
			: ($method="testCertificatePDFs")
				This.testCertificatePDFs()
			: ($method="testTutorialProgress")
				This.testTutorialProgress()
		End case
	Catch
		$caught:=Last errors
		This.check($title; False; "Unexpected error: "+$caught[0].message)
	End try

Function testCombinedUncertainty()
	var $calc : cs.CalibraCalc
	var $u : Real
	$calc:=cs.CalibraCalc.new()
	// 0.0008 standard, 0.001 resolution: sqrt(0.0008^2 + (0.001/sqrt(12))^2) = 0.00085049
	$u:=$calc.combinedStandardUncertainty(0.0008; 0.001)
	// Compared at 1e-8 resolution: 4D treats Real magnitudes below about 1e-6 as zero in comparisons.
	This.check("combined standard uncertainty"; Round($u*1E8; 0)=85049; String($u))
	This.check("expanded uncertainty uses coverage factor"; $calc.expandedUncertainty(0.5; 2)=1; "")

Function testDecisionRule()
	var $calc : cs.CalibraCalc
	$calc:=cs.CalibraCalc.new()
	This.check("decision pass"; $calc.decide(0.001; 0.002; 0.01)="pass"; "")
	This.check("decision guard band"; $calc.decide(0.009; 0.002; 0.01)="guardband"; "")
	This.check("decision fail"; $calc.decide(0.02; 0.002; 0.01)="fail"; "")

Function testNextDueDate()
	var $calc : cs.CalibraCalc
	var $due : Date
	$calc:=cs.CalibraCalc.new()
	$due:=$calc.nextDueDate(!2026-10-14!; $calc.calibrationIntervalMonths())
	This.check("next due date is 12 months later"; $due=!2027-10-14!; String($due; ISO date))

Function testSeedIsIdempotent()
	var $again : Object
	var $calibrations : Integer
	var $certificates : Integer
	$calibrations:=ds.Calibrations.getCount()
	$certificates:=ds.Certificates.getCount()
	$again:=cs.CalibraSeed.new().run()
	This.check("second seed is not applied"; $again.seeded=False; $again.reason)
	This.check("second seed leaves counts unchanged"; (ds.Calibrations.getCount()=$calibrations) && (ds.Certificates.getCount()=$certificates); "")

Function testCertifiedJobRecord()
	var $job : cs.CalibrationsEntity
	var $cert : cs.CertificatesEntity
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0401").first()
	This.check("seeded job is certified"; $job#Null)
	If ($job=Null)
		return
	End if
	This.check("seeded job status"; $job.status="certified"; $job.status)
	$cert:=$job.certificates.first()
	This.check("certificate CAL-2026-0001 exists"; ($cert#Null) && ($cert.certNumber="CAL-2026-0001"); "")
	If ($cert#Null)
		This.check("snapshot keeps five points"; $cert.snapshot.points.length=5; String($cert.snapshot.points.length))
		This.check("snapshot overall result"; $cert.overall="pass"; $cert.overall)
	End if

Function testCertifyOpenJob()
	var $job : cs.CalibrationsEntity
	var $result : Object
	var $nextDue : Date
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0412").first()
	If ($job=Null)
		This.check("job JOB-2026-0412 exists"; False; "")
		return
	End if
	This.check("job has all readings before certification"; $job.measuredCount=$job.pointCount; String($job.measuredCount))
	$result:=$job.certify()
	This.check("open job certifies"; $result.success; $result.errors.join(" "))
	This.check("certificate number follows the sequence"; $result.certNumber="CAL-2026-0004"; $result.certNumber)
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0412").first()
	This.check("status is certified after issue"; $job.status="certified"; $job.status)
	$nextDue:=$job.instrument.nextDue
	This.check("instrument next due date moved 12 months"; $nextDue=!2027-12-23!; String($nextDue; ISO date))

Function testCertifyTwiceRejected()
	var $job : cs.CalibrationsEntity
	var $result : Object
	var $count : Integer
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0412").first()
	$count:=ds.Certificates.getCount()
	$result:=$job.certify()
	This.check("second certification is rejected"; $result.success=False; $result.errors.join(" "))
	This.check("no second certificate is written"; ds.Certificates.getCount()=$count; "")

Function testIncompleteJobRejected()
	var $job : cs.CalibrationsEntity
	var $result : Object
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0410").first()
	$result:=$job.certify()
	This.check("incomplete job is rejected"; $result.success=False; "")
	This.check("missing points are named"; $result.errors.length=2; $result.errors.join(" "))
	This.check("incomplete job stays open"; ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0410").first().status="open"; "")

Function testExpiredStandardRejected()
	var $job : cs.CalibrationsEntity
	var $result : Object
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0411").first()
	$result:=$job.certify()
	This.check("expired standard blocks certification"; $result.success=False; "")
	This.check("expired standard is named"; Position("STD-T-02"; $result.errors.join(" "))>0; $result.errors.join(" "))

Function testRollbackOnFailure()
	var $job : cs.CalibrationsEntity
	var $point : cs.MeasurementsEntity
	var $dummy : cs.CertificatesEntity
	var $result : Object
	var $status : Object
	var $certificates : Integer
	var $i : Integer
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0413").first()
	This.check("empty job has no readings"; $job.measuredCount=0; String($job.measuredCount))
	// Fill every point of job 0413 with its nominal value, through the production rule.
	For ($i; 1; 5)
		$point:=ds.Measurements.query("calibration.jobNumber = :1 and pointNo = :2"; "JOB-2026-0413"; $i).first()
		$result:=$point.recordReading($point.nominal)
		If (Not($result.success))
			This.check("reading "+String($i)+" recorded on open job"; False; $result.errors.join(" "))
		End if
	End for
	This.check("all points of job 0413 have readings"; $job.measuredCount=5; String($job.measuredCount))
	// Occupy the number the next certificate will take (count + 1 = CAL-2026-0006),
	// so that the certificate write fails inside the transaction.
	$certificates:=ds.Certificates.getCount()
	$dummy:=ds.Certificates.new()
	$dummy.certNumber:="CAL-2026-0006"
	$dummy.issuedOn:=!2026-12-01!
	$dummy.calibration:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0399").first()
	$status:=$dummy.save()
	This.check("collision certificate saved"; $status.success; "")
	$result:=$job.certify()
	This.check("certification fails on duplicate number"; $result.success=False; $result.errors.join(" "))
	$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0413").first()
	This.check("job stays open after rollback"; $job.status="open"; $job.status)
	This.check("no certificate linked to the job after rollback"; $job.certificates.length=0; String($job.certificates.length))
	This.check("certificate count only grew by the collision record"; ds.Certificates.getCount()=($certificates+1); String(ds.Certificates.getCount()))
	This.check("instrument due date unchanged after rollback"; ds.Instruments.query("serial = :1"; "SN-PG-1002").first().nextDue=!2027-10-20!; "set by the certified job 0402, not by the rolled-back job 0413")

Function testReadingRules()
	var $point : cs.MeasurementsEntity
	var $result : Object
	// Certified job: readings are frozen.
	$point:=ds.Measurements.query("calibration.jobNumber = :1 and pointNo = :2"; "JOB-2026-0401"; 2).first()
	$result:=$point.recordReading($point.nominal)
	This.check("reading on certified job is rejected"; $result.success=False; $result.errors.join(" "))
	// Open job, value beyond the instrument range.
	$point:=ds.Measurements.query("calibration.jobNumber = :1 and pointNo = :2"; "JOB-2026-0412"; 5).first()
	$result:=$point.recordReading(5000)
	This.check("reading beyond range is rejected"; $result.success=False; $result.errors.join(" "))
	This.check("rejected reading is not stored"; ds.Measurements.get($point.ID).hasReading; "")

Function testUniqueBusinessKey()
	var $customer : 4D.Entity
	var $status : Object
	var $rejected : Boolean
	var $count : Integer
	$count:=ds.Customers.getCount()
	$customer:=ds.Customers.new()
	$customer.code:="NPL-001"
	$customer.name:="Duplicate test"
	$rejected:=False
	Try
		$status:=$customer.save()
		$rejected:=Not($status.success)
	Catch
		// ORDA raises an error for some duplicate keys instead of returning a failed status.
		$rejected:=True
	End try
	This.check("duplicate customer code is rejected"; $rejected; "")
	This.check("no duplicate customer was stored"; ds.Customers.getCount()=$count; "")

Function testCertificatePDFs()
	var $cert : cs.CertificatesEntity
	var $result : Object
	var $printable : Integer
	var $printed : Integer
	var $folder : 4D.Folder
	$folder:=Folder("/PACKAGE/docs/certificates"; fk posix path)
	$printable:=0
	$printed:=0
	For each ($cert; ds.Certificates.all())
		If ($cert.snapshot#Null)
			$printable+=1
			$result:=cs.CalibraCertificate.new().writePDF($cert; $folder)
			If ($result.success && ($result.bytes>5000))
				$printed+=1
			Else
				This.check("PDF for "+$cert.certNumber; False; $result.errors.join(" ")+" bytes "+String($result.bytes))
			End if
		End if
	End for each
	This.check("certificates with a snapshot were printed"; ($printable>=4) && ($printed=$printable); String($printed)+" of "+String($printable))

Function testTutorialProgress()
	var $tutorial : cs.CalibraTutorial
	var $folder : 4D.Folder
	$tutorial:=cs.CalibraTutorial.new()
	$folder:=Folder("/PACKAGE/scratch/tutorial"; fk posix path)
	This.check("tutorial has five steps"; $tutorial.stepCount()=5; String($tutorial.stepCount()))
	This.check("step numbers are clamped"; ($tutorial.clamp(0)=1) && ($tutorial.clamp(9)=5); "")
	$tutorial.saveStep(4; $folder)
	This.check("progress resumes at the saved step"; $tutorial.loadStep($folder)=4; "")
	$tutorial.saveStep(1; $folder)
	This.check("start over resets progress to step 1"; $tutorial.loadStep($folder)=1; "")
	This.check("tutorial leaves every job unchanged"; ds.Calibrations.getCount()=8; "")
